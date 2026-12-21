import 'dart:math';
import '../domain/solution_hint_resolver.dart' show encodeHorongHint;

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/exponent_superscript.dart';

class MiddleDivisorProblemGenerator {
  List<MathProblem> generate(String levelId, int count) {
    final baseSeed = levelId.hashCode;
    final seen = <String>{};
    final problems = <MathProblem>[];
    var attempt = 0;
    while (problems.length < count && attempt < count * 30) {
      final rng = Random(baseSeed + attempt * 53);
      final problem = _generateOne(levelId, rng);
      attempt++;
      if (seen.add(problem.question)) {
        problems.add(problem);
      }
    }
    while (problems.length < count) {
      problems.add(_generateOne(levelId, Random(baseSeed + problems.length)));
    }
    return problems;
  }

  MathProblem _generateOne(String levelId, Random r) {
    // 통합 ID: M-DIVM-01 자연수의 구분, 02 소인수분해, 03~09 약수·배수,
    // 11~19 최대공약수, 20~29 최소공배수
    // 구 10=자연수의 구분 → 01. 구 01 소인수분해 → 02. 구 02·03 뜻 → 03·04
    final n = _divmLevelNumber(levelId);
    if (n != null) {
      return switch (n) {
        1 || 10 => _oneAndSelfDivisors(r), // 10=구 ID 호환
        2 => _primeFactorizationVariants(r),
        3 => _divisorMeaningAndPickVariants(r),
        4 => _multipleMeaningAndPickVariants(r),
        5 => _listDivisorsVariants(r),
        6 => _divisorCountVariants(r),
        7 => _multipleCountVariants(r),
        8 => _divisorMultipleDistinguish(r),
        9 => _divisorMultipleApplication(r),
        // 최대공약수: 뜻→나열→두 수→소인수→세 수→약분→응용→종합
        11 => _gcdConceptVariants(r),
        12 => _gcdMeaningVariants(r),
        13 => _gcdListCommonDivisors(r),
        14 => _gcdTwoVariants(r),
        15 => _gcdPrimeFactorVariants(r),
        16 => _gcdThreeVariants(r),
        17 => _gcdSimplifyFractionVariants(r),
        18 => _gcdApplicationVariants(r),
        19 => _gcdComputeVariants(r),
        // 최소공배수: 뜻→나열→두 수→소인수→세 수→관계→통분→응용→종합
        20 => _lcmConceptVariants(r),
        21 => _lcmMeaningVariants(r),
        22 => _lcmCommonMultiplesVariants(r),
        23 => _lcmTwoVariants(r),
        24 => _lcmPrimeFactorVariants(r),
        25 => _lcmThreeVariants(r),
        26 => _gcdLcmRelationVariants(r),
        27 => _lcmCommonDenominatorVariants(r),
        28 => _lcmApplicationVariants(r),
        29 => _lcmComputeVariants(r),
        _ => _divisorMultipleApplication(r),
      };
    }
    return _pickDivisor(r);
  }

  /// M-DIVM-NN / 구 M-GCD-NN / 구 M-LCM-NN → 통합 레벨 번호
  int? _divmLevelNumber(String levelId) {
    if (levelId.startsWith('M-DIVM-')) {
      return int.tryParse(levelId.substring('M-DIVM-'.length));
    }
    if (levelId.startsWith('M-GCD-')) {
      final n = int.tryParse(levelId.substring('M-GCD-'.length));
      if (n == null) return null;
      return 10 + n; // 최대공약수-01 → 11
    }
    if (levelId.startsWith('M-LCM-')) {
      final n = int.tryParse(levelId.substring('M-LCM-'.length));
      if (n == null) return null;
      return 19 + n; // 최소공배수-01 → 20
    }
    return null;
  }

  MathProblem _reviewedDivisorBridge(int level, Random r) {
    final s = 2 + r.nextInt(7);
    late final int answer;
    late final String q, ask, why, step, end;
    if (level == 13) {
      final a = 12*s, b = 20*s, g = 4*s, cap = 3*s;
      answer = 2*s;
      q = '${a}와 ${b}의 공약수 중 $cap 이하인 가장 큰 수는?';
      ask = '최대공약수를 바로 답으로 적어도 될까? 이번에는 크기 제한이 있어.';
      why = '최대공약수 ${g}는 공약수이지만 ${cap}보다 커서 답이 아니야.';
      step = '${g}의 약수만 확인하자. $g 자체를 빼면 가장 큰 후보는 2로 나눈 ${answer}야.';
      end = '${answer}는 $cap 이하이므로 답은 ${answer}야.';
    } else if (level == 18) {
      final a = 15*s + 2, b = 21*s + 3;
      final netA = a-2, netB = b-3;
      answer = 3*s;
      q = '전시 카드 ${a}장과 안내 카드 ${b}장이 있어. 전시 카드 2장과 안내 카드 3장을 보관하고, 나머지를 같은 구성의 꾸러미로 남김없이 나눈다면 최대 몇 꾸러미를 만들 수 있을까?';
      ask = '꾸러미 수로 나누어야 하는 건 처음 개수일까, 나중에 담는 개수일까?';
      why = '기존엔 전부 나눴지만 이번엔 보관하는 카드가 있어. 처음 개수로 최대공약수를 구하면 다른 문제를 푸는 셈이야.';
      step = '실제로 나누는 ${netA}장과 ${netB}장의 최대공약수를 구하자.';
      end = '15와 21의 최대공약수가 3이므로 답은 ${answer}야. 각 꾸러미에는 전시 카드 5장과 안내 카드 7장이 들어가.';
    } else {
      final a = 4*s, b = 6*s, start = 1+r.nextInt(3), period = 12*s;
      final once = start+period;
      final after = once+1+r.nextInt(period-1);
      answer = once+period;
      q = '전광판 두 대가 개장 ${start}분 후 처음으로 함께 갱신되었다. 이후 각각 ${a}분, ${b}분 간격으로 갱신된다. 개장 ${after}분 후부터 확인하면 처음으로 함께 갱신되는 때는 개장 몇 분 후인가?';
      ask = '최소공배수는 함께 갱신되는 간격이야. 그 간격을 개장부터 세면 될까?';
      why = '기존에는 처음부터 함께 시작했지만, 이번에는 ${start}분 후 함께 시작했어. 공배수를 세는 기준이 달라.';
      step = '${a}와 ${b}의 최소공배수는 ${period}야. 개장 기준으로는 $start, $once, ${answer}분 순서야.';
      end = '${once}분은 확인을 시작하는 ${after}분보다 일러. 따라서 답은 ${answer}분 후야.';
    }
    return MathProblem(question: q, answer: '$answer',
      hint: encodeHorongHint([ask, why, step, end]),
      explanation: '$step\n$end', horizontalLayout: true);
  }

  /// 약수의 뜻 + 약수 고르기 (중복 레벨 통합)
  MathProblem _divisorMeaningAndPickVariants(Random r) =>
      r.nextBool() ? _divisorMeaningVariants(r) : _pickDivisorVariants(r);

  /// 배수의 뜻 + 배수 고르기 (중복 레벨 통합)
  MathProblem _multipleMeaningAndPickVariants(Random r) =>
      r.nextBool() ? _multipleMeaningVariants(r) : _pickMultipleVariants(r);

  // ── 소인수분해 (M-DIVM-02) ────────────────────────────────

  MathProblem _primeFactorizationVariants(Random r) => switch (r.nextInt(10)) {
        0 => _pfPrimeFactorDefinition(r),
        1 => _pfFactorizationDefinition(r),
        2 => _pfWhyNeeded(r),
        3 => _pfMethodCompare(r),
        4 => _pfFactorizeMc(r),
        5 => _pfFactorizeDirect(r),
        6 => _pfIdentifyPrimeFactors(r),
        7 => _pfIsPrimeFactor(r),
        8 => _pfExpandedForm(r),
        _ => _pfFirstSplit(r),
      };

  MathProblem _pfPrimeFactorDefinition(Random r) {
    return _choice(
      question: '소인수에 대한 설명으로 옳은 것은?',
      answerIndex: 1,
      options: const [
        '어떤 수를 소수의 곱으로 나타낼 때 쓰인 소수',
        '어떤 수의 약수 중 가장 큰 수',
        '1과 자기 자신만을 약수로 갖는 수(소수) 그 자체',
        '두 수의 공통인 약수',
      ],
      explanation:
          '소인수는 소인수분해에 등장하는 소수입니다.\n'
          '예) 12 = 2²×3 에서 소인수는 2와 3.',
    );
  }

  MathProblem _pfFactorizationDefinition(Random r) {
    return _choice(
      question: '소인수분해에 대한 설명으로 옳은 것은?',
      answerIndex: 2,
      options: const [
        '자연수를 약수의 합으로 나타내는 것',
        '자연수를 1과 자기 자신의 곱으로만 쓰는 것',
        '자연수를 소수만의 곱으로 나타내는 것',
        '자연수를 두 짝수의 곱으로 나타내는 것',
      ],
      explanation: '소인수분해 = 소수만의 곱으로 나타내기. 예) 36 = 2²×3².',
    );
  }

  MathProblem _pfWhyNeeded(Random r) {
    return _choice(
      question: '소인수분해가 필요한 이유로 가장 알맞은 것은?',
      answerIndex: 3,
      options: const [
        '수를 더 크게 만들기 위해서',
        '약수를 항상 하나씩만 찾기 위해서',
        '소수인지 아닌지만 판별하기 위해서',
        '약수의 개수·최대공약수·최소공배수 등을 체계적으로 구하기 위해서',
      ],
      explanation:
          '소인수분해는 약수 개수, 최대공약수, 최소공배수, 약분 등\n'
          '이후 단원의 공통 도구가 됩니다.',
    );
  }

  MathProblem _pfMethodCompare(Random r) {
    return _choice(
      question: '소인수분해 방법에 대한 설명으로 옳은 것은?',
      answerIndex: 4,
      options: const [
        'ㄴ자(짧은 나눗셈) 방법만 쓸 수 있다',
        '두 수의 곱으로 나누는 방법은 틀린 방법이다',
        '장기적으로는 ㄴ자 방법만 기억하면 된다',
        '두 방법 모두 가능하고, 장기적으로는 곱으로 나누어 가는 방법이 더 유용하다',
      ],
      explanation:
          '① ㄴ자: 작은 소수로 차례로 나누기\n'
          '② 곱 분리: 서로 다른 두 수의 곱으로 반복 분해\n'
          '둘 다 맞고, 큰 수·식 변형에는 ②가 더 유용합니다.',
    );
  }

  MathProblem _pfFactorizeMc(Random r) {
    final n = _pickPrimeFactorPracticeNumber(r);
    final correct = _formatPrimeFactorizationCompact(_primeFactors(n));
    final wrongs = <String>{
      _formatPrimeFactorizationCompact(_primeFactors(n + 2 > 4 ? n + 2 : n * 2)),
      _wrongFactorizationNearby(n, r),
      '$n',
      '1×$n',
    }..remove(correct);
    final options = _uniqueStringOptions(
      correct: correct,
      candidates: wrongs.toList(),
      random: r,
    );
    return _choice(
      question: '$n을 소인수분해한 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: '$n = $correct\n(공통 소인수만의 곱, 지수는 같은 소수의 개수)',
    );
  }

  MathProblem _pfFactorizeDirect(Random r) {
    final n = _pickPrimeFactorPracticeNumber(r);
    final fact = _formatPrimeFactorizationCompact(_primeFactors(n));
    return MathProblem(
      question: '$n을 소인수분해하세요. (예: 2²×3 형식)',
      answer: fact,
      explanation:
          '【소인수분해】\n'
          '① ㄴ자: 작은 소수 2, 3, 5, … 로 나누어 가기\n'
          '② 곱 분리: $n = a×b (a,b>1) 로 나눈 뒤 각각 다시 분해\n'
          '결과: $n = $fact',
      horizontalLayout: true,
      hint: '소수만의 곱으로 쓰고, 같은 소수는 지수로 묶으세요.',
    );
  }

  MathProblem _pfIdentifyPrimeFactors(Random r) {
    final n = _pickPrimeFactorPracticeNumber(r);
    final factors = _primeFactors(n);
    final primes = factors.keys.toList()..sort();
    final correct = primes.join(', ');
    final distractorSets = <String>[
      [...primes, 1].join(', '),
      if (primes.length > 1) primes.first.toString() else '2, 3',
      '${primes.join(', ')}, ${n}',
      primes.map((p) => p * p).join(', '),
    ];
    final options = _uniqueStringOptions(
      correct: correct,
      candidates: distractorSets,
      random: r,
    );
    return _choice(
      question: '$n의 소인수를 모두 고른 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '$n = ${_formatPrimeFactorizationCompact(factors)}\n'
          '소인수: $correct (1은 소수가 아니므로 소인수가 아님)',
    );
  }

  MathProblem _pfIsPrimeFactor(Random r) {
    final n = _pickPrimeFactorPracticeNumber(r);
    final factors = _primeFactors(n);
    final primes = factors.keys.toList();
    final isYes = r.nextBool();
    late int candidate;
    if (isYes) {
      candidate = primes[r.nextInt(primes.length)];
    } else {
      final pool = [1, 4, 6, 8, 9, 10, 14, 15, 21, 25, 27]
          .where((x) => !primes.contains(x) && (n % x != 0 || !_isPrimeN(x)))
          .toList();
      candidate = pool.isEmpty ? 1 : pool[r.nextInt(pool.length)];
      // 1 is never a prime factor; composites never are
      if (_isPrimeN(candidate) && n % candidate == 0) {
        candidate = 1;
      }
    }
    final yes = factors.containsKey(candidate);
    return _choice(
      question: '$candidate은(는) $n의 소인수인가?',
      answerIndex: yes ? 1 : 2,
      options: const ['그렇다', '아니다'],
      explanation: yes
          ? '$n = ${_formatPrimeFactorizationCompact(factors)} → $candidate 포함'
          : (candidate == 1
              ? '1은 소수가 아니므로 소인수가 될 수 없습니다.'
              : '$candidate은(는) 소수가 아니거나 $n의 소인수분해에 없습니다.'),
    );
  }

  MathProblem _pfExpandedForm(Random r) {
    // 지수가 2 이상인 수가 있어야 전개형 ≠ 지수형
    var n = _pickPrimeFactorPracticeNumber(r);
    for (var t = 0; t < 20; t++) {
      final f = _primeFactors(n);
      if (f.values.any((e) => e >= 2)) break;
      n = _pickPrimeFactorPracticeNumber(r);
    }
    final factors = _primeFactors(n);
    final compact = _formatPrimeFactorizationCompact(factors);
    final expanded = _formatPrimeFactorizationExpanded(factors);
    final options = _uniqueStringOptions(
      correct: compact,
      candidates: [
        expanded,
        '$n',
        factors.keys.join('×'),
        _wrongFactorizationNearby(n, r),
      ],
      random: r,
    );
    return _choice(
      question: '$n = $expanded 을 지수를 써서 나타내면?',
      answerIndex: options.indexOf(compact) + 1,
      options: options,
      explanation: '같은 소수를 묶어 지수로 씁니다. $expanded = $compact',
    );
  }

  MathProblem _pfFirstSplit(Random r) {
    // 합성수를 두 수의 곱으로 한 번 나눈 예
    final pairs = <(int, int, int)>[
      (36, 4, 9),
      (48, 6, 8),
      (60, 6, 10),
      (72, 8, 9),
      (90, 9, 10),
      (100, 4, 25),
      (120, 10, 12),
    ];
    final (n, a, b) = pairs[r.nextInt(pairs.length)];
    final fact = _formatPrimeFactorizationCompact(_primeFactors(n));
    final options = _uniqueStringOptions(
      correct: fact,
      candidates: ['$a×$b', '$n', '1×$n', _wrongFactorizationNearby(n, r)],
      random: r,
    );
    return _choice(
      question: '$n을 $a×$b로 나눈 뒤 각각 소인수분해하면 $n의 소인수분해는?',
      answerIndex: options.indexOf(fact) + 1,
      options: options,
      explanation:
          '곱 분리: $n = $a×$b\n'
          '  $a = ${_formatPrimeFactorizationCompact(_primeFactors(a))}\n'
          '  $b = ${_formatPrimeFactorizationCompact(_primeFactors(b))}\n'
          '합치면 $n = $fact\n'
          '(ㄴ자로 작은 소수부터 나누어도 같은 결과)',
    );
  }

  int _pickPrimeFactorPracticeNumber(Random r) {
    const pool = [
      12, 18, 20, 24, 28, 30, 36, 40, 42, 45, 48, 54, 56, 60, 63, 72, 75, 80,
      84, 90, 96, 100, 108, 120, 144, 150, 180, 200,
    ];
    return pool[r.nextInt(pool.length)];
  }

  /// 공백 없는 소인수분해 표기 (답안 입력용): 2²×3
  String _formatPrimeFactorizationCompact(Map<int, int> factors) {
    if (factors.isEmpty) return '1';
    final parts = <String>[];
    final keys = factors.keys.toList()..sort();
    for (final p in keys) {
      final e = factors[p]!;
      if (e == 1) {
        parts.add('$p');
      } else {
        parts.add('$p${_exponentSuperscript(e)}');
      }
    }
    return parts.join('×');
  }

  String _formatPrimeFactorizationExpanded(Map<int, int> factors) {
    if (factors.isEmpty) return '1';
    final parts = <String>[];
    final keys = factors.keys.toList()..sort();
    for (final p in keys) {
      final e = factors[p]!;
      for (var i = 0; i < e; i++) {
        parts.add('$p');
      }
    }
    return parts.join('×');
  }

  String _wrongFactorizationNearby(int n, Random r) {
    final f = Map<int, int>.from(_primeFactors(n));
    if (f.isEmpty) return '2×3';
    final keys = f.keys.toList();
    final p = keys[r.nextInt(keys.length)];
    // 지수를 +1 또는 -1 (0이 되면 제거)
    if (f[p]! > 1 && r.nextBool()) {
      f[p] = f[p]! - 1;
    } else {
      f[p] = f[p]! + 1;
    }
    if (f[p] == 0) f.remove(p);
    return _formatPrimeFactorizationCompact(f);
  }

  // ── 약수·배수 ──────────────────────────────────────────────

  MathProblem _divisorMeaningVariants(Random r) => switch (r.nextInt(8)) {
        0 => _divisorMeaningDivide(r),
        1 => _divisorMeaningDefinition(r),
        2 => _divisorMeaningNotDivisor(r),
        3 => _divisorMeaningFactorPair(r),
        4 => _divisorMeaningTrueFalse(r),
        5 => _divisorMeaningRemainderZero(r),
        6 => _divisorMeaningOneAndSelf(r),
        _ => _divisorMeaningExamplePick(r),
      };

  MathProblem _multipleMeaningVariants(Random r) => switch (r.nextInt(8)) {
        0 => _multipleMeaningProduct(r),
        1 => _multipleMeaningDefinition(r),
        2 => _multipleMeaningNotMultiple(r),
        3 => _multipleMeaningSequence(r),
        4 => _multipleMeaningTrueFalse(r),
        5 => _multipleMeaningRemainderZero(r),
        6 => _multipleMeaningOneAndSelf(r),
        _ => _multipleMeaningExamplePick(r),
      };

  MathProblem _pickDivisorVariants(Random r) => switch (r.nextInt(4)) {
        0 => _pickDivisor(r),
        1 => _pickNotDivisor(r),
        2 => _pickSmallestProperDivisor(r),
        _ => _pickLargestProperDivisor(r),
      };

  MathProblem _pickMultipleVariants(Random r) => switch (r.nextInt(4)) {
        0 => _pickMultiple(r),
        1 => _pickNotMultiple(r),
        2 => _pickNthMultiple(r),
        _ => _pickCommonMultipleBasic(r),
      };

  MathProblem _listDivisorsVariants(Random r) => switch (r.nextInt(3)) {
        0 => _listDivisors(r),
        1 => _listProperDivisors(r),
        _ => _listDivisorsMc(r),
      };

  /// 약수의 개수: 소인수분해 → (지수+1)의 곱
  /// 유형: 개수 구하기 / 가장 많은 것 / 가장 적은 것
  MathProblem _divisorCountVariants(Random r) => switch (r.nextInt(5)) {
        0 || 1 || 2 => _divisorCountByPrime(r),
        3 => _divisorCountMost(r),
        _ => _divisorCountLeast(r),
      };

  /// A~B 구간에서 C의 배수 개수 (배수의 개수 전용)
  MathProblem _multipleCountVariants(Random r) => switch (r.nextInt(4)) {
        0 => _multiplesFromAtoB(r, compact: true),
        1 => _multiplesFromAtoB(r, compact: false),
        2 => _multiplesFromAtoB(r, large: true),
        _ => _multiplesFromAtoB(r, large: true, wordingFromTo: true),
      };

  /// 약수: 자연수 a가 자연수 b의 약수 ⇔ b ÷ a 가 나누어떨어짐 (나머지 0)
  MathProblem _divisorMeaningDivide(Random r) {
    final n = _pickComposite(r, min: 12, max: 60);
    final d = _pickProperDivisor(n, r);
    final options = ['배수', '공배수', '약수', '공약수']..shuffle(r);
    final answerIndex = options.indexOf('약수') + 1;
    return _choice(
      question: '$n을 $d로 나누면 나누어떨어집니다. $d는 $n의 무엇인가요?',
      answerIndex: answerIndex,
      options: options,
      explanation:
          '어떤 수를 나누어떨어지게 하는 수를 그 수의 약수라고 합니다.\n'
          '$n ÷ $d = ${n ~/ d} (나머지 0) → $d는 $n의 약수입니다.\n'
          '(배수는 반대로 「$d의 배수」가 $n인 관계입니다.)',
    );
  }

  MathProblem _divisorMeaningDefinition(Random r) {
    final n = _pickComposite(r, min: 12, max: 48);
    final d = _pickProperDivisor(n, r);
    final options = [
      '어떤 수에 자연수를 곱해서 $n을 만들 수 있는 수', // 배수 쪽 오개념
      '$n을 나누어떨어지게 하는 자연수', // 정답
      '$n보다 작은 모든 자연수',
      '$n의 배수인 모든 수',
    ];
    // 보기 순서를 섞되 정답 위치 추적
    final shuffled = List<String>.from(options)..shuffle(r);
    final answerIndex = shuffled.indexOf(options[1]) + 1;
    return _choice(
      question: '약수의 뜻으로 알맞은 것은?',
      answerIndex: answerIndex,
      options: shuffled,
      explanation:
          '약수: 어떤 수를 나누었을 때 나머지가 0이 되게 하는 자연수.\n'
          '예: $d는 $n의 약수입니다. ($n ÷ $d = ${n ~/ d})\n'
          '※ 「곱해서 만든다」는 배수의 뜻에 가깝습니다.',
    );
  }

  MathProblem _divisorMeaningNotDivisor(Random r) {
    final n = _pickComposite(r, min: 24, max: 72);
    final nonDivisors = [
      for (var c = 2; c < n; c++)
        if (n % c != 0) c,
    ];
    if (nonDivisors.isEmpty) return _divisorMeaningDivide(r);
    final wrong = nonDivisors[r.nextInt(min(nonDivisors.length, 20))];
    final right = _pickProperDivisor(n, r);
    // 보기: 약수가 아닌 것 1개 + 실제 약수 3개
    final divs = _divisors(n);
    final distractors = <int>{1, n, right};
    for (final d in divs) {
      if (distractors.length >= 3) break;
      if (d != wrong) distractors.add(d);
    }
    final options = _numericOptions(
      correct: wrong,
      random: r,
      distractors: distractors.toList(),
      // 오답 채우기: 약수만 (정답이 아닌 약수)
      predicate: (c) => c > 0 && c != wrong && n % c == 0,
    );
    // 정답이 옵션에 있는지 보장
    if (!options.contains(wrong)) {
      options[0] = wrong;
      options.shuffle(r);
    }
    return _choice(
      question: '다음 중 $n의 약수가 아닌 것은?',
      answerIndex: options.indexOf(wrong) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$n ÷ $wrong 는 나누어떨어지지 않으므로 $wrong는 약수가 아닙니다.\n'
          '예: $right는 $n ÷ $right = ${n ~/ right} 이므로 약수입니다.',
    );
  }

  MathProblem _divisorMeaningFactorPair(Random r) {
    final n = _pickComposite(r, min: 12, max: 48);
    final pairs = <(int, int)>[
      for (var a = 2; a * a <= n; a++)
        if (n % a == 0) (a, n ~/ a),
    ];
    if (pairs.isEmpty) return _divisorMeaningDivide(r);
    final (a, b) = pairs[r.nextInt(pairs.length)];
    final correct = '둘 다 $n의 약수이다';
    final options = [
      '둘 다 $n의 배수이다',
      correct,
      '$a만 $n의 약수이고 $b는 배수이다',
      '둘 다 $n의 공약수이다',
    ]..shuffle(r);
    return _choice(
      question: '$n = $a × $b 입니다. $a와 $b에 대한 설명으로 옳은 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '곱해서 $n이 되는 두 자연수 $a, $b는 모두 $n을 나누어떨어지게 합니다.\n'
          '→ $a, $b 모두 $n의 약수입니다.\n'
          '($n ÷ $a = $b, $n ÷ $b = $a)',
    );
  }

  MathProblem _divisorMeaningTrueFalse(Random r) {
    final n = _pickComposite(r, min: 20, max: 60);
    final d = _pickProperDivisor(n, r);
    final isTrue = r.nextBool();
    if (isTrue) {
      return _choice(
        question: '「$d는 $n의 약수이다.」이 문장은 참인가, 거짓인가?',
        answerIndex: 1,
        options: const ['참', '거짓'],
        explanation: '$n ÷ $d = ${n ~/ d} (나머지 0) 이므로 참입니다.',
      );
    }
    // 반드시 약수가 아닌 수 고르기
    var wrong = 2 + r.nextInt(n - 2);
    var tries = 0;
    while (n % wrong == 0 && tries < 40) {
      wrong = 2 + r.nextInt(n - 2);
      tries++;
    }
    if (n % wrong == 0) return _divisorMeaningTrueFalse(r);
    return _choice(
      question: '「$wrong는 $n의 약수이다.」이 문장은 참인가, 거짓인가?',
      answerIndex: 2,
      options: const ['참', '거짓'],
      explanation:
          '$n ÷ $wrong 는 나누어떨어지지 않으므로 거짓입니다.\n'
          '(참고: $d는 $n의 약수입니다.)',
    );
  }

  MathProblem _divisorMeaningRemainderZero(Random r) {
    final n = _pickComposite(r, min: 15, max: 50);
    final d = _pickProperDivisor(n, r);
    final q = n ~/ d;
    final options = [
      '몫이 $q이고 나머지가 0이다',
      '몫이 0이고 나머지가 $q이다',
      '몫과 나머지가 모두 $d이다',
      '나누어떨어지지 않는다',
    ]..shuffle(r);
    final correct = '몫이 $q이고 나머지가 0이다';
    return _choice(
      question: '$d가 $n의 약수일 때, $n ÷ $d 에 대한 설명으로 옳은 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '약수이면 나누어떨어지므로 나머지 = 0 입니다.\n'
          '$n = $d × $q + 0',
    );
  }

  MathProblem _divisorMeaningOneAndSelf(Random r) {
    final n = 10 + r.nextInt(40);
    final correct = '1과 $n';
    final options = [
      '0과 $n',
      correct,
      '$n과 ${n + 1}',
      '2와 $n',
    ]..shuffle(r);
    return _choice(
      question: '자연수 $n의 약수 중, 모든 자연수가 공통으로 갖는 약수는?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '모든 자연수는 1과 자기 자신을 약수로 가집니다.\n'
          '$n ÷ 1 = $n,  $n ÷ $n = 1 (모두 나머지 0)',
    );
  }

  MathProblem _divisorMeaningExamplePick(Random r) {
    // 구체적 수에서 약수 고르기 (정의 연습)
    final n = _pickComposite(r, min: 12, max: 36);
    final d = _pickProperDivisor(n, r);
    final non = [
      for (var c = 2; c < n && c != d; c++)
        if (n % c != 0) c,
    ];
    if (non.isEmpty) return _divisorMeaningDivide(r);
    final wrong1 = non[r.nextInt(non.length)];
    final wrong2 = non[(r.nextInt(non.length) + 1) % non.length];
    final wrong3 = n + 1;
    final options = _numericOptions(
      correct: d,
      random: r,
      distractors: [wrong1, wrong2, wrong3],
      predicate: (c) => c != d && (n % c != 0 || c > n),
    );
    return _choice(
      question: '다음 중 $n의 약수는?',
      answerIndex: options.indexOf(d) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$n ÷ $d = ${n ~/ d} 이므로 $d는 $n의 약수입니다.',
    );
  }

  int _pickComposite(Random r, {required int min, required int max}) {
    for (var t = 0; t < 30; t++) {
      final n = min + r.nextInt(max - min + 1);
      if (_divisors(n).length > 2) return n; // 1, n 외에 약수 있음
    }
    return 24;
  }

  /// 배수: 자연수 m이 자연수 b의 배수 ⇔ m = b × (자연수) ⇔ m ÷ b 나머지 0
  MathProblem _multipleMeaningProduct(Random r) {
    final base = 3 + r.nextInt(9);
    final k = 2 + r.nextInt(8);
    final multiple = base * k;
    final options = ['약수', '공약수', '최소공배수', '배수']..shuffle(r);
    return _choice(
      question: '$multiple = $base × $k 이므로 $multiple은 $base의 무엇인가요?',
      answerIndex: options.indexOf('배수') + 1,
      options: options,
      explanation:
          '어떤 수의 배수는 그 수에 자연수를 곱한 수입니다.\n'
          '$multiple = $base × $k → $multiple은 $base의 배수입니다.\n'
          '(약수는 반대로 「$base는 $multiple의 약수」인 관계입니다.)',
    );
  }

  MathProblem _multipleMeaningDefinition(Random r) {
    final base = 3 + r.nextInt(8);
    final example = base * (2 + r.nextInt(4));
    // ※ 「$base로 나누어떨어지는 수」도 배수 정의와 동치이므로 오답으로 두지 않는다.
    final correct = '$base에 자연수를 곱해서 얻은 수';
    final options = [
      '$base를 나누어떨어지게 하는 자연수', // 약수의 뜻 (기준이 반대)
      '$base보다 작은 모든 자연수',
      correct,
      '$base의 약수인 수',
    ];
    final shuffled = List<String>.from(options)..shuffle(r);
    final answerIndex = shuffled.indexOf(correct) + 1;
    return _choice(
      question: '배수의 뜻으로 알맞은 것은?',
      answerIndex: answerIndex,
      options: shuffled,
      explanation:
          '배수: 어떤 수에 자연수를 곱하여 얻은 수.\n'
          '예: $example = $base × ${example ~/ base} → $example은 $base의 배수.\n'
          '※ 「$base를 나누어떨어지게 하는 수」는 약수의 뜻입니다.',
    );
  }

  MathProblem _multipleMeaningNotMultiple(Random r) {
    final base = 4 + r.nextInt(8);
    // 배수가 아닌 수 1개 + 실제 배수 3개
    var wrong = base + 1 + r.nextInt(base - 1);
    var tries = 0;
    while (wrong % base == 0 && tries < 40) {
      wrong = base + 1 + r.nextInt(base * 4);
      tries++;
    }
    if (wrong % base == 0) return _multipleMeaningProduct(r);
    final right = base * (2 + r.nextInt(5));
    final distractors = <int>{base, base * 2, base * 3, right};
    distractors.remove(wrong);
    final options = _numericOptions(
      correct: wrong,
      random: r,
      distractors: distractors.toList(),
      // 오답 채우기: 실제 배수만 (정답이 아닌 배수)
      predicate: (c) => c > 0 && c != wrong && c % base == 0,
    );
    if (!options.contains(wrong)) {
      options[0] = wrong;
      options.shuffle(r);
    }
    return _choice(
      question: '다음 중 $base의 배수가 아닌 것은?',
      answerIndex: options.indexOf(wrong) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$wrong ÷ $base 는 나누어떨어지지 않으므로 $wrong는 배수가 아닙니다.\n'
          '예: $right = $base × ${right ~/ base} 이므로 $right는 $base의 배수입니다.',
    );
  }

  MathProblem _multipleMeaningSequence(Random r) {
    final base = 3 + r.nextInt(7);
    final startK = 1 + r.nextInt(2);
    final terms = [for (var k = startK; k < startK + 4; k++) base * k];
    final next = base * (startK + 4);
    final options = _numericOptions(
      correct: next,
      random: r,
      distractors: [
        terms.last + 1,
        terms.last + base + 1,
        next + 1,
        base * (startK + 5),
      ],
      // 다음 항이 아닌 수 (배수여도 다음 항이 아니면 오답)
      predicate: (c) => c != next && c > 0,
    );
    return _choice(
      question: '${terms.join(', ')}, ... 다음 수는?',
      answerIndex: options.indexOf(next) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$base의 배수를 작은 것부터(또는 연속으로) 나열한 수열입니다.\n'
          '공차 $base → 다음 수 = $base × ${startK + 4} = $next',
    );
  }

  MathProblem _multipleMeaningTrueFalse(Random r) {
    final base = 3 + r.nextInt(9);
    final k = 2 + r.nextInt(7);
    final m = base * k;
    final isTrue = r.nextBool();
    if (isTrue) {
      return _choice(
        question: '「$m은 $base의 배수이다.」이 문장은 참인가, 거짓인가?',
        answerIndex: 1,
        options: const ['참', '거짓'],
        explanation: '$m = $base × $k (나머지 0) 이므로 참입니다.',
      );
    }
    // 반드시 배수가 아닌 수
    var wrong = m + 1;
    var tries = 0;
    while (wrong % base == 0 && tries < 40) {
      wrong = m + 1 + r.nextInt(base);
      tries++;
    }
    if (wrong % base == 0) return _multipleMeaningTrueFalse(r);
    return _choice(
      question: '「$wrong은 $base의 배수이다.」이 문장은 참인가, 거짓인가?',
      answerIndex: 2,
      options: const ['참', '거짓'],
      explanation:
          '$wrong ÷ $base 는 나누어떨어지지 않으므로 거짓입니다.\n'
          '(참고: $m = $base × $k 이므로 $m은 $base의 배수입니다.)',
    );
  }

  MathProblem _multipleMeaningRemainderZero(Random r) {
    final base = 3 + r.nextInt(8);
    final k = 2 + r.nextInt(6);
    final m = base * k;
    final correct = '몫이 $k이고 나머지가 0이다';
    final options = [
      correct,
      '몫이 0이고 나머지가 $k이다',
      '몫과 나머지가 모두 $base이다',
      '나누어떨어지지 않는다',
    ]..shuffle(r);
    return _choice(
      question: '$m이 $base의 배수일 때, $m ÷ $base 에 대한 설명으로 옳은 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '배수이면 그 수로 나누어떨어지므로 나머지 = 0 입니다.\n'
          '$m = $base × $k + 0',
    );
  }

  MathProblem _multipleMeaningOneAndSelf(Random r) {
    final n = 5 + r.nextInt(20);
    // 모든 자연수는 1의 배수, 자기 자신의 배수
    final style = r.nextInt(3);
    if (style == 0) {
      final correct = '1의 배수이다';
      final options = [
        correct,
        '0의 배수이다',
        '자기 자신의 약수만 된다',
        '배수가 될 수 없다',
      ]..shuffle(r);
      return _choice(
        question: '자연수 $n에 대한 설명으로 옳은 것은?',
        answerIndex: options.indexOf(correct) + 1,
        options: options,
        explanation:
            '모든 자연수는 1 × 그 자신 이므로 1의 배수입니다.\n'
            '$n = 1 × $n',
      );
    }
    if (style == 1) {
      final correct = '$n은 $n의 배수이다';
      final options = [
        '$n은 $n의 배수가 아니다',
        correct,
        '배수는 항상 원래 수보다 커야 한다',
        '1만 $n의 배수이다',
      ]..shuffle(r);
      return _choice(
        question: '다음 중 옳은 것은?',
        answerIndex: options.indexOf(correct) + 1,
        options: options,
        explanation:
            '자기 자신 × 1 = 자기 자신이므로, 모든 자연수는 자기 자신의 배수입니다.\n'
            '$n = $n × 1',
      );
    }
    final correct = '1의 배수이고, 동시에 $n의 배수이다';
    final options = [
      '0의 배수이고, $n의 약수이다',
      correct,
      '2의 배수이고, ${n + 1}의 배수이다',
      '배수가 될 수 없다',
    ]..shuffle(r);
    return _choice(
      question: '자연수 $n에 항상 성립하는 배수 관계는?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '모든 자연수는 1의 배수이고, 동시에 자기 자신의 배수입니다.\n'
          '$n = 1 × $n = $n × 1',
    );
  }

  MathProblem _multipleMeaningExamplePick(Random r) {
    final base = 3 + r.nextInt(8);
    final k = 2 + r.nextInt(6);
    final m = base * k;
    // 배수가 아닌 오답 3개
    final non = <int>[];
    for (var c = m - base + 1; c < m + base * 2 && non.length < 8; c++) {
      if (c > 0 && c != m && c % base != 0) non.add(c);
    }
    if (non.length < 2) return _multipleMeaningProduct(r);
    non.shuffle(r);
    final options = _numericOptions(
      correct: m,
      random: r,
      distractors: [non[0], non[1 % non.length], non.length > 2 ? non[2] : m + 1],
      predicate: (c) => c != m && c > 0 && c % base != 0,
    );
    return _choice(
      question: '다음 중 $base의 배수는?',
      answerIndex: options.indexOf(m) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$m = $base × $k 이므로 $m은 $base의 배수입니다.',
    );
  }

  MathProblem _pickDivisor(Random r) {
    final n = 20 + r.nextInt(81);
    final divisors = _divisors(n).where((d) => d > 1 && d < n).toList();
    if (divisors.isEmpty) return _pickDivisor(Random(r.nextInt(1 << 31)));
    final divisor = divisors[r.nextInt(divisors.length)];
    final options = _divisorOptions(n: n, divisor: divisor, random: r);
    return _choice(
      question: '$n의 약수는 어느 것인가요?',
      answerIndex: options.indexOf(divisor) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$n ÷ $divisor = ${n ~/ divisor}이므로 $divisor는 약수입니다.',
    );
  }

  MathProblem _pickNotDivisor(Random r) {
    // 합성수만 (소수면 진약수가 없어 오답 보기를 약수로 채우기 어려움)
    final n = _pickComposite(r, min: 24, max: 96);
    final divs = _divisors(n);
    final nonDivisors = [
      for (var c = 2; c < n; c++)
        if (n % c != 0) c,
    ];
    if (nonDivisors.isEmpty || divs.length < 3) return _pickDivisor(r);
    final wrong = nonDivisors[r.nextInt(min(nonDivisors.length, 30))];
    // 오답 보기 = 실제 약수만 (정답 wrong 제외)
    final options = _numericOptions(
      correct: wrong,
      random: r,
      distractors: [1, n, ...divs.where((d) => d != wrong && d > 1)],
      predicate: (c) => c != wrong && c > 0 && n % c == 0,
    );
    if (!options.contains(wrong) ||
        options.where((o) => o != wrong && n % o != 0).isNotEmpty) {
      // 안전망: 약수 3개 + 비약수 1개
      final safe = <int>{wrong, 1, n};
      for (final d in divs) {
        if (safe.length >= 4) break;
        if (d != wrong) safe.add(d);
      }
      final list = safe.take(4).toList()..shuffle(r);
      if (!list.contains(wrong)) {
        list[0] = wrong;
        list.shuffle(r);
      }
      return _choice(
        question: '다음 중 $n의 약수가 아닌 것은?',
        answerIndex: list.indexOf(wrong) + 1,
        options: [for (final o in list) '$o'],
        explanation:
            '$n ÷ $wrong 는 나누어떨어지지 않으므로 $wrong는 약수가 아닙니다.\n'
            '약수 예: ${divs.take(4).join(', ')}',
      );
    }
    return _choice(
      question: '다음 중 $n의 약수가 아닌 것은?',
      answerIndex: options.indexOf(wrong) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$n ÷ $wrong 는 나누어떨어지지 않으므로 $wrong는 약수가 아닙니다.',
    );
  }

  MathProblem _pickSmallestProperDivisor(Random r) {
    final n = _pickComposite(r, min: 12, max: 72);
    final proper = _divisors(n).where((d) => d > 1 && d < n).toList();
    if (proper.isEmpty) return _pickDivisor(r);
    final answer = proper.first;
    // 오답: 다른 진약수·비약수 (answer보다 작으면 안 됨 — 정답이 유일 최소)
    final options = _numericOptions(
      correct: answer,
      random: r,
      distractors: [
        if (proper.length > 1) proper.last,
        if (proper.length > 2) proper[proper.length ~/ 2],
        n - 1,
        n ~/ 2 == answer ? n - 2 : n ~/ 2,
        1, // 1은 제외 조건이므로 오답
      ],
      predicate: (c) => c != answer && c > 0,
    );
    return _choice(
      question: '$n의 약수 중 1과 $n을 제외하고 가장 작은 약수는?',
      answerIndex: options.indexOf(answer) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '1과 자기 자신을 제외한 약수: ${proper.join(', ')}\n'
          '그중 가장 작은 값은 $answer입니다.',
    );
  }

  MathProblem _pickLargestProperDivisor(Random r) {
    final n = _pickComposite(r, min: 15, max: 80);
    final proper = _divisors(n).where((d) => d > 1 && d < n).toList();
    if (proper.isEmpty) return _pickDivisor(r);
    final answer = proper.last; // n 제외 최대 = n/최소소인수
    final options = _numericOptions(
      correct: answer,
      random: r,
      distractors: [
        if (proper.length > 1) proper.first,
        1,
        n - 1,
        answer == n ~/ 2 ? answer - 1 : n ~/ 2,
      ],
      predicate: (c) => c != answer && c > 0 && c != n,
    );
    return _choice(
      question: '$n의 약수 중 $n을 제외하고 가장 큰 약수는?',
      answerIndex: options.indexOf(answer) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$n = $answer × ${n ~/ answer} 이므로, $n 자신을 제외한 가장 큰 약수는 $answer입니다.',
    );
  }

  MathProblem _pickMultiple(Random r) {
    final base = 4 + r.nextInt(9);
    final k = 2 + r.nextInt(10);
    final multiple = base * k;
    final options = _multipleOptions(base: base, multiple: multiple, random: r);
    return _choice(
      question: '$base의 배수는 어느 것인가요?',
      answerIndex: options.indexOf(multiple) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$multiple = $base × $k 이므로 $multiple은 $base의 배수입니다.',
    );
  }

  MathProblem _pickNotMultiple(Random r) {
    final base = 5 + r.nextInt(8);
    var wrong = base + 2 + r.nextInt(base);
    var tries = 0;
    while (wrong % base == 0 && tries < 40) {
      wrong = base + 1 + r.nextInt(base * 5);
      tries++;
    }
    if (wrong % base == 0) return _pickMultiple(r);
    final options = _numericOptions(
      correct: wrong,
      random: r,
      distractors: [base, base * 2, base * 3, base * 4, base * 5],
      // 오답 보기 = 실제 배수만
      predicate: (c) => c != wrong && c > 0 && c % base == 0 && c <= 120,
    );
    return _choice(
      question: '다음 중 $base의 배수가 아닌 것은?',
      answerIndex: options.indexOf(wrong) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '$wrong ÷ $base 는 나누어떨어지지 않으므로 $wrong는 $base의 배수가 아닙니다.',
    );
  }

  MathProblem _pickNthMultiple(Random r) {
    final base = 3 + r.nextInt(8);
    final n = 3 + r.nextInt(6);
    final answer = base * n;
    final options = _numericOptions(
      correct: answer,
      random: r,
      distractors: [base * (n - 1), base * (n + 1), base + n],
    );
    return _choice(
      question: '$base의 배수를 작은 것부터 나열할 때 $n번째 수는?',
      answerIndex: options.indexOf(answer) + 1,
      options: [for (final o in options) '$o'],
      explanation: '${[for (var k = 1; k <= n; k++) base * k].join(', ')} → $n번째는 $answer',
    );
  }

  MathProblem _pickCommonMultipleBasic(Random r) {
    final a = 4 + r.nextInt(4) * 2; // 4,6,8,10
    final b = 6 + r.nextInt(4) * 2; // 6,8,10,12
    final l = _lcm(a, b);
    // 「공통 배수」인데 최소공배수×2 등 다른 공배수를 오답에 넣으면 정답이 여러 개 됨.
    // 정답은 최소공배수 하나, 오답은 공통 배수가 아닌 수만.
    final candidates = <int>[
      a,
      b,
      a + b,
      a * b,
      (a - 1).clamp(1, 999),
      b + 1,
      l + a,
      l - 1,
    ];
    final distractors = <int>[
      for (final c in candidates)
        if (c > 0 && c != l && (c % a != 0 || c % b != 0)) c,
    ];
    // a 또는 b 자체가 상대방의 배수면 공배수이므로 제외됨 — 부족하면 채움
    var fill = 2;
    while (distractors.length < 3 && fill < 200) {
      if (fill != l && (fill % a != 0 || fill % b != 0)) {
        distractors.add(fill);
      }
      fill++;
    }
    final options = _numericOptions(
      correct: l,
      random: r,
      distractors: distractors,
      predicate: (c) => c != l && c > 0 && (c % a != 0 || c % b != 0),
    );
    return _choice(
      question: '다음 중 $a와 $b의 공통 배수는?',
      answerIndex: options.indexOf(l) + 1,
      options: [for (final o in options) '$o'],
      explanation:
          '공통 배수: $a, $b 모두의 배수.\n'
          '$a와 $b의 최소공배수는 $l이므로 $l은 공통 배수입니다.\n'
          '(보기 중 공통 배수는 $l뿐입니다.)',
    );
  }

  MathProblem _listDivisors(Random r) {
    final n = 12 + r.nextInt(36);
    final divs = _divisors(n);
    final answer = divs.join(', ');
    return MathProblem(
      question: '$n의 약수를 모두 나열하세요. (작은 수부터, 쉼표로 구분)',
      answer: answer,
      explanation: '약수: $answer (총 ${divs.length}개)',
      horizontalLayout: true,
    );
  }

  MathProblem _listProperDivisors(Random r) {
    final n = 12 + r.nextInt(30);
    final divs = _divisors(n).where((d) => d < n).toList();
    final answer = divs.join(', ');
    return MathProblem(
      question: '$n의 약수 중 $n 자신을 제외하고 모두 나열하세요. (쉼표로 구분)',
      answer: answer,
      explanation: '$n을 제외한 약수: $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _listDivisorsMc(Random r) {
    final n = _pickComposite(r, min: 12, max: 48);
    final divs = _divisors(n);
    final correct = divs.join(', ');
    // 오답: 일부 누락·순서 오류·비약수 포함 (정답 문자열과 다르게)
    final wrongs = <String>{
      divs.where((d) => d != n).join(', '), // 자기 자신 누락
      divs.where((d) => d != 1).join(', '), // 1 누락
      if (divs.length > 2)
        '${divs.first}, ${divs.last}' // 양 끝만
      else
        '${divs.first}, ${divs.last + 1}',
      [...divs, divs.last + 1].join(', '), // 비약수 추가
      divs.reversed.join(', '), // 큰 수부터 (작은 수부터 요구 시 오답)
    }..remove(correct);
    // 소수 등으로 오답이 부족하면 보강
    if (wrongs.length < 3) {
      wrongs.add('${divs.join(', ')}, ${n + 1}');
      wrongs.add(divs.where((d) => d < n).join(', '));
    }
    final options = _uniqueStringOptions(
      correct: correct,
      candidates: wrongs.toList(),
      random: r,
    );
    return _choice(
      question: '$n의 약수를 작은 수부터 모두 고른 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: '전체 약수(작은 수부터): $correct',
    );
  }

  /// n = p1^a1 × p2^a2 × …  →  약수 개수 = (a1+1)(a2+1)…
  MathProblem _divisorCountByPrime(Random r) {
    final n = _pickNiceDivisorCountNumber(r);
    final factors = _primeFactors(n);
    final count = _divisorCountOf(n);
    final factStr = _formatPrimeFactorization(factors);
    final formulaParts = [
      for (final e in factors.values) '(${e}+1)',
    ];
    final formula = formulaParts.join('×');
    final expand = [
      for (final e in factors.values) '${e + 1}',
    ].join('×');
    return MathProblem(
      question: '$n의 약수는 모두 몇 개인가요?',
      answer: '$count',
      explanation:
          '【소인수분해로 약수의 개수】\n'
          '① 소인수분해: $n = $factStr\n'
          '② 공식: 각 소인수의 (지수 + 1)을 모두 곱한다.\n'
          '   약수의 개수 = $formula = $expand = $count\n'
          '③ 검산(나열): ${_divisors(n).join(', ')} → $count개',
      horizontalLayout: true,
      hint:
          'n = pᵃ × qᵇ × … 이면 약수 개수 = (a+1)(b+1)…\n'
          '먼저 소인수분해한 뒤 지수에 1을 더해 곱하세요.',
    );
  }

  /// 보기 중 약수의 개수가 가장 많은 수 (개수는 보기에 숨김)
  MathProblem _divisorCountMost(Random r) {
    final pool = _pickDistinctDivisorCountPool(r, wantMost: true);
    if (pool == null) return _divisorCountByPrime(r);
    final (numbers, winner, counts) = pool;
    final options = [for (final n in numbers) '$n']..shuffle(r);
    return _choice(
      question: '다음 중 약수의 개수가 가장 많은 수는?',
      answerIndex: options.indexOf('$winner') + 1,
      options: options,
      explanation: _explainDivisorCountCompare(
        numbers: numbers,
        counts: counts,
        highlight: winner,
        mode: '가장 많은',
      ),
    );
  }

  /// 보기 중 약수의 개수가 가장 적은 수
  MathProblem _divisorCountLeast(Random r) {
    final pool = _pickDistinctDivisorCountPool(r, wantMost: false);
    if (pool == null) return _divisorCountByPrime(r);
    final (numbers, winner, counts) = pool;
    final options = [for (final n in numbers) '$n']..shuffle(r);
    return _choice(
      question: '다음 중 약수의 개수가 가장 적은 수는?',
      answerIndex: options.indexOf('$winner') + 1,
      options: options,
      explanation: _explainDivisorCountCompare(
        numbers: numbers,
        counts: counts,
        highlight: winner,
        mode: '가장 적은',
      ),
    );
  }

  /// 비교용 4수: 정답(최다/최소)이 유일하게 정해지도록 구성
  (List<int>, int, Map<int, int>)? _pickDistinctDivisorCountPool(
    Random r, {
    required bool wantMost,
  }) {
    for (var attempt = 0; attempt < 40; attempt++) {
      final candidates = <int>{};
      while (candidates.length < 4) {
        candidates.add(_pickNiceDivisorCountNumber(r));
      }
      final numbers = candidates.toList()..shuffle(r);
      final counts = <int, int>{
        for (final n in numbers) n: _divisorCountOf(n),
      };
      final values = counts.values.toList()..sort();
      if (wantMost) {
        final maxC = values.last;
        final winners = numbers.where((n) => counts[n] == maxC).toList();
        if (winners.length != 1) continue;
        // 최소 하나는 개수가 달라야 의미가 있음 (이미 unique max)
        if (values.first == maxC) continue;
        return (numbers, winners.single, counts);
      } else {
        final minC = values.first;
        final winners = numbers.where((n) => counts[n] == minC).toList();
        if (winners.length != 1) continue;
        if (values.last == minC) continue;
        return (numbers, winners.single, counts);
      }
    }
    return null;
  }

  String _explainDivisorCountCompare({
    required List<int> numbers,
    required Map<int, int> counts,
    required int highlight,
    required String mode,
  }) {
    final buf = StringBuffer('【소인수분해로 각각 개수 구하기】\n');
    for (final n in numbers) {
      final f = _primeFactors(n);
      final c = counts[n]!;
      final fact = _formatPrimeFactorization(f);
      final mul = [for (final e in f.values) '(${e}+1)'].join('×');
      final exp = [for (final e in f.values) '${e + 1}'].join('×');
      buf.writeln('• $n = $fact → $mul = $exp = $c개');
    }
    buf.writeln('\n→ 약수의 개수가 $mode 수: $highlight '
        '(${counts[highlight]}개)');
    return buf.toString().trimRight();
  }

  /// 소인수분해 연습에 적합한 수 (너무 크지 않고 지수가 드러남)
  int _pickNiceDivisorCountNumber(Random r) {
    const pool = [
      12, 18, 20, 24, 28, 30, 36, 40, 42, 45, 48, 54, 56, 60, 63, 72, 75, 80,
      84, 90, 96, 100, 108, 112, 120, 126, 135, 144, 150, 160, 180, 200,
      // 소수·소수제곱 (개수 2·3 — 최소 비교용)
      11, 13, 17, 19, 23, 25, 27, 32, 49, 64, 81,
    ];
    return pool[r.nextInt(pool.length)];
  }

  Map<int, int> _primeFactors(int n) {
    final factors = <int, int>{};
    var x = n.abs();
    if (x <= 1) return factors;
    for (var p = 2; p * p <= x; p++) {
      var e = 0;
      while (x % p == 0) {
        x ~/= p;
        e++;
      }
      if (e > 0) factors[p] = e;
    }
    if (x > 1) factors[x] = (factors[x] ?? 0) + 1;
    return factors;
  }

  int _divisorCountOf(int n) {
    if (n <= 0) return 0;
    var count = 1;
    for (final e in _primeFactors(n).values) {
      count *= (e + 1);
    }
    return count;
  }

  String _formatPrimeFactorization(Map<int, int> factors) {
    if (factors.isEmpty) return '1';
    final parts = <String>[];
    final keys = factors.keys.toList()..sort();
    for (final p in keys) {
      final e = factors[p]!;
      if (e == 1) {
        parts.add('$p');
      } else {
        parts.add('$p${_exponentSuperscript(e)}');
      }
    }
    return parts.join(' × ');
  }

  String _exponentSuperscript(int e) => switch (e) {
        2 => '²',
        3 => '³',
        4 => '⁴',
        5 => '⁵',
        6 => '⁶',
        7 => '⁷',
        _ => mmSup(e),
      };

  /// A부터 B까지 C의 배수 개수
  /// 개수 = ⌊B/C⌋ − ⌈A/C⌉ + 1 = ⌊B/C⌋ − ⌊(A−1)/C⌋
  MathProblem _multiplesFromAtoB(
    Random r, {
    bool compact = false,
    bool large = false,
    bool wordingFromTo = false,
  }) {
    final bases = large ? [4, 5, 6, 7, 8, 9, 10, 12] : [3, 4, 5, 6, 7, 8, 9];
    var c = bases[r.nextInt(bases.length)];
    var a = 1;
    var b = c * 10;
    var startK = 1;
    var endK = 10;
    var ok = false;
    for (var t = 0; t < 40; t++) {
      c = bases[r.nextInt(bases.length)];
      if (large) {
        a = 10 + r.nextInt(40);
        b = a + 80 + r.nextInt(150);
      } else if (compact) {
        a = 1 + r.nextInt(15);
        b = a + 20 + r.nextInt(40);
      } else {
        a = 5 + r.nextInt(30);
        b = a + 40 + r.nextInt(80);
      }
      startK = a % c == 0 ? a ~/ c : a ~/ c + 1;
      endK = b ~/ c;
      if (startK >= 1 && startK <= endK) {
        ok = true;
        break;
      }
    }
    if (!ok) {
      c = 6;
      a = 20;
      b = 200;
      startK = a % c == 0 ? a ~/ c : a ~/ c + 1;
      endK = b ~/ c;
    }
    final first = c * startK;
    final last = c * endK;
    final count = endK - startK + 1;
    final byFormula = endK - (a - 1) ~/ c;
    final question = wordingFromTo
        ? '$a부터 $b까지 $c의 배수는 모두 몇 개인가요?'
        : '$a 이상 $b 이하에서 $c의 배수는 모두 몇 개인가요?';
    return MathProblem(
      question: question,
      answer: '$count',
      explanation:
          '【$a ~ $b 에서 $c의 배수 개수】\n'
          '① 구간 안 가장 작은 $c의 배수 (≥ $a)\n'
          '   $a ÷ $c = ${a ~/ c} … ${a % c}\n'
          '${a % c == 0 ? '   → 시작 번호 = $startK, 시작 배수 = $first\n' : '   → 시작 번호 = ${a ~/ c}+1 = $startK, 시작 배수 = $c×$startK = $first\n'}'
          '② 구간 안 가장 큰 $c의 배수 (≤ $b)\n'
          '   $b ÷ $c = $endK … ${b % c}\n'
          '   → 끝 번호 = $endK, 끝 배수 = $c×$endK = $last\n'
          '③ 개수 = $endK − $startK + 1 = $count\n\n'
          '공식: 개수 = ($b ÷ $c의 몫) − (($a−1) ÷ $c의 몫)\n'
          '     = $endK − ${(a - 1) ~/ c} = $byFormula',
      horizontalLayout: true,
      hint:
          'A~B에서 C의 배수 개수\n'
          '= (B÷C 몫) − ((A−1)÷C 몫)\n'
          '또는 (끝 번호) − (시작 번호) + 1',
    );
  }

  MathProblem _divisorMultipleDistinguish(Random r) => switch (r.nextInt(4)) {
        0 => _distinguishRelation(r),
        1 => _distinguishStatement(r),
        2 => _distinguishTable(r),
        _ => _distinguishWord(r),
      };

  MathProblem _distinguishRelation(Random r) {
    final base = 4 + r.nextInt(6);
    final k = 2 + r.nextInt(5);
    final m = base * k;
    // m = base × k 이면: base는 m의 약수, m은 base의 배수 (둘 다 참)
    // 보기에는 옳은 것 하나 + 틀린 것
    final correct = r.nextBool()
        ? '$base는 $m의 약수이다'
        : '$m은 $base의 배수이다';
    final options = [
      correct,
      '$m은 $base의 약수이다',
      '$base는 $m의 배수이다',
      '$m과 $base는 서로 소이다',
    ]..shuffle(r);
    return _choice(
      question: '$m = $base × $k 일 때, 옳은 설명은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation:
          '$m = $base × $k 이므로\n'
          '• $base는 $m의 약수\n'
          '• $m은 $base의 배수\n'
          '두 관계는 함께 성립합니다.',
    );
  }

  MathProblem _distinguishStatement(Random r) {
    final n = 24 + r.nextInt(36);
    final d = _pickProperDivisor(n, r);
    final correct = '$d는 $n의 약수이고, $n은 $d의 배수이다.';
    final wrongs = [
      '$n은 $d의 약수이다.',
      '$d는 $n의 배수이다.',
      '$n과 $d는 서로 소이다.',
    ];
    final options = [correct, ...wrongs]..shuffle(r);
    return _choice(
      question: '옳은 설명은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: '나누어떨어지면 약수·배수 관계가 동시에 성립합니다.',
    );
  }

  MathProblem _distinguishTable(Random r) {
    final base = 3 + r.nextInt(5);
    final row = [for (var k = 1; k <= 4; k++) base * k];
    final options = ['${base + 1}', '$base', '${base * 2}', '${base - 1}']
      ..shuffle(r);
    return _choice(
      question: '${row.join(', ')}은 어떤 수의 배수를 나열한 것인가요?',
      answerIndex: options.indexOf('$base') + 1,
      options: options,
      explanation: '각 항이 $base × 자연수 형태이므로 $base의 배수입니다.',
    );
  }

  MathProblem _distinguishWord(Random r) {
    // 정답(줄 수)·한 줄 장수 선결정 → 총 장수 역산 (나머지 없음)
    final rows = 3 + r.nextInt(10); // 3~12
    final perRow = 2 + r.nextInt(7); // 2~8
    final cards = rows * perRow;
    return MathProblem(
      question: '카드 $cards장을 한 줄에 $perRow장씩 붙이면 몇 줄이 필요한가요?',
      answer: '$rows',
      explanation:
          '$cards ÷ $perRow = $rows (나머지 0)\n'
          '→ $perRow는 $cards의 약수, 줄 수 = $rows',
      horizontalLayout: true,
    );
  }

  /// M-DIVM-01 자연수의 구분 (중1 · 수 ≤ 150 · 세로 4지선다)
  MathProblem _oneAndSelfDivisors(Random r) => switch (r.nextInt(8)) {
        0 => _natPickPrimeFour(r),
        1 => _natPickCompositeFour(r),
        2 => _natPickNeitherFour(r),
        3 => _natCountInSeven(r, wantPrime: true),
        4 => _natCountInSeven(r, wantPrime: false),
        5 => _natDefinitionMc(r),
        6 => _natTrueStatement(r),
        _ => _natDivisorRuleMc(r),
      };

  /// 150 이하 소수 (판별·개수 연습용)
  static const _primesTo150 = [
    2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47,
    53, 59, 61, 67, 71, 73, 79, 83, 89, 97,
    101, 103, 107, 109, 113, 127, 131, 137, 139, 149,
  ];

  /// 150 이하 합성수 샘플
  static const _compositesTo150 = [
    4, 6, 8, 9, 10, 12, 14, 15, 16, 18, 20, 21, 22, 24, 25, 26, 27, 28, 30,
    32, 33, 34, 35, 36, 38, 39, 40, 42, 44, 45, 46, 48, 49, 50, 51, 52, 54, 55,
    56, 57, 58, 60, 62, 63, 64, 65, 66, 68, 69, 70, 72, 74, 75, 76, 77, 78, 80,
    81, 82, 84, 85, 86, 87, 88, 90, 91, 92, 93, 94, 95, 96, 98, 99, 100,
    105, 111, 115, 119, 121, 123, 125, 128, 133, 135, 141, 143, 145, 147,
  ];

  bool _isPrimeN(int n) {
    if (n < 2) return false;
    if (n == 2) return true;
    if (n.isEven) return false;
    for (var d = 3; d * d <= n; d += 2) {
      if (n % d == 0) return false;
    }
    return true;
  }

  String _natKind(int n) {
    if (n == 1) return '1 (소수도 합성수도 아님)';
    if (_isPrimeN(n)) return '소수';
    return '합성수';
  }

  String _natRuleHint(int n) {
    if (n == 1) return '약수가 1뿐 → 소수도 합성수도 아님';
    if (_isPrimeN(n)) return '약수가 1과 $n 뿐 → 소수';
    if (n.isEven) return '$n은 짝수(=2의 배수, 2 제외) → 합성수';
    if (n % 5 == 0) return '일의 자리가 0 또는 5 → 5의 배수 → 합성수';
    if (n % 3 == 0) {
      final digitSum = n.toString().split('').map(int.parse).fold<int>(0, (a, b) => a + b);
      return '각 자리 합 $digitSum 이(가) 3의 배수 → 3의 배수 → 합성수';
    }
    final divs = _divisors(n);
    return '약수 ${divs.join(', ')} (3개 이상) → 합성수';
  }

  /// 4개 숫자 중 소수 고르기
  MathProblem _natPickPrimeFour(Random r) {
    final p = _primesTo150[r.nextInt(_primesTo150.length)];
    final wrongs = <int>{1};
    while (wrongs.length < 3) {
      wrongs.add(_compositesTo150[r.nextInt(_compositesTo150.length)]);
    }
    final nums = [p, ...wrongs]..shuffle(r);
    final options = [for (final n in nums) '$n'];
    final correctIdx = nums.indexOf(p);
    return _choice(
      question: '다음 중 소수인 것은?',
      answerIndex: correctIdx + 1,
      options: options,
      explanation:
          '${_natRuleHint(p)}\n'
          '나머지: ${nums.where((x) => x != p).map((x) => '$x(${_natKind(x)})').join(', ')}',
      horizontalLayout: false,
    );
  }

  /// 4개 숫자 중 합성수 고르기
  MathProblem _natPickCompositeFour(Random r) {
    final c = _compositesTo150[r.nextInt(_compositesTo150.length)];
    final wrongs = <int>{1};
    while (wrongs.length < 3) {
      wrongs.add(_primesTo150[r.nextInt(_primesTo150.length)]);
    }
    final nums = [c, ...wrongs]..shuffle(r);
    final options = [for (final n in nums) '$n'];
    final correctIdx = nums.indexOf(c);
    return _choice(
      question: '다음 중 합성수인 것은?',
      answerIndex: correctIdx + 1,
      options: options,
      explanation:
          '${_natRuleHint(c)}\n'
          '합성수는 어떤 소수의 배수입니다. 1과 소수는 합성수가 아닙니다.',
      horizontalLayout: false,
    );
  }

  /// 4개 숫자 중 1(소수도 합성수도 아님) 고르기
  MathProblem _natPickNeitherFour(Random r) {
    final others = <int>{
      _primesTo150[r.nextInt(_primesTo150.length)],
      _primesTo150[r.nextInt(_primesTo150.length)],
      _compositesTo150[r.nextInt(_compositesTo150.length)],
    }..remove(1);
    while (others.length < 3) {
      others.add(_compositesTo150[r.nextInt(_compositesTo150.length)]);
    }
    final nums = [1, ...others.take(3)]..shuffle(r);
    final options = [for (final n in nums) '$n'];
    final correctIdx = nums.indexOf(1);
    return _choice(
      question: '다음 중 소수도 합성수도 아닌 것은?',
      answerIndex: correctIdx + 1,
      options: options,
      explanation:
          '1의 약수는 1뿐입니다.\n'
          '소수(약수 2개)·합성수(약수 3개 이상) 어디에도 속하지 않습니다.',
      horizontalLayout: false,
    );
  }

  /// 7개 숫자 제시 → 소수 또는 합성수 개수
  MathProblem _natCountInSeven(Random r, {required bool wantPrime}) {
    final set = <int>{};
    // 소수 2~4개, 합성수 나머지, 가끔 1 포함
    final primeTarget = 2 + r.nextInt(3);
    while (set.where(_isPrimeN).length < primeTarget) {
      set.add(_primesTo150[r.nextInt(_primesTo150.length)]);
    }
    while (set.length < 6) {
      set.add(_compositesTo150[r.nextInt(_compositesTo150.length)]);
    }
    if (r.nextBool() || set.length < 7) set.add(1);
    while (set.length < 7) {
      set.add(_compositesTo150[r.nextInt(_compositesTo150.length)]);
    }
    final list = set.take(7).toList()..shuffle(r);
    final primeCount = list.where(_isPrimeN).length;
    final compositeCount = list.where((x) => x > 1 && !_isPrimeN(x)).length;
    final count = wantPrime ? primeCount : compositeCount;
    final label = wantPrime ? '소수' : '합성수';
    final options = _numericOptions(
      correct: count,
      random: r,
      distractors: [
        count - 1,
        count + 1,
        count + 2,
        primeCount,
        compositeCount,
        list.length,
        list.where((x) => x == 1).length,
        0,
      ],
      predicate: (c) => c != count && c >= 0 && c <= 7,
    );
    final breakdown = list.map((x) => '$x(${_natKind(x)})').join('\n');
    // 7개를 두 줄로 나눠 읽기 쉽게
    final line1 = list.take(4).join(', ');
    final line2 = list.skip(4).join(', ');
    return _choice(
      question: '다음 수 중에서 ${label}는 몇 개인가요?\n\n'
          '$line1,\n'
          '$line2',
      answerIndex: options.indexOf(count) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$breakdown\n\n→ $label $count개\n'
          '(1은 소수도 합성수도 아니므로 세지 않습니다.)',
      horizontalLayout: false,
    );
  }

  /// 1·소수·합성수 정의/설명 객관식
  MathProblem _natDefinitionMc(Random r) {
    final items = <(String, String, List<String>, String)>[
      (
        '소수에 대한 설명으로 옳은 것은?',
        '1과 자기 자신만을 약수로 갖는 1보다 큰 자연수',
        [
          '약수가 1뿐인 자연수',
          '짝수인 모든 자연수',
          '약수가 3개 이상인 자연수',
          '1과 자기 자신만을 약수로 갖는 1보다 큰 자연수',
        ],
        '소수 = 약수가 정확히 2개(1과 자기 자신). 예) 2, 3, 5, 7',
      ),
      (
        '합성수에 대한 설명으로 옳은 것은?',
        '1과 자기 자신 외에 약수가 더 있는 자연수(약수 3개 이상)',
        [
          '약수가 정확히 2개인 자연수',
          '1과 자기 자신 외에 약수가 더 있는 자연수(약수 3개 이상)',
          '홀수인 모든 자연수',
          '약수가 1뿐인 자연수',
        ],
        '합성수 = 약수 3개 이상. 어떤 소수의 배수입니다. 예) 4, 9, 15',
      ),
      (
        '자연수 1에 대한 설명으로 옳은 것은?',
        '소수도 합성수도 아니다',
        [
          '가장 작은 소수이다',
          '가장 작은 합성수이다',
          '소수도 합성수도 아니다',
          '짝수이므로 합성수이다',
        ],
        '1의 약수는 1뿐이라 소수·합성수 정의에 맞지 않습니다.',
      ),
      (
        '약수의 개수로 자연수를 구분하면?',
        '1개→1, 2개→소수, 3개 이상→합성수',
        [
          '1개→소수, 2개→합성수, 3개 이상→1',
          '1개→1, 2개→소수, 3개 이상→합성수',
          '짝수→소수, 홀수→합성수',
          '작은 수→소수, 큰 수→합성수',
        ],
        '약수 개수가 구분의 기준입니다.',
      ),
    ];
    final item = items[r.nextInt(items.length)];
    final correct = item.$2;
    final options = [...item.$3]..shuffle(r);
    return _choice(
      question: item.$1,
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: item.$4,
      horizontalLayout: false,
    );
  }

  /// 배수 판정 규칙(2·3·5) 관련
  MathProblem _natDivisorRuleMc(Random r) {
    final items = <(String, String, List<String>, String)>[
      (
        '다음 중 옳은 것은?',
        '2는 짝수이지만 소수이다',
        [
          '모든 짝수는 소수이다',
          '모든 짝수는 합성수이다',
          '2는 짝수이지만 소수이다',
          '짝수는 모두 3의 배수이다',
        ],
        '2보다 큰 짝수는 2의 배수이므로 합성수입니다. 단, 2 자신은 소수입니다.',
      ),
      (
        '3의 배수인지 빠르게 보려면?',
        '각 자리 수의 합이 3의 배수인지 본다',
        [
          '일의 자리만 본다',
          '각 자리 수의 합이 3의 배수인지 본다',
          '십의 자리만 본다',
          '짝수인지 본다',
        ],
        '예) 123 → 1+2+3=6 (3의 배수) → 123은 3의 배수 → 합성수',
      ),
      (
        '5의 배수인지 빠르게 보려면?',
        '일의 자리가 0 또는 5인지 본다',
        [
          '각 자리 합이 5인지 본다',
          '일의 자리가 0 또는 5인지 본다',
          '짝수인지 본다',
          '십의 자리가 5인지 본다',
        ],
        '예) 35, 70 → 합성수(5 자신은 소수). 5로 끝나는 더 큰 수는 합성수.',
      ),
      (
        '합성수에 대한 설명으로 알맞은 것은?',
        '어떤 소수(2, 3, 5, …)의 배수이다',
        [
          '어떤 소수(2, 3, 5, …)의 배수이다',
          '반드시 홀수이다',
          '약수가 정확히 2개이다',
          '1과 같다',
        ],
        '4=2×2, 9=3×3, 15=3×5 처럼 소수의 배수로 나타납니다.',
      ),
    ];
    final item = items[r.nextInt(items.length)];
    final correct = item.$2;
    final options = [...item.$3]..shuffle(r);
    return _choice(
      question: item.$1,
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: item.$4,
      horizontalLayout: false,
    );
  }

  MathProblem _natTrueStatement(Random r) {
    final statements = <(String, String, String)>[
      (
        '1은 소수이다',
        '거짓',
        '1의 약수는 1뿐이라 소수(약수 정확히 2개)가 아닙니다.',
      ),
      (
        '2는 유일한 짝수 소수이다',
        '참',
        '2보다 큰 짝수는 2의 배수이므로 합성수입니다. 2만 짝수 소수입니다.',
      ),
      (
        '모든 홀수는 소수이다',
        '거짓',
        '9, 15, 21, 25 등 홀수 합성수가 있습니다.',
      ),
      (
        '모든 짝수는 합성수이다',
        '거짓',
        '2는 짝수이지만 소수입니다. “모든 짝수=합성수”는 틀립니다.',
      ),
      (
        '합성수는 약수가 3개 이상이다',
        '참',
        '합성수 = 1과 자기 자신 외에 약수가 더 있음 → 약수 개수 ≥ 3',
      ),
      (
        '일의 자리가 0 또는 5이면 5의 배수이다',
        '참',
        '5의 배수 판정법입니다. (5 자신은 소수, 그보다 큰 수는 합성수)',
      ),
    ];
    final s = statements[r.nextInt(statements.length)];
    final correct = s.$2;
    final options = _uniqueStringOptions(
      correct: correct,
      candidates: const ['참', '거짓', '판단 불가', '경우에 따라 다름'],
      random: r,
    );
    return _choice(
      question: '다음 설명이 참이면 「참」, 거짓이면 「거짓」을 고르세요.\n\n「${s.$1}」',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: s.$3,
      horizontalLayout: false,
    );
  }


  /// 객관식 보기 4개: 정답 1 + 서로 다른 오답 3 (중복 방지)
  List<String> _uniqueStringOptions({
    required String correct,
    required List<String> candidates,
    required Random random,
    int count = 4,
  }) {
    final opts = <String>{correct};
    for (final c in candidates) {
      final t = c.trim();
      if (t.isEmpty || t == correct) continue;
      opts.add(t);
      if (opts.length >= count) break;
    }
    // 부족하면 서로 다른 더미로 채우기 (이론상 거의 없음)
    var k = 1;
    while (opts.length < count && k < 50) {
      final filler = '—$k';
      if (!opts.contains(filler) && filler != correct) opts.add(filler);
      k++;
    }
    final list = opts.take(count).toList()..shuffle(random);
    if (!list.contains(correct)) {
      list[0] = correct;
      list.shuffle(random);
    }
    return list;
  }

  MathProblem _divisorMultipleApplication(Random r) => switch (r.nextInt(5)) {
        0 => _appEqualGroups(r),
        1 => _appTileRows(r),
        2 => _appLightsBlink(r),
        3 => _appBookshelves(r),
        _ => _appStampSheet(r),
      };

  /// 약수·배수 응용: **정답·인자 선결정 → 총량 역산** (나머지·버림 금지)
  MathProblem _appEqualGroups(Random r) {
    final groups = 3 + r.nextInt(12); // 3~14 (정답)
    final groupSize = 2 + r.nextInt(9); // 2~10
    final total = groups * groupSize;
    return MathProblem(
      question: '사과 $total개를 각 그룹에 $groupSize개씩 담으면 그룹은 몇 개?',
      answer: '$groups',
      explanation:
          '$total ÷ $groupSize = $groups (나머지 0)\n'
          '→ $groupSize는 $total의 약수, 그룹 수 = $groups',
      horizontalLayout: true,
    );
  }

  MathProblem _appTileRows(Random r) {
    final count = 3 + r.nextInt(10); // 3~12장 (정답)
    final tile = 2 + r.nextInt(8); // 2~9 cm
    final width = count * tile;
    return MathProblem(
      question: '가로 $width cm 벽에 $tile cm 타일을 빈틈없이 붙이면 몇 장?',
      answer: '$count',
      explanation:
          '$width ÷ $tile = $count (나머지 0)\n'
          '→ $tile는 $width의 약수, 장 수 = $count',
      horizontalLayout: true,
    );
  }

  MathProblem _appLightsBlink(Random r) {
    // 주기 a,b 선결정 → 동시 시각 = 최소공배수 (이미 정수)
    final a = 4 + r.nextInt(4);
    final b = 6 + r.nextInt(4);
    final sync = _lcm(a, b);
    return MathProblem(
      question:
          'A전구는 ${a}초, B전구는 ${b}초마다 깜빡입니다. '
          '동시에 깜빡인 뒤 다시 동시에 깜빡이는 시각은 몇 초 뒤인가요?',
      answer: '$sync',
      explanation: '동시 주기 = $a와 $b의 최소공배수 = $sync초',
      horizontalLayout: true,
    );
  }

  MathProblem _appBookshelves(Random r) {
    // 정답(칸 수)·칸당 권수 선결정 → 총 권수 역산 (나누어떨어짐 보장)
    final shelves = 3 + r.nextInt(12); // 3~14 (정답)
    final perShelf = 2 + r.nextInt(8); // 2~9
    final books = shelves * perShelf;
    return MathProblem(
      question: '책 $books권을 한 칸에 $perShelf권씩 꽂으면 칸은 몇 개 필요한가요?',
      answer: '$shelves',
      explanation:
          '$books ÷ $perShelf = $shelves (나머지 0)\n'
          '→ $perShelf는 $books의 약수이므로 남는 책 없이 $shelves칸',
      horizontalLayout: true,
    );
  }

  MathProblem _appStampSheet(Random r) {
    // 배수 응용: 한 장 칸수·장수 선결정 → 총합
    final base = 4 + r.nextInt(5);
    final sheets = 3 + r.nextInt(5);
    final total = base * sheets;
    return MathProblem(
      question: '우표 한 장에 $base칸이 있고 $sheets장을 이어 붙였습니다. 총 칸 수는?',
      answer: '$total',
      explanation: '$total = $base × $sheets → $base의 배수입니다.',
      horizontalLayout: true,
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

    for (final candidate in smallerNonDivisors) {
      if (options.length >= 4) break;
      options.add(candidate);
    }

    var multiplier = 2;
    while (options.length < 4 && divisor * multiplier <= 100) {
      final candidate = divisor * multiplier;
      if (candidate != n && n % candidate != 0) {
        options.add(candidate);
      }
      multiplier++;
    }

    var fallback = 2;
    while (options.length < 4 && fallback <= 100) {
      if (fallback != divisor && n % fallback != 0) {
        options.add(fallback);
      }
      fallback++;
    }

    final shuffled = options.toList()..shuffle(random);
    final result = shuffled.take(4).toList();
    if (!result.contains(divisor)) {
      result[random.nextInt(4)] = divisor;
    }
    result.shuffle(random);
    return result;
  }

  List<int> _multipleOptions({
    required int base,
    required int multiple,
    required Random random,
  }) {
    final options = <int>{multiple};
    final smallerDistractors = [
      for (var candidate = 2; candidate < multiple && candidate <= 120; candidate++)
        if (candidate % base != 0) candidate,
    ]..shuffle(random);

    for (final candidate in smallerDistractors) {
      if (options.length >= 4) break;
      options.add(candidate);
    }
    var fallback = multiple + 1;
    while (options.length < 4 && fallback <= 120) {
      if (fallback % base != 0) options.add(fallback);
      fallback++;
    }
    final shuffled = options.toList()..shuffle(random);
    final result = shuffled.take(4).toList();
    if (!result.contains(multiple)) {
      result[random.nextInt(4)] = multiple;
    }
    result.shuffle(random);
    return result;
  }

  // ── 최대공약수 ──────────────────────────────────────────────

  MathProblem _gcdConceptVariants(Random r) => switch (r.nextInt(4)) {
        0 => _commonDivisorPick(r),
        1 => _commonDivisorNot(r),
        2 => _commonDivisorCount(r),
        _ => _commonDivisorListMc(r),
      };

  /// 뜻: 정의 MC + 값 주관식 (개념정리 정합)
  MathProblem _gcdMeaningVariants(Random r) => switch (r.nextInt(5)) {
        0 => _gcdMeaningDefinition(r), // MC 정의
        1 => _gcdMeaningVsLcmDefinition(r), // MC 구분
        2 => _gcdMeaningValue(r), // 주관식 값
        3 => _gcdMeaningLargestCommon(r), // 주관식 "중 가장 큰"
        _ => _gcdMeaningCoprime(r), // 주관식 서로소
      };

  /// 두 수 최대공약수 — 주관식 (나열·직구·서로소). 소인수식은 15.
  MathProblem _gcdTwoVariants(Random r) => switch (r.nextInt(4)) {
        0 => _gcdTwoDirect(r),
        1 => _gcdTwoCoprime(r),
        2 => _gcdListCommonDivisorsLargest(r),
        _ => _gcdTwoByListingHint(r),
      };

  /// 세 수 — 주관식 위주
  MathProblem _gcdThreeVariants(Random r) => switch (r.nextInt(4)) {
        0 => _gcdThreeDirect(r),
        1 => _gcdThreePairwise(r),
        2 => _gcdFourNumbers(r),
        _ => _gcdThreeDirect(r),
      };

  /// 소인수분해로 최대공약수 — 주관식 숫자
  MathProblem _gcdPrimeFactorVariants(Random r) => switch (r.nextInt(5)) {
        0 => _gcdPrimeFactorDirect(r),
        1 => _gcdPrimeFactorVenn(r),
        2 => _gcdPrimeFactorMissing(r),
        3 => _gcdTwoFromFactors(r),
        _ => _gcdPrimeFactorTheoryExample(r),
      };

  MathProblem _gcdApplicationVariants(Random r) => switch (r.nextInt(6)) {
        5 => _reviewedDivisorBridge(18, r),
        0 => _gcdAppCandy(r),
        1 => _gcdAppRopeCut(r),
        2 => _gcdAppSquareTile(r),
        3 => _gcdAppTeams(r),
        _ => _gcdAppPencils(r),
      };

  /// 공약수 나열·개수 — 주관식 (나열·개수·최댓값)
  MathProblem _gcdListCommonDivisors(Random r) => switch (r.nextInt(6)) {
        5 => _reviewedDivisorBridge(13, r),
        0 => _gcdListCommonDivisorsDirect(r),
        1 => _gcdListCommonDivisorsCount(r),
        2 => _gcdCommonDivisorsCountFromGcd(r),
        3 => _gcdListCommonDivisorsLargest(r),
        _ => _gcdListCommonDivisorsTheoryPair(r),
      };

  /// 종합 — 주관식 혼합 (관계식은 26 비중 낮춤)
  MathProblem _gcdComputeVariants(Random r) => switch (r.nextInt(5)) {
        0 => _gcdComputeDirect(r),
        1 => _gcdComputeMixed(r),
        2 => _gcdComputeChain(r),
        3 => _gcdTwoCoprime(r),
        _ => _gcdPrimeFactorDirect(r),
      };

  MathProblem _commonDivisorPick(Random r) {
    final g = 2 + r.nextInt(6);
    final m1 = 3 + r.nextInt(5);
    var m2 = 4 + r.nextInt(5);
    while (m1 == m2) {
      m2 = 4 + r.nextInt(5);
    }
    final a = g * m1;
    final b = g * m2;
    final commons = _commonDivisors(a, b);
    final candidates = commons.where((d) => d > 1).toList();
    final correct = candidates[r.nextInt(candidates.length)];
    final wrongs = [
      for (var n = 2; n <= max(a, b) + 6; n++)
        if (!commons.contains(n)) n,
    ]..shuffle(r);
    final options = [correct, ...wrongs.take(3)]..shuffle(r);
    return _choice(
      question: '$a와 $b의 공통 약수는 어느 것인가요?',
      answerIndex: options.indexOf(correct) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$a와 $b의 공약수는 ${commons.join(', ')}입니다.',
    );
  }

  MathProblem _commonDivisorNot(Random r) {
    final richGcds = [6, 8, 10, 12];
    final g = richGcds[r.nextInt(richGcds.length)];
    final a = g * (4 + r.nextInt(4));
    final b = g * (8 + r.nextInt(4));
    final commons = _commonDivisors(a, b);
    var wrong = g + 1;
    while (commons.contains(wrong)) {
      wrong++;
    }
    final options = [wrong, ...commons.reversed.take(3)];
    options.shuffle(r);
    return _choice(
      question: '$a와 $b의 공약수가 아닌 것은?',
      answerIndex: options.indexOf(wrong) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$a와 $b의 공약수는 ${commons.join(', ')}입니다. $wrong는 공약수가 아닙니다.',
    );
  }

  MathProblem _commonDivisorCount(Random r) {
    final g = 2 + r.nextInt(4);
    final a = g * 6;
    final b = g * 10;
    final commons = _commonDivisors(a, b);
    return MathProblem(
      question: '$a와 $b의 공약수는 모두 몇 개인가요?',
      answer: '${commons.length}',
      explanation: '공약수: ${commons.join(', ')} → ${commons.length}개',
      horizontalLayout: true,
    );
  }

  MathProblem _commonDivisorListMc(Random r) {
    final g = 2 + r.nextInt(4);
    final a = g * 4;
    final b = g * 6;
    final correct = _commonDivisors(a, b).join(', ');
    final wrong1 = _divisors(g).join(', ');
    final wrong2 = '${_commonDivisors(a, b).where((d) => d < g).join(', ')}';
    final options = [correct, wrong1, wrong2, '$g, ${g * 2}']..shuffle(r);
    return _choice(
      question: '$a와 $b의 공약수를 모두 고른 것은?',
      answerIndex: options.indexOf(correct) + 1,
      options: options,
      explanation: '공약수: $correct',
    );
  }

  MathProblem _gcdMeaningDefinition(Random r) {
    return _choice(
      question: '최대공약수에 대한 설명으로 옳은 것은?',
      answerIndex: 3,
      options: const [
        '두 수의 공통 배수 중 가장 작은 수',
        '한 수의 약수 중 가장 큰 수',
        '두 수를 곱한 값',
        '두 수의 공통 약수 중 가장 큰 수',
      ],
      explanation: '최대공약수는 공통 약수 중 가장 큰 수입니다.',
    );
  }

  /// 개념 구분 MC (최대공약수 vs 최소공배수 정의)
  MathProblem _gcdMeaningVsLcmDefinition(Random r) {
    return _choice(
      question: '최대공약수와 최소공배수를 바르게 짝지은 것은?',
      answerIndex: 1,
      options: const [
        '최대공약수: 공통 약수 중 최대 / 최소공배수: 공통 배수 중 최소',
        '최대공약수: 공통 배수 중 최소 / 최소공배수: 공통 약수 중 최대',
        '둘 다 공통 약수 중 가장 큰 수',
        '둘 다 두 수를 곱한 값',
      ],
      explanation: '최대공약수와 최소공배수는 약수·배수 쪽에서 각각 최대·최소를 고릅니다.',
    );
  }

  MathProblem _gcdMeaningValue(Random r) {
    // 이론 예(12,18) 비중 + 일반 쌍
    final pairs = <(int, int)>[
      (12, 18),
      (24, 36),
      (8, 12),
      (15, 25),
      _randomGcdPair(r),
    ];
    final pair = pairs[r.nextInt(pairs.length)];
    final g = _gcd(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최대공약수는?',
      answer: '$g',
      explanation:
          '공약수 중 가장 큰 수 = 최대공약수.\n'
          '${pair.$1}과 ${pair.$2}의 최대공약수는 $g입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdMeaningLargestCommon(Random r) {
    final pair = r.nextBool() ? (12, 18) : _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 공약수 중 가장 큰 수는?',
      answer: '$g',
      explanation: '공약수 중 가장 큰 수 = 최대공약수 = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdMeaningCoprime(Random r) {
    final pairs = [(8, 15), (7, 11), (9, 10), (5, 14)];
    final pair = pairs[r.nextInt(pairs.length)];
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최대공약수는? (서로소이면 1)',
      answer: '1',
      explanation:
          '${pair.$1}과 ${pair.$2}의 공약수는 1뿐입니다.\n'
          '최대공약수가 1이면 서로소입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdSimplifyFractionVariants(Random r) => switch (r.nextInt(3)) {
        0 => _gcdSimplifyFractionDirect(r),
        1 => _gcdSimplifyFractionFindGcd(r),
        _ => _gcdSimplifyFractionReduced(r),
      };

  /// 분자·분모가 g의 배수인 약분 문제용 (분자, 분모, 최대공약수, 기약 분자, 기약 분모).
  (int, int, int, int, int) _gcdFractionPair(Random r) {
    while (true) {
      final g = 2 + r.nextInt(8); // 2~9
      final p = 1 + r.nextInt(9); // 1~9
      final q = p + 1 + r.nextInt(9); // p < q <= 18
      if (q > 12 || _gcd(p, q) != 1) continue;
      return (g * p, g * q, g, p, q);
    }
  }

  MathProblem _gcdSimplifyFractionDirect(Random r) {
    final (num, den, g, p, q) = _gcdFractionPair(r);
    return MathProblem(
      question: '$num/$den을 최대공약수로 약분하면? (기약분수, a/b 형식)',
      answer: '$p/$q',
      explanation: '$num과 $den의 최대공약수는 $g → $p/$q',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdSimplifyFractionFindGcd(Random r) {
    final (num, den, g, p, q) = _gcdFractionPair(r);
    return MathProblem(
      question: '$num/$den을 기약분수로 만들 때 사용하는 최대공약수는?',
      answer: '$g',
      explanation: '$num과 $den의 최대공약수는 $g → $p/$q',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdSimplifyFractionReduced(Random r) {
    final (num, den, g, p, q) = _gcdFractionPair(r);
    return MathProblem(
      question: '$num/$den에서 분자·분모의 최대공약수는?',
      answer: '$g',
      explanation: '$num과 $den의 최대공약수는 $g, 약분하면 $p/$q',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmCommonDenominatorVariants(Random r) => switch (r.nextInt(2)) {
        0 => _lcmCommonDenominator(r),
        _ => _lcmCommonDenominatorTwoFractions(r),
      };

  MathProblem _lcmCommonDenominatorTwoFractions(Random r) {
    final d1 = 6;
    final d2 = 8;
    final l = _lcm(d1, d2);
    return MathProblem(
      question: '1/$d1 + 1/$d2를 통분할 때 공통 분모는?',
      answer: '$l',
      explanation: '$d1과 $d2의 최소공배수는 $l입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmCommonMultiplesVariants(Random r) => switch (r.nextInt(4)) {
        0 => _lcmListCommonMultiples(r),
        1 => _commonMultipleCount(r),
        2 => _lcmCommonMultiplesCountFromLcm(r),
        _ => _lcmFirstCommonMultiple(r),
      };

  MathProblem _lcmListCommonMultiples(Random r) {
    final pairs = [(4, 6), (6, 8), (3, 5)];
    final pair = pairs[r.nextInt(pairs.length)];
    final a = pair.$1;
    final b = pair.$2;
    final l = _lcm(a, b);
    final list = [l, l * 2, l * 3].join(', ');
    return MathProblem(
      question: '$a와 $b의 공배수 중 작은 것부터 3개를 나열하세요. (쉼표로 구분)',
      answer: list,
      explanation: '최소공배수 $l의 배수: $list',
      horizontalLayout: true,
      hint: '예: 12, 24, 36',
    );
  }

  MathProblem _lcmFirstCommonMultiple(Random r) {
    final pairs = [(4, 6), (6, 8), (8, 12), (5, 7)];
    final pair = pairs[r.nextInt(pairs.length)];
    final a = pair.$1;
    final b = pair.$2;
    final l = _lcm(a, b);
    return MathProblem(
      question: '$a의 배수와 $b의 배수 중 처음으로 같은 수는?',
      answer: '$l',
      explanation: '처음으로 겹치는 배수 = 최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  (int, int) _randomGcdPair(Random r) {
    final g = 2 + r.nextInt(8);
    return (g * (2 + r.nextInt(6)), g * (3 + r.nextInt(6)));
  }

  MathProblem _gcdTwoDirect(Random r) {
    final pair = r.nextBool() ? (24, 36) : _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최대공약수를 구하세요.',
      answer: '$g',
      explanation:
          '공약수를 구한 뒤 가장 큰 수를 고릅니다.\n'
          '${pair.$1}과 ${pair.$2}의 최대공약수는 $g입니다.',
      horizontalLayout: true,
    );
  }

  /// 나열 힌트가 있는 주관식 (이론: 약수 나열 → 최댓값)
  MathProblem _gcdTwoByListingHint(Random r) {
    final pair = r.nextBool() ? (12, 18) : (24, 36);
    final g = _gcd(pair.$1, pair.$2);
    final commons = _commonDivisors(pair.$1, pair.$2);
    return MathProblem(
      question:
          '${pair.$1}과 ${pair.$2}의 약수를 나열해 공약수를 구한 뒤,\n'
          '최대공약수를 구하세요.',
      answer: '$g',
      explanation:
          '공약수: ${commons.join(', ')}\n'
          '그중 가장 큰 수 = $g',
      horizontalLayout: true,
      hint: '각 약수를 작은 수부터 쓰고 겹치는 수를 찾으세요.',
    );
  }

  MathProblem _gcdTwoCoprime(Random r) {
    final primes = [5, 7, 11, 13, 17, 19];
    final a = primes[r.nextInt(primes.length)];
    var b = primes[(r.nextInt(primes.length - 1) + 1) % primes.length];
    if (a == b) b = primes[(primes.indexOf(a) + 1) % primes.length];
    return MathProblem(
      question: '서로소인 $a와 $b의 최대공약수는?',
      answer: '1',
      explanation: '공통 약수가 1뿐이면 최대공약수는 1입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdTwoFromFactors(Random r) {
    final primes = [2, 3, 5];
    final p = primes[r.nextInt(3)];
    var q = primes[r.nextInt(3)];
    while (q == p) {
      q = primes[r.nextInt(3)];
    }
    final a = p * p * q;
    final b = p * q * q;
    final g = _gcd(a, b);
    return MathProblem(
      question: '$a = $p²×$q, $b = $p×$q² 일 때 최대공약수는?',
      answer: '$g',
      explanation: '공통 소인수 $p, $q (각 지수는 더 작은 쪽) → $p×$q = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdThreeDirect(Random r) {
    final triple = r.nextBool()
        ? (12, 18, 30)
        : _randomGcdTriple(r);
    final g = _gcd3(triple.$1, triple.$2, triple.$3);
    return MathProblem(
      question: '${triple.$1}, ${triple.$2}, ${triple.$3}의 최대공약수를 구하세요.',
      answer: '$g',
      explanation:
          '쌍별로 구하거나 공통 약수 중 최댓값을 찾습니다.\n'
          '세 수의 최대공약수 = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdThreePairwise(Random r) {
    final g = 2 + r.nextInt(4);
    final a = g * 4;
    final b = g * 6;
    final c = g * 9;
    final g12 = _gcd(a, b);
    final answer = _gcd(g12, c);
    return MathProblem(
      question: '$a와 $b의 최대공약수는 $g12, $g12와 $c의 최대공약수는 $answer입니다. '
          '$a, $b, $c의 최대공약수는?',
      answer: '$answer',
      explanation: '세 수의 최대공약수 = ($a와 $b의 최대공약수)와 $c의 최대공약수 = $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdFourNumbers(Random r) {
    final g = 2 + r.nextInt(3);
    final nums = [g * 2, g * 3, g * 4, g * 5];
    final answer = g;
    return MathProblem(
      question: '${nums.join(', ')}의 최대공약수는?',
      answer: '$answer',
      explanation: '네 수의 공통 약수 중 최대 = $answer',
      horizontalLayout: true,
    );
  }

  (int, int, int) _randomGcdTriple(Random r) {
    final g = 2 + r.nextInt(5);
    return (g * (2 + r.nextInt(3)), g * (3 + r.nextInt(3)), g * (4 + r.nextInt(3)));
  }

  MathProblem _gcdPrimeFactorDirect(Random r) {
    final cases = <(String, String, int)>[
      ('72 = 2³×3²', '120 = 2³×3×5', 24),
      ('36 = 2²×3²', '24 = 2³×3', 12),
      ('60 = 2²×3×5', '84 = 2²×3×7', 12),
    ];
    final c = cases[r.nextInt(cases.length)];
    return MathProblem(
      question: '${c.$1}, ${c.$2} 일 때 최대공약수는?',
      answer: '${c.$3}',
      explanation:
          '공통 소인수만 고르고, 지수는 둘 중 작은 값을 씁니다.\n'
          '최대공약수 = ${c.$3}',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdPrimeFactorVenn(Random r) {
    final a = 60;
    final b = 84;
    final g = _gcd(a, b);
    return MathProblem(
      question: '$a와 $b의 소인수 중 공통 부분만 곱하면? (최대공약수)',
      answer: '$g',
      explanation: '공통 소인수만 · 작은 지수 → 최대공약수 = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdPrimeFactorMissing(Random r) {
    // 이론 예: 2²×3 과 2×3² → 6
    const g = 6;
    return MathProblem(
      question: '2²×3과 2×3²의 최대공약수는?',
      answer: '$g',
      explanation:
          '공통 소인수 2, 3\n'
          '지수: 2는 2와 1 중 작은 값 1, 3은 1과 2 중 작은 값 1\n'
          '→ 2×3 = $g (12이나 18이 아님)',
      horizontalLayout: true,
    );
  }

  /// 이론 예제 고정 변형 (12=2²×3, 18=2×3² 등)
  MathProblem _gcdPrimeFactorTheoryExample(Random r) {
    final cases = <(String, int)>[
      ('12 = 2²×3, 18 = 2×3² 일 때 최대공약수는?', 6),
      ('20 = 2²×5, 12 = 2²×3 일 때 최대공약수는?', 4),
      ('8 = 2³, 15 = 3×5 일 때 최대공약수는?', 1),
    ];
    final c = cases[r.nextInt(cases.length)];
    return MathProblem(
      question: c.$1,
      answer: '${c.$2}',
      explanation:
          '공통 소인수 + 더 작은 지수. 공통이 없으면 1(서로소).\n'
          '정답: ${c.$2}',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdAppCandy(Random r) {
    final g = 3 + r.nextInt(5);
    final a = g * (4 + r.nextInt(4));
    final b = g * (5 + r.nextInt(4));
    return MathProblem(
      question: '사탕 ${a}개와 ${b}개를 남김없이 같은 수로 묶을 때, '
          '한 봉지 사탕 수의 최댓값은?',
      answer: '$g',
      explanation: '$a와 $b의 최대공약수는 $g입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdAppRopeCut(Random r) {
    final g = 4 + r.nextInt(4);
    final a = g * 7;
    final b = g * 11;
    return MathProblem(
      question: '길이 ${a}cm와 ${b}cm인 두 로프를 남김없이 같은 길이로 자를 때, '
          '한 조각의 최대 길이(cm)는?',
      answer: '$g',
      explanation: '최대 조각 길이 = $a와 $b의 최대공약수 = $g cm',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdAppSquareTile(Random r) {
    final g = 6 + r.nextInt(4);
    final w = g * 5;
    final h = g * 7;
    return MathProblem(
      question: '가로 ${w}cm, 세로 ${h}cm 직사각형 바닥에 정사각형 타일을 '
          '빈틈없이 붙일 때, 타일 한 변의 최대 길이(cm)는?',
      answer: '$g',
      explanation: '정사각형 한 변 = $w와 $h의 최대공약수 = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdAppTeams(Random r) {
    final g = 2 + r.nextInt(4);
    final boys = g * 8;
    final girls = g * 6;
    return MathProblem(
      question: '남학생 $boys명, 여학생 $girls명을 같은 수의 조로 나눌 때, '
          '한 조의 최대 인원은?',
      answer: '$g',
      explanation: '$boys와 $girls의 최대공약수는 $g입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdAppPencils(Random r) {
    final g = 4 + r.nextInt(3);
    final red = g * 9;
    final blue = g * 6;
    return MathProblem(
      question: '빨간 연필 $red자루, 파란 연필 $blue자루를 같은 수로 묶을 때, '
          '한 묶음의 최대 자루 수는?',
      answer: '$g',
      explanation: '$red와 $blue의 최대공약수는 $g입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdListCommonDivisorsDirect(Random r) {
    final g = 3 + r.nextInt(4);
    final a = g * 8;
    final b = g * 10;
    final list = _commonDivisors(a, b).join(', ');
    return MathProblem(
      question: '$a와 $b의 공약수를 모두 나열하세요. (작은 수부터, 쉼표로 구분)',
      answer: list,
      explanation: '각 약수를 구한 뒤 겹치는 수: $list',
      horizontalLayout: true,
      hint: '예: 1, 2, 3, 6',
    );
  }

  /// 이론 예 (12, 18) 고정 비중
  MathProblem _gcdListCommonDivisorsTheoryPair(Random r) {
    final pairs = [(12, 18), (24, 36), (8, 12)];
    final pair = pairs[r.nextInt(pairs.length)];
    final commons = _commonDivisors(pair.$1, pair.$2);
    final mode = r.nextInt(3);
    if (mode == 0) {
      return MathProblem(
        question:
            '${pair.$1}과 ${pair.$2}의 공약수를 모두 나열하세요. (작은 수부터, 쉼표로 구분)',
        answer: commons.join(', '),
        explanation: '공약수: ${commons.join(', ')}',
        horizontalLayout: true,
      );
    }
    if (mode == 1) {
      return MathProblem(
        question: '${pair.$1}과 ${pair.$2}의 공약수는 모두 몇 개인가요?',
        answer: '${commons.length}',
        explanation: '공약수 ${commons.join(', ')} → ${commons.length}개',
        horizontalLayout: true,
      );
    }
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 공약수 중 가장 큰 수는?',
      answer: '${commons.last}',
      explanation: '그중 최댓값 = 최대공약수 = ${commons.last}',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdListCommonDivisorsCount(Random r) {
    final g = 2 + r.nextInt(5);
    final a = g * 12;
    final b = g * 18;
    final count = _commonDivisors(a, b).length;
    return MathProblem(
      question: '$a와 $b의 공약수는 몇 개인가요?',
      answer: '$count',
      explanation: '공약수: ${_commonDivisors(a, b).join(', ')}',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdCommonDivisorsCountFromGcd(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    final count = _divisors(g).length;
    return MathProblem(
      question: '${pair.$1}와 ${pair.$2}의 최대공약수가 $g입니다. 두 수의 공약수는 몇 개인가요?',
      answer: '$count',
      explanation: '두 수의 공약수는 최대공약수 $g의 약수와 같습니다. $g의 약수: ${_divisors(g).join(', ')} → $count개',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdListCommonDivisorsLargest(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 공약수 중 가장 큰 수는?',
      answer: '$g',
      explanation: '공약수 중 최대 = 최대공약수 = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdComputeDirect(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최대공약수는?',
      answer: '$g',
      explanation: '최대공약수 = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdComputeMixed(Random r) {
    final nums = [36, 48, 60, 72];
    final a = nums[r.nextInt(nums.length)];
    final b = nums[r.nextInt(nums.length)];
    final g = _gcd(a, b);
    return MathProblem(
      question: '$a와 $b의 최대공약수를 구하세요.',
      answer: '$g',
      explanation: '$a와 $b의 최대공약수는 $g입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdComputeChain(Random r) {
    final g = 2 + r.nextInt(4);
    final a = g * 15;
    final b = g * 25;
    final c = g * 35;
    final answer = g;
    return MathProblem(
      question: '$a와 $b의 최대공약수를 구한 뒤, 그 값과 $c의 최대공약수는?',
      answer: '$answer',
      explanation: '$a, $b, $c의 최대공약수는 $answer입니다.',
      horizontalLayout: true,
    );
  }

  // ── 최소공배수 ──────────────────────────────────────────────

  /// 공배수 뜻: 정의·아닌 것 MC + 첫 공통·개수 주관식
  MathProblem _lcmConceptVariants(Random r) => switch (r.nextInt(4)) {
        0 => _commonMultipleNot(r), // MC 아닌 것
        1 => _commonMultipleCount(r), // 주관식 개수
        2 => _lcmFirstCommonMultiple(r), // 주관식 첫 공통
        _ => _lcmListCommonMultiples(r), // 주관식 나열
      };

  /// 최소공배수 뜻: 정의 MC + 값 주관식
  MathProblem _lcmMeaningVariants(Random r) => switch (r.nextInt(4)) {
        0 => _lcmMeaningDefinition(r),
        1 => _lcmMeaningValue(r),
        2 => _lcmNotation(r),
        _ => _lcmMeaningCoprime(r),
      };

  /// 두 수 최소공배수 — 주관식
  MathProblem _lcmTwoVariants(Random r) => switch (r.nextInt(4)) {
        0 => _lcmTwoDirect(r),
        1 => _lcmTwoCoprime(r),
        2 => _lcmTwoListing(r),
        _ => _lcmTwoDirect(r),
      };

  /// 세 수 — 주관식
  MathProblem _lcmThreeVariants(Random r) => switch (r.nextInt(3)) {
        0 => _lcmThreeDirect(r),
        1 => _lcmThreePairwise(r),
        _ => _lcmFourNumbers(r),
      };

  /// a×b = 최대공약수×최소공배수 (관계). fromGcd 문항 포함.
  MathProblem _gcdLcmRelationVariants(Random r) => switch (r.nextInt(5)) {
        0 => _gcdLcmFindLcm(r),
        1 => _gcdLcmFindGcd(r),
        2 => _gcdLcmFindProduct(r),
        3 => _gcdLcmVerify(r),
        _ => _lcmTwoFromGcd(r),
      };

  MathProblem _lcmApplicationVariants(Random r) => switch (r.nextInt(6)) {
        5 => _reviewedDivisorBridge(28, r),
        0 => _lcmAppBus(r),
        1 => _lcmAppBell(r),
        2 => _lcmAppTrack(r),
        3 => _lcmAppGear(r),
        _ => _lcmAppFloorTile(r),
      };

  /// 소인수분해로 최소공배수 — 주관식 (최대 지수)
  MathProblem _lcmPrimeFactorVariants(Random r) => switch (r.nextInt(4)) {
        0 => _lcmPrimeFactorDirect(r),
        1 => _lcmPrimeFactorVenn(r),
        2 => _lcmPrimeFactorTheoryExample(r),
        _ => _lcmPrimeFactorDirect(r),
      };

  /// 종합 — 주관식
  MathProblem _lcmComputeVariants(Random r) => switch (r.nextInt(4)) {
        0 => _lcmComputeDirect(r),
        1 => _lcmComputeMixed(r),
        2 => _lcmComputeChain(r),
        _ => _lcmTwoCoprime(r),
      };

  MathProblem _commonMultipleNot(Random r) {
    final a = 6;
    final b = 8;
    final l = _lcm(a, b);
    var wrong = l + 2;
    while (wrong % a == 0 && wrong % b == 0) wrong += 2;
    final options = _numericOptions(
      correct: wrong,
      random: r,
      distractors: [l, l * 2, 24],
    );
    return _choice(
      question: '$a와 $b의 공통 배수가 아닌 것은?',
      answerIndex: options.indexOf(wrong) + 1,
      options: [for (final o in options) '$o'],
      explanation: '$wrong는 $a, $b 모두의 배수가 아닙니다.',
    );
  }

  MathProblem _commonMultipleCount(Random r) {
    final a = 4;
    final b = 6;
    final l = _lcm(a, b);
    final limit = 60;
    final count = limit ~/ l;
    return MathProblem(
      question: '$limit 이하의 $a와 $b의 공통 배수는 몇 개인가요?',
      answer: '$count',
      explanation: '공통 배수 = ${l}의 배수 → $limit 이하 ${l}, ${l * 2}, ... → $count개',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmCommonMultiplesCountFromLcm(Random r) {
    final pair = _randomGcdPair(r);
    final l = _lcm(pair.$1, pair.$2);
    final multiplier = 3 + r.nextInt(6);
    final limit = l * multiplier + r.nextInt(l);
    final count = limit ~/ l;
    return MathProblem(
      question: '${pair.$1}와 ${pair.$2}의 최소공배수가 $l입니다. $limit 이하의 공배수는 몇 개인가요?',
      answer: '$count',
      explanation: '두 수의 공배수는 최소공배수 $l의 배수입니다. $limit ÷ $l의 몫이 $count이므로 $count개입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmMeaningDefinition(Random r) {
    return _choice(
      question: '최소공배수에 대한 설명으로 옳은 것은?',
      answerIndex: 2,
      options: const [
        '두 수의 공통 약수 중 가장 큰 수',
        '두 수 중 더 큰 수',
        '두 수의 공통 배수 중 가장 작은 수',
        '두 수를 곱한 값',
      ],
      explanation: '최소공배수는 공통 배수 중 가장 작은 양의 정수입니다.',
    );
  }

  MathProblem _lcmMeaningValue(Random r) {
    final pairs = [(4, 6), (12, 18), (8, 12), _randomGcdPair(r)];
    final pair = pairs[r.nextInt(pairs.length)];
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최소공배수는?',
      answer: '$l',
      explanation:
          '공배수 중 가장 작은 양수 = 최소공배수.\n'
          '${pair.$1}과 ${pair.$2}의 최소공배수는 $l입니다. (최대공약수와 구분)',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmMeaningCoprime(Random r) {
    final pairs = [(7, 11), (5, 9), (8, 15)];
    final pair = pairs[r.nextInt(pairs.length)];
    final l = pair.$1 * pair.$2;
    return MathProblem(
      question: '서로소인 ${pair.$1}과 ${pair.$2}의 최소공배수는?',
      answer: '$l',
      explanation: '서로소이면 최소공배수 = 두 수의 곱 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmNotation(Random r) {
    final pair = r.nextBool() ? (4, 6) : _randomGcdPair(r);
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최소공배수는?',
      answer: '$l',
      explanation: '${pair.$1}과 ${pair.$2}의 최소공배수는 $l입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmTwoDirect(Random r) {
    final pair = r.nextBool() ? (8, 12) : _randomGcdPair(r);
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최소공배수를 구하세요.',
      answer: '$l',
      explanation: '배수를 나열하거나 소인수분해로 구합니다. 최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmTwoCoprime(Random r) {
    final a = 7;
    final b = 11;
    return MathProblem(
      question: '서로소인 $a와 $b의 최소공배수는?',
      answer: '${a * b}',
      explanation: '서로소이면 최소공배수 = $a × $b = ${a * b}',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmTwoFromGcd(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최대공약수가 $g일 때 최소공배수는?',
      answer: '$l',
      explanation: '최소공배수 = ${pair.$1}×${pair.$2}÷$g = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmTwoListing(Random r) {
    final a = 4;
    final b = 6;
    final l = _lcm(a, b);
    return MathProblem(
      question: '$a의 배수와 $b의 배수 중 처음으로 같은 수는?',
      answer: '$l',
      explanation: '처음으로 겹치는 배수 = 최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmThreeDirect(Random r) {
    final triple = r.nextBool() ? (4, 6, 10) : _randomLcmTriple(r);
    final l = _lcm3(triple.$1, triple.$2, triple.$3);
    return MathProblem(
      question: '${triple.$1}, ${triple.$2}, ${triple.$3}의 최소공배수를 구하세요.',
      answer: '$l',
      explanation: '쌍별로 구하거나 소인수 최대 지수를 씁니다. 최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmThreePairwise(Random r) {
    final a = 4;
    final b = 6;
    final c = 10;
    final l12 = _lcm(a, b);
    final answer = _lcm(l12, c);
    return MathProblem(
      question: '$a와 $b의 최소공배수는 $l12, $l12와 $c의 최소공배수는 $answer입니다. '
          '$a, $b, $c의 최소공배수는?',
      answer: '$answer',
      explanation: '세 수의 최소공배수 = ($a와 $b의 최소공배수)와 $c의 최소공배수 = $answer',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmFourNumbers(Random r) {
    final nums = [2, 3, 4, 5];
    final answer = _lcm4(nums);
    return MathProblem(
      question: '${nums.join(', ')}의 최소공배수는?',
      answer: '$answer',
      explanation: '2, 3, 4, 5의 최소공배수는 $answer입니다.',
      horizontalLayout: true,
    );
  }

  (int, int, int) _randomLcmTriple(Random r) {
    return (2 + r.nextInt(4) * 2, 3 + r.nextInt(4) * 2, 4 + r.nextInt(5) * 2);
  }

  MathProblem _gcdLcmFindLcm(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    final l = _lcm(pair.$1, pair.$2);
    final product = pair.$1 * pair.$2;
    return MathProblem(
      question: '${pair.$1}×${pair.$2}=$product, ${pair.$1}과 ${pair.$2}의 최대공약수가 $g일 때 최소공배수는?',
      answer: '$l',
      explanation: '최소공배수 = $product ÷ $g = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdLcmFindGcd(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}×${pair.$2}=${pair.$1 * pair.$2}, 최소공배수가 $l일 때 최대공약수는?',
      answer: '$g',
      explanation: '최대공약수 = ${pair.$1 * pair.$2} ÷ $l = $g',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdLcmFindProduct(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최대공약수가 $g, 최소공배수가 $l일 때 ${pair.$1}×${pair.$2}는?',
      answer: '${pair.$1 * pair.$2}',
      explanation: 'a×b = 최대공약수×최소공배수 = $g×$l = ${pair.$1 * pair.$2}',
      horizontalLayout: true,
    );
  }

  MathProblem _gcdLcmVerify(Random r) {
    final pair = _randomGcdPair(r);
    final g = _gcd(pair.$1, pair.$2);
    final l = _lcm(pair.$1, pair.$2);
    final product = g * l;
    final actual = pair.$1 * pair.$2;
    return _choice(
      question: '최대공약수가 $g, 최소공배수가 $l일 때, 최대공약수×최소공배수가 ${pair.$1}×${pair.$2}와 같은가?',
      answerIndex: product == actual ? 1 : 2,
      options: const ['참', '거짓'],
      explanation: '$g × $l = $product, ${pair.$1}×${pair.$2} = $actual',
    );
  }

  MathProblem _lcmAppBus(Random r) {
    final a = 6 + r.nextInt(4) * 2;
    final b = 8 + r.nextInt(3) * 2;
    final l = _lcm(a, b);
    return MathProblem(
      question: 'A버스 ${a}분, B버스 ${b}분 간격. 동시 출발 후 다시 동시 출발은 몇 분 후?',
      answer: '$l',
      explanation: '$a와 $b의 최소공배수는 $l분입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmAppBell(Random r) {
    final a = 4 + r.nextInt(3);
    final b = 6 + r.nextInt(3);
    final l = _lcm(a, b);
    return MathProblem(
      question: 'A종 ${a}초, B종 ${b}초마다 울리는 종이 동시에 울린 뒤, '
          '다시 동시에 울리는 시각은 몇 초 후?',
      answer: '$l',
      explanation: '$a와 $b의 최소공배수는 $l초입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmAppTrack(Random r) {
    final a = 200;
    final b = 300;
    final l = _lcm(a, b);
    return MathProblem(
      question: 'A선수는 ${a}m, B선수는 ${b}m 트랙을 돕니다. '
          '출발선에서 다시 만나는 최소 거리(m)는?',
      answer: '$l',
      explanation: '다시 만나는 거리 = $a와 $b의 최소공배수 = ${l}m',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmAppGear(Random r) {
    final a = 12;
    final b = 18;
    final l = _lcm(a, b);
    return MathProblem(
      question: 'A톱니 ${a}개, B톱니 ${b}개가 맞물릴 때, '
          '같은 위치로 돌아오는 최소 맞물림 수(톱니 이동 수)는?',
      answer: '$l',
      explanation: '$a와 $b의 최소공배수는 $l입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmAppFloorTile(Random r) {
    final a = 15;
    final b = 20;
    final l = _lcm(a, b);
    return MathProblem(
      question: '가로 ${a}cm, 세로 ${b}cm 타일로 정사각형을 만들 때, '
          '한 변의 최소 길이(cm)는?',
      answer: '$l',
      explanation: '정사각형 한 변 = $a와 $b의 최소공배수 = $l cm',
      horizontalLayout: true,
    );
  }

  /// 소인수분해 꼴로 보여줄 두 수 (a, b, "a의 소인수분해", "b의 소인수분해").
  (int, int, String, String) _lcmPrimePair(Random r) {
    const primes = [2, 3, 5, 7];
    const sup = ['', '', '²', '³', '⁴'];
    String fmt(List<int> ex) {
      final parts = <String>[];
      for (var i = 0; i < primes.length; i++) {
        if (ex[i] > 0) parts.add('${primes[i]}${sup[ex[i]]}');
      }
      return parts.join(' × ');
    }

    int val(List<int> ex) {
      var v = 1;
      for (var i = 0; i < primes.length; i++) {
        for (var k = 0; k < ex[i]; k++) {
          v *= primes[i];
        }
      }
      return v;
    }

    for (var t = 0; t < 200; t++) {
      final ea = List<int>.generate(primes.length, (i) => 0);
      final eb = List<int>.generate(primes.length, (i) => 0);
      final used = 2 + r.nextInt(2); // 쓰는 소수 2~3개 (2, 3은 항상 후보)
      final idx = [0, 1, 2, 3]..shuffle(r);
      for (final i in idx.take(used)) {
        ea[i] = r.nextInt(4);
        eb[i] = r.nextInt(4);
      }
      final a = val(ea);
      final b = val(eb);
      if (a < 6 || b < 6 || a == b || a > 300 || b > 300) continue;
      var shared = false;
      for (var i = 0; i < primes.length; i++) {
        if (ea[i] > 0 && eb[i] > 0) shared = true;
      }
      if (!shared) continue;
      if (_lcm(a, b) > 1500) continue;
      return (a, b, fmt(ea), fmt(eb));
    }
    return (12, 18, '2² × 3', '2 × 3²');
  }

  MathProblem _lcmPrimeFactorDirect(Random r) {
    final (a, b, fa, fb) = _lcmPrimePair(r);
    final l = _lcm(a, b);
    return MathProblem(
      question: '$a = $fa, $b = $fb 일 때 두 수의 최소공배수는?',
      answer: '$l',
      explanation:
          '모든 소인수를 모으고, 각 지수는 둘 중 큰 값을 씁니다.\n'
          '(최대공약수는 작은 지수 — 혼동 주의)\n'
          '최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmPrimeFactorTheoryExample(Random r) {
    final (a, b, fa, fb) = _lcmPrimePair(r);
    final l = _lcm(a, b);
    return MathProblem(
      question: '$a = $fa, $b = $fb 에서 같은 소인수는 큰 지수를 택해 곱하면?',
      answer: '$l',
      explanation: '큰 지수로 곱 → $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmPrimeFactorVenn(Random r) {
    final (a, b, fa, fb) = _lcmPrimePair(r);
    final l = _lcm(a, b);
    return MathProblem(
      question: '$a와 $b의 소인수를 모두 포함해(지수는 큰 쪽) 곱하면?',
      answer: '$l',
      explanation:
          '$a = $fa, $b = $fb 이므로\n'
          '최소공배수 = 각 소인수의 최대 지수의 곱 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmCommonDenominator(Random r) {
    final d1 = 4 + r.nextInt(4) * 2;
    final d2 = 6 + r.nextInt(4) * 2;
    final l = _lcm(d1, d2);
    return MathProblem(
      question: '분모 $d1과 $d2의 분수를 통분할 때 공통 분모의 최솟값은?',
      answer: '$l',
      explanation: '통분 분모 = $d1과 $d2의 최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmComputeDirect(Random r) {
    final pair = _randomGcdPair(r);
    final l = _lcm(pair.$1, pair.$2);
    return MathProblem(
      question: '${pair.$1}과 ${pair.$2}의 최소공배수는?',
      answer: '$l',
      explanation: '최소공배수 = $l',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmComputeMixed(Random r) {
    final nums = [8, 12, 15, 20];
    final a = nums[r.nextInt(nums.length)];
    final b = nums[r.nextInt(nums.length)];
    final l = _lcm(a, b);
    return MathProblem(
      question: '$a와 $b의 최소공배수를 구하세요.',
      answer: '$l',
      explanation: '$a와 $b의 최소공배수는 $l입니다.',
      horizontalLayout: true,
    );
  }

  MathProblem _lcmComputeChain(Random r) {
    final a = 6;
    final b = 8;
    final c = 10;
    final answer = _lcm3(a, b, c);
    return MathProblem(
      question: '$a와 $b의 최소공배수를 구한 뒤, 그 값과 $c의 최소공배수는?',
      answer: '$answer',
      explanation: '$a, $b, $c의 최소공배수는 $answer입니다.',
      horizontalLayout: true,
    );
  }

  List<int> _commonDivisors(int a, int b) {
    final g = _gcd(a, b);
    return _divisors(g);
  }

  int _gcd3(int a, int b, int c) => _gcd(_gcd(a, b), c);

  int _lcm4(List<int> nums) {
    var result = nums.first;
    for (var i = 1; i < nums.length; i++) {
      result = _lcm(result, nums[i]);
    }
    return result;
  }

  // ── helpers ──────────────────────────────────────────────

  /// n의 진약수(1·n 제외) 중 하나. n이 소수 등이면 null.
  /// 약수가 아닌 값을 절대 반환하지 않음 (과거: 소수일 때 2를 잘못 반환).
  int? _tryPickProperDivisor(int n, Random r) {
    final divs = _divisors(n).where((d) => d > 1 && d < n).toList();
    if (divs.isEmpty) return null;
    return divs[r.nextInt(divs.length)];
  }

  /// 진약수 필수. 없으면 합성수로 재시도.
  int _pickProperDivisor(int n, Random r) {
    final d = _tryPickProperDivisor(n, r);
    if (d != null) return d;
    // 소수 등: 안전한 합성수로 대체 선택
    for (var t = 0; t < 20; t++) {
      final m = 12 + r.nextInt(48);
      final dd = _tryPickProperDivisor(m, r);
      if (dd != null) return dd;
    }
    return 2; // 12의 약수 등 최후 수단 (호출부가 n을 안 쓰면 안 됨)
  }

  List<int> _numericOptions({
    required int correct,
    required Random random,
    List<int> distractors = const [],
    bool Function(int)? predicate,
  }) {
    final options = <int>{correct};
    bool ok(int d) {
      if (d <= 0 || d == correct) return false;
      if (predicate != null && !predicate(d)) return false;
      return true;
    }

    // 오답 후보도 predicate를 반드시 통과 (이중 정답 방지)
    for (final d in distractors) {
      if (ok(d)) options.add(d);
      if (options.length >= 4) break;
    }
    var fallback = correct + 1;
    while (options.length < 4) {
      if (ok(fallback)) options.add(fallback);
      fallback++;
      if (fallback > 300) {
        // 마지막 수단: predicate 없이 근처 수 (거의 발생하지 않음)
        for (var t = 1; t < 200 && options.length < 4; t++) {
          if (t != correct) options.add(t);
        }
        break;
      }
    }
    final shuffled = options.toList()..shuffle(random);
    final result = shuffled.take(4).toList();
    if (!result.contains(correct)) {
      result[random.nextInt(result.length.clamp(1, 4))] = correct;
    }
    result.shuffle(random);
    return result;
  }

  List<int> _divisors(int n) => [
        for (var i = 1; i <= n; i++)
          if (n % i == 0) i,
      ];

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = a % b;
      a = b;
      b = t;
    }
    return a.abs();
  }

  int _lcm(int a, int b) {
    final g = _gcd(a, b);
    return a ~/ g * b;
  }

  int _lcm3(int a, int b, int c) => _lcm(_lcm(a, b), c);

  MathProblem _choice({
    required String question,
    required int answerIndex,
    required List<String> options,
    required String explanation,
    bool horizontalLayout = true,
  }) {
    final buffer = StringBuffer(question.trimRight())
      ..writeln()
      ..writeln()
      ..writeln('(답: 번호만 1~${options.length})');
    for (var i = 0; i < options.length; i++) {
      buffer.writeln('${i + 1}. ${options[i]}');
    }
    return MathProblem(
      question: buffer.toString().trimRight(),
      answer: '$answerIndex',
      explanation: '정답: ${options[answerIndex - 1]}\n$explanation',
      horizontalLayout: horizontalLayout,
    );
  }
}
