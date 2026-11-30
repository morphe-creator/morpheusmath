import 'dart:math';

import 'package:morpheusmath/features/math_training/data/high_geometry_explanation.dart';
import 'package:morpheusmath/features/math_training/domain/dual_pane_text.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/math_utils.dart';
import 'package:morpheusmath/features/math_training/domain/xy_pair_answer.dart';

int levelIdSeed(String id) => id.codeUnits.fold(0, (a, b) => a + b);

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

  /// 이유 보기: 수직선 거리 비교만 참. −가 하나면 항상 음수 등은 거짓.
  static bool add01ReasonIsCorrect(String option) {
    final t = option.replaceAll(' ', '');
    if (t.contains('하나라도')) return false;
    if (t.contains('절댓값을더해야')) return false;
    if (t.contains('두번째')) return false;
    if (t.contains('작은수의부호')) return false;
    if (t.contains('상쇄')) return true;
    return t.contains('왼쪽') && t.contains('오른쪽') && t.contains('크');
  }

  /// 방법 보기: 같은 부호는 절댓값 합, 다른 부호는 절댓값 차.
  static bool add01MethodIsCorrect(String option, int a, int b) {
    final t = option.replaceAll(' ', '').replaceAll('-', '−');
    final da = a.abs();
    final db = b.abs();
    final same = (a < 0) == (b < 0);
    final hasSum = t.contains('$da+$db') || t.contains('$db+$da');
    final big = da >= db ? da : db;
    final small = da >= db ? db : da;
    final hasDiff = t.contains('$big−$small') || t.contains('$big-$small');
    if (same) {
      if (!hasSum || hasDiff) return false;
      if (a < 0) return t.contains('음수');
      return t.contains('양수') && !t.contains('음수');
    }
    if (!hasDiff || hasSum) return false;
    final neg = (da >= db ? a : b) < 0;
    if (neg) return t.contains('음수') && !t.contains('양수');
    return t.contains('양수') && !t.contains('음수');
  }

  /// 여러 항: “절댓값만 모두 더한다”가 잘못된 방법.
  static bool add02BadMethodIsTheAnswer(String option) {
    final t = option.replaceAll(' ', '');
    return t.contains('절댓값만') ||
        (t.contains('모두더한') && t.contains('첫번째'));
  }

  /// 묶기 가능한 이유: 교환·결합만 참.
  static bool add02PrincipleIsCorrect(String option) {
    final t = option.replaceAll(' ', '');
    if (t.contains('음수는항상마지막')) return false;
    if (t.contains('괄호가있는수는모두먼저')) return false;
    if (t.contains('양수의절댓값이항상')) return false;
    return t.contains('바꾸어도') && t.contains('같');
  }

  List<MathProblem> generate(String levelId, int count) {
    return switch (levelId) {
      'M-ADD-01' => _generateAdd01(count),
      'M-ADD-02' => _generateAdd02(count),
      'M-ADD-03' => _generateAdd03(count),
      'M-ADD-04' => _generateAdd04(count),
      'M-SUB-01' => _generateParenBinary(count, _IntegerOp.sub),
      'M-SUB-02' => _generateParenChain(count, 3, 5, _IntegerOp.sub),
      'M-SUB-03' => _generateIntegerBinary(count, _IntegerOp.sub),
      'M-SUB-04' => _generateIntegerChain(count, 3, 5, _IntegerOp.sub),
      'M-MUL-01' => _generateParenBinary(count, _IntegerOp.mul),
      'M-MUL-02' => _generateParenChain(count, 3, 5, _IntegerOp.mul),
      'M-MUL-03' => _generateIntegerBinary(count, _IntegerOp.mul),
      'M-MUL-04' => _generateIntegerChain(count, 3, 5, _IntegerOp.mul),
      'M-DIV-01' => _generateDiv01(count),
      'M-DIV-02' => _generateDiv02(count),
      'M-DIV-03' => _generateDiv03(count),
      'M-DIV-04' => _generateDiv04(count),
      // 유리수 05=2항, 06=3~4항. 무리수 07~11은 M-IRR과 병행 유지.
      'M-ADD-05' => _generateAdd05(count),
      'M-ADD-06' => _generateAdd06(count),
      'M-ADD-07' => _generateIrrationalAddMix(count),
      'M-ADD-08' => _generateLikeRadicalAdd(count),
      'M-ADD-09' => _generateSquareFactorAdd(count),
      'M-ADD-10' => _generateMultipleIrrationalAdd(count),
      'M-ADD-11' => _generateRationalIrrationalMixAdd(count),
      'M-ADD-12' => _generateRepeatingDecimalToFraction(count),
      'M-SUB-05' => _generateSub05(count),
      'M-SUB-06' => _generateSub06(count),
      'M-SUB-07' => _generateIrrationalSubMix(count),
      'M-SUB-08' => _generateLikeRadicalSub(count),
      'M-SUB-09' => _generateSquareFactorSub(count),
      'M-SUB-10' => _generateMultipleIrrationalSub(count),
      'M-SUB-11' => _generateRationalIrrationalMixSub(count),
      'M-MUL-05' => _generateMul05(count),
      'M-MUL-06' => _generateMul06(count),
      'M-MUL-07' => _generateIrrationalMulMix(count),
      'M-MUL-08' => _generateLikeRadicalMul(count),
      'M-MUL-09' => _generateCoeffRadicalMul(count),
      'M-MUL-10' => _generateMultipleIrrationalMul(count),
      'M-MUL-11' => _generateRationalIrrationalMixMul(count),
      'M-DIV-05' => _generateDiv05(count),
      'M-DIV-06' => _generateDiv06(count),
      'M-DIV-07' => _generateIrrationalDivMix(count),
      'M-DIV-08' => _generateLikeRadicalDiv(count),
      'M-DIV-09' => _generateSquareFactorDiv(count),
      'M-DIV-10' => _generateMultipleIrrationalDiv(count),
      'M-DIV-11' => _generateRationalIrrationalMixDiv(count),
      // M-MONO-01~08 / M-POLY-01~08 : parametric (title 기반 직관 명칭, MC, rich expl)
      // bank 삭제 후 이쪽으로 옴. 기존 bank 내용 변경/삭제에 대해 주석으로 알림.
      'M-MONO-01' => _generateMonomialCharacterMultiplication(count), // '문자의 곱셈'
      'M-MONO-02' => _generateMonomialCoefficientDegree(count), // '단항식의 계수·차수'
      'M-MONO-03' => _generateMonomialMultiplication(count), // '단항식 곱셈'
      'M-MONO-04' => _generateMonomialDivision(count), // '단항식 나눗셈'
      'M-MONO-05' => _generateMonomialPower(count), // '단항식 거듭제곱'
      'M-MONO-06' => _generateMonomialMixedOps(count), // '곱셈·나눗셈 혼합'
      'M-MONO-07' => _generateMonomialEvaluate(count), // '식의 값'
      'M-MONO-08' => _generateMonomialApplications(count), // '단항식 활용'
      'M-POLY-01' => _generatePolynomialLikeTermsIdentify(count), // '동류항 찾기'
      'M-POLY-02' => _generatePolynomialCombineLike(count), // '동류항 정리'
      'M-POLY-03' => _generatePolynomialAddition(count), // '다항식 덧셈'
      'M-POLY-04' => _generatePolynomialSubtraction(count), // '다항식 뺄셈'
      'M-POLY-05' => _generatePolynomialExpandParens(count), // '괄호 풀기'
      'M-POLY-06' => _generatePolynomialDistributive(count), // '분배법칙'
      'M-POLY-07' => _generatePolynomialDistributiveDoubleParen(count), // '분배법칙 (괄호 2개)'
      'M-POLY-08' => _generatePolynomialDistributiveNegLv5(count), // '분배법칙 Lv5 (−상수)'
      'M-POLY-09' => _generatePolynomialDistributiveNegLv6(count), // '분배법칙 Lv6 (−상수)'
      'M-POLY-10' => _generatePolynomialLinearProducts(count), // '일차식의 곱셈'
      'M-POLY-11' => _generatePolynomialEvaluate(count), // '다항식 식의 값'
      'M-POLY-12' => _generatePolynomialIdentitiesBasic(count), // 곱셈공식1 (a±b)²·합차
      'M-POLY-18' => _generatePolynomialIdentityXaXb(count), // 곱셈공식2 (x+a)(x+b)
      'M-POLY-13' => _generatePolynomialIdentitiesUse(count), // 활용1 수 계산
      'M-POLY-19' => _generatePolynomialIdentitiesSimplify(count), // 활용2 식 간단히
      'M-POLY-23' => _generatePolynomialIdentityTransform(count), // 활용3 곱셈공식의 변형(식의 값)
      'M-POLY-20' => _generatePolynomialRootSquareSumDiff(count), // 활용4 두 근 제곱 합·차
      'M-POLY-14' => _generatePolynomialFactorCommon(count), // 공통인수 인수분해
      'M-POLY-15' => _generatePolynomialFactorDifferenceSquares(count), // 합차공식 인수분해
      'M-POLY-16' => _generatePolynomialFactorPerfectSquare(count), // 완전제곱식 인수분해
      'M-POLY-17' => _generatePolynomialFactorQuadratic(count), // (x±a)(x±b) 합·곱
      'M-POLY-21' => _generatePolynomialFactorAx2BxC(count), // ax²+bx+c
      'M-POLY-22' => _generatePolynomialFactorToolboxFlow(count), // 인수분해 종합
      _ => const [],
    };
  }

  /// M-ADD-12 순환소수 → 기약분수
  List<MathProblem> _generateRepeatingDecimalToFraction(int count) {
    final out = <MathProblem>[];
    final used = <String>{};
    // (소수 표기, 기약 분수)
    final bank = <(String, String, String)>[
      ('0.333… (3이 무한 반복)', '1/3', 'x=0.333… → 10x=3.333… → 9x=3 → x=1/3'),
      ('0.666… (6이 무한 반복)', '2/3', 'x=0.666… → 10x=6.666… → 9x=6 → x=2/3'),
      ('0.111… (1이 무한 반복)', '1/9', '한 자리 순순환: 1/9'),
      ('0.222… (2이 무한 반복)', '2/9', '한 자리 순순환: 2/9'),
      ('0.555… (5이 무한 반복)', '5/9', '한 자리 순순환: 5/9'),
      ('0.1212… (12가 무한 반복)', '4/33', 'x=0.1212… → 100x=12.1212… → 99x=12 → x=12/99=4/33'),
      ('0.3636… (36이 무한 반복)', '4/11', '99x=36 → x=36/99=4/11'),
      ('0.0909… (09가 무한 반복)', '1/11', '99x=9 → x=9/99=1/11'),
      ('0.1666… (6이 1자리 뒤부터 반복)', '1/6', 'x=0.1666…, 10x=1.666…, 100x=16.666… → 90x=15 → x=1/6'),
      ('0.8333… (3이 1자리 뒤부터 반복)', '5/6', 'x=0.8333…, 10x=8.333…, 100x=83.333… → 90x=75 → x=5/6'),
      ('0.2777… (7이 1자리 뒤부터 반복)', '5/18', '일부순환: 10x=2.777…, 100x=27.777… → 90x=25 → x=25/90=5/18'),
      ('0.142142… (142 반복)', '142/999', '세 자리 순순환: 142/999 (약분 가능하면 약분)'),
    ];
    var i = 0;
    while (out.length < count && i < count * 20) {
      final item = bank[_random.nextInt(bank.length)];
      i++;
      final q = '순환소수 ${item.$1} 을 기약분수로 나타내면?';
      if (!used.add(q)) continue;
      // 142/999 약분: gcd
      var ans = item.$2;
      if (ans == '142/999') {
        // leave as is or simplify if gcd
        ans = '142/999';
      }
      out.add(
        MathProblem(
          question: q,
          answer: ans,
          explanation: DualPaneText.encode(
            '순환소수 → 분수\n'
            '방정식 또는 자릿수 공식',
            '${item.$3}\n'
            '답: $ans',
          ),
          horizontalLayout: true,
          hint: '기약분수 a/b 형태 (예: 1/3)',
        ),
      );
    }
    return out;
  }

  /// M-ADD-01: 개념(부호·방법·이유)을 앞에, 계산을 뒤에. 수직선 이동으로 해설.
  List<MathProblem> _generateAdd01(int count) {
    final conceptual = _add01ConceptualBank()..shuffle(_random);
    final compute = _add01ComputeBank()..shuffle(_random);
    final out = <MathProblem>[];
    final seen = <String>{};
    final conceptCap = count <= 4 ? count : (count * 2 / 5).round().clamp(4, 8);
    final buckets = [
      conceptual.where((p) => p.question.contains('이유로')).toList(),
      conceptual.where((p) => p.question.contains('계산 방법')).toList(),
      conceptual.where((p) => p.question.contains('양수, 음수, 0')).toList(),
    ];
    var bi = 0;
    while (out.length < conceptCap && bi < conceptCap * 6) {
      final list = buckets[bi % buckets.length];
      bi++;
      if (list.isEmpty) continue;
      final p = list.removeLast();
      if (seen.add(p.question)) out.add(p);
    }
    for (final p in conceptual) {
      if (out.length >= conceptCap) break;
      if (seen.add(p.question)) out.add(p);
    }
    for (final p in compute) {
      if (out.length >= count) break;
      if (seen.add(p.question)) out.add(p);
    }
    return out;
  }

  List<MathProblem> _add01ConceptualBank() {
    final items = <MathProblem>[];
    const reasonPairs = <(int, int)>[
      (5, -8),
      (2, -7),
      (4, -9),
      (3, -6),
      (-8, 3),
      (-12, 7),
      (-9, 4),
      (9, -4),
      (6, -3),
      (-3, 5),
    ];
    for (final (a, b) in reasonPairs) {
      items.add(_add01ReasonMc(a, b));
      items.add(_add01SignMc(a, b));
      items.add(_add01MethodMc(a, b));
    }
    const cancel = [6, 7, 4, 5, 8];
    for (final k in cancel) {
      items.add(_add01SignMc(k, -k));
    }
    const sameNeg = [(-10, -2), (-5, -3), (-4, -7), (-2, -2)];
    for (final (a, b) in sameNeg) {
      items.add(_add01MethodMc(a, b));
      items.add(_add01SignMc(a, b));
    }
    return items.whereType<MathProblem>().toList();
  }

  List<MathProblem> _add01ComputeBank() {
    final items = <MathProblem>[];
    void addPair(int a, int b) {
      if (a == 0 && b == 0) return;
      items.add(_add01Compute(a, b));
    }

    for (final a in const [2, 3, 4, 5, 6, 7, 8, 9, 10, 12]) {
      for (final b in const [2, 3, 4, 5, 6]) {
        addPair(a, b);
        addPair(-a, -b);
      }
    }
    for (final a in const [2, 3, 4, 6, 8, 9, 10, 12]) {
      for (final b in const [3, 5, 7, 8]) {
        if (a == b) {
          addPair(a, -b);
          continue;
        }
        addPair(a, -b);
        addPair(-a, b);
      }
    }
    return items;
  }

  String _add01Expr(int a, int b) =>
      '${_formatParen(a)} + ${_formatParen(b)}';

  MathProblem _add01Compute(int a, int b) {
    final sum = a + b;
    final expr = _add01Expr(a, b);
    final same = (a < 0) == (b < 0) && a != 0 && b != 0;
    final da = a.abs();
    final db = b.abs();
    final left = '정답 $sum\n$expr = $sum';
    final String right;
    if (sum == 0) {
      right =
          '부호가 반대이고 절댓값이 같습니다. '
          '오른쪽 $da칸과 왼쪽 $db칸이 완전히 상쇄되어 0입니다.';
    } else if (same) {
      right = a < 0
          ? '둘 다 음수(왼쪽)이므로 절댓값을 더합니다. $da+$db=${da + db}, 부호는 음수 → $sum.'
          : '둘 다 양수(오른쪽)이므로 절댓값을 더합니다. $da+$db=$sum.';
    } else {
      final big = da > db ? da : db;
      final small = da > db ? db : da;
      final signSrc = da > db ? a : b;
      right =
          '부호가 다릅니다. 절댓값 차 $big−$small=${big - small}. '
          '절댓값이 더 큰 수 ${signSrc < 0 ? a : b}의 부호를 따라 $sum. '
          '수직선에서는 더 멀리 이동한 쪽의 방향이 남습니다.';
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$sum',
      explanation: DualPaneText.encode(left, right),
      horizontalLayout: true,
      hint: '첫 수에서 출발해 둘째 수의 방향·거리만큼 이동합니다.',
    );
  }

  MathProblem _add01SignMc(int a, int b) {
    final sum = a + b;
    final label = sum > 0
        ? '양수'
        : sum < 0
            ? '음수'
            : '0';
    return _add01FourChoice(
      stem: '${_add01Expr(a, b)}의 계산 결과는 양수, 음수, 0 중 무엇입니까?',
      correct: label,
      distractors: ['양수', '음수', '0', '알 수 없다'],
      left: '정답 $label\n${_add01Expr(a, b)} = $sum',
      right: sum == 0
          ? '부호가 반대이고 절댓값이 같아 완전히 상쇄됩니다.'
          : (a < 0) == (b < 0)
              ? '부호가 같으므로 결과의 부호도 같습니다.'
              : '부호가 다르므로 절댓값이 더 큰 수의 부호를 따릅니다. '
                  '|$a|=${a.abs()}, |$b|=${b.abs()}.',
    )!;
  }

  MathProblem _add01MethodMc(int a, int b) {
    final da = a.abs();
    final db = b.abs();
    final same = (a < 0) == (b < 0);
    late final String correct;
    late final List<String> wrongs;
    if (same) {
      if (a < 0) {
        correct = '$da+$db를 계산하고 음수 부호를 붙인다';
        wrongs = [
          '${da > db ? da : db}−${da > db ? db : da}를 계산하고 음수 부호를 붙인다',
          '$da+$db를 계산하고 양수로 나타낸다',
          '${da > db ? da : db}−${da > db ? db : da}를 계산하고 양수로 나타낸다',
        ];
      } else {
        correct = '$da+$db를 계산하고 양수로 나타낸다';
        wrongs = [
          '$da+$db를 계산하고 음수 부호를 붙인다',
          '${da > db ? da : db}−${da > db ? db : da}를 계산하고 양수로 나타낸다',
          '${da > db ? da : db}−${da > db ? db : da}를 계산하고 음수 부호를 붙인다',
        ];
      }
    } else {
      final big = da > db ? da : db;
      final small = da > db ? db : da;
      final neg = (da > db ? a : b) < 0;
      if (neg) {
        correct = '$big−$small를 계산하고 음수 부호를 붙인다';
        wrongs = [
          '$big−$small를 계산하고 양수로 나타낸다',
          '$da+$db를 계산하고 음수 부호를 붙인다',
          '$da+$db를 계산하고 양수로 나타낸다',
        ];
      } else {
        correct = '$big−$small를 계산하고 양수로 나타낸다';
        wrongs = [
          '$big−$small를 계산하고 음수 부호를 붙인다',
          '$da+$db를 계산하고 음수 부호를 붙인다',
          '$da+$db를 계산하고 양수로 나타낸다',
        ];
      }
    }
    return _add01FourChoice(
      stem: '${_add01Expr(a, b)}의 계산 방법으로 옳은 것은?',
      correct: correct,
      distractors: wrongs,
      left: '정답: $correct',
      right: same
          ? '부호가 같으면 절댓값을 더하고 공통 부호를 붙입니다.'
          : '부호가 다르면 절댓값의 차를 구하고, 절댓값이 더 큰 수의 부호를 붙입니다.',
    )!;
  }

  MathProblem _add01ReasonMc(int a, int b) {
    final sum = a + b;
    final da = a.abs();
    final db = b.abs();
    final leftMove = (a < 0 ? da : 0) + (b < 0 ? db : 0);
    final rightMove = (a > 0 ? da : 0) + (b > 0 ? db : 0);
    final String correct;
    if (sum < 0) {
      correct =
          '왼쪽으로 이동하는 거리 $leftMove이 오른쪽으로 이동하는 거리 $rightMove보다 크기 때문이다';
    } else if (sum > 0) {
      correct =
          '오른쪽으로 이동하는 거리 $rightMove이 왼쪽으로 이동하는 거리 $leftMove보다 크기 때문이다';
    } else {
      correct = '왼쪽 거리와 오른쪽 거리가 같아 완전히 상쇄되기 때문이다';
    }
    const wrongs = [
      '음수가 하나라도 있으면 결과는 항상 음수이기 때문이다',
      '두 수의 절댓값을 더해야 하기 때문이다',
      '덧셈에서는 항상 두 번째 수의 부호를 따르기 때문이다',
      '절댓값이 작은 수의 부호를 따르기 때문이다',
    ];
    return _add01FourChoice(
      stem:
          '${_add01Expr(a, b)}의 결과가 ${sum > 0 ? '양수' : sum < 0 ? '음수' : '0'}가 되는 이유로 가장 알맞은 것은?',
      correct: correct,
      distractors: wrongs,
      left: '정답: 더 멀리 이동한 쪽의 방향이 남는다',
      right:
          '${_formatParen(a)}는 ${a >= 0 ? '오른쪽 $da' : '왼쪽 $da'}칸, '
          '${_formatParen(b)}는 ${b >= 0 ? '오른쪽 $db' : '왼쪽 $db'}칸입니다. '
          '서로 반대인 만큼 상쇄되고 더 큰 이동의 방향이 결과에 남습니다.',
    )!;
  }

  MathProblem? _add01FourChoice({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String left,
    required String right,
  }) {
    final seen = <String>{correct};
    final wrongs = <String>[];
    for (final d in distractors) {
      if (!seen.add(d)) continue;
      wrongs.add(d);
      if (wrongs.length >= 3) break;
    }
    if (wrongs.length < 3) return null;
    final opts = [correct, ...wrongs.take(3)];
    opts.shuffle(Random(stem.hashCode ^ correct.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final buf = StringBuffer('$stem\n(답: 번호 1~4)\n');
    for (var i = 0; i < 4; i++) {
      buf.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$idx',
      explanation: DualPaneText.encode(left, right),
      horizontalLayout: false,
      multipleChoiceGridLayout: false,
    );
  }

  /// M-ADD-02: 개념(방법·부호·교환법칙) 앞, 3~5항 계산 뒤.
  List<MathProblem> _generateAdd02(int count) {
    final conceptual = _add02ConceptualBank()..shuffle(_random);
    final compute = _add02ComputeBank()..shuffle(_random);
    final out = <MathProblem>[];
    final seen = <String>{};
    final conceptCap = count <= 4 ? count : (count * 2 / 5).round().clamp(4, 8);
    final buckets = [
      conceptual.where((p) => p.question.contains('옳지 않은')).toList(),
      conceptual.where((p) => p.question.contains('양수, 음수, 0')).toList(),
      conceptual
          .where((p) => p.question.contains('묶어 계산할 수 있는 이유'))
          .toList(),
    ];
    var i = 0;
    while (out.length < conceptCap && i < conceptCap * 6) {
      final list = buckets[i % buckets.length];
      i++;
      if (list.isEmpty) continue;
      final p = list.removeLast();
      if (seen.add(p.question)) out.add(p);
    }
    for (final p in compute) {
      if (out.length >= count) break;
      if (seen.add(p.question)) out.add(p);
    }
    return out;
  }

  String _add02Expr(List<int> terms) =>
      terms.map(_formatParen).join(' + ');

  int _add02Pos(List<int> t) => t.where((n) => n > 0).fold(0, (a, b) => a + b);

  int _add02Neg(List<int> t) => t.where((n) => n < 0).fold(0, (a, b) => a + b);

  List<MathProblem> _add02ConceptualBank() {
    const groups = <List<int>>[
      [-2, 7, -5, 4],
      [-8, 3, -5, 6],
      [4, -7, 6, -2],
      [-3, 8, -6],
      [5, -3, 7, -6],
      [-6, 10, -2],
      [-5, 0, 9, -4],
      [2, -9, 4, -1, 3],
      [-4, 7, -5],
      [-1, 3, -4, 6],
    ];
    final items = <MathProblem>[];
    for (final t in groups) {
      items.add(_add02MethodMc(t));
      items.add(_add02SignMc(t));
      items.add(_add02PrincipleMc(t));
    }
    return items;
  }

  List<MathProblem> _add02ComputeBank() {
    const lists = <List<int>>[
      [2, 10, 4],
      [3, 5, 6],
      [1, 8, 2, 4],
      [-6, 10, -2],
      [-3, 8, -6],
      [-4, 7, -5],
      [5, -3, 7, -6],
      [-2, 7, -5, 4],
      [-6, 10, -4, -4, 0],
      [-5, 0, 9, -4],
      [-3, 8, -2],
      [-6, 4, -3, 8, -2],
      [4, -2, 7, -5],
      [-1, 3, -4, 6],
      [9, -4, -3, 2],
      [-8, 5, -1, 6, -2],
      [3, -8, 6, -2],
      [-7, -2, -1],
      [4, 5, -9],
      [-10, 3, 4, 2],
      [6, -6, 5, -4],
      [-2, 0, 8, -3],
      [1, -5, 2, -4, 8],
      [-9, 2, -2, 7],
    ];
    return [for (final t in lists) _add02Compute(t)];
  }

  MathProblem _add02Compute(List<int> terms) {
    final sum = terms.fold(0, (a, b) => a + b);
    final expr = _add02Expr(terms);
    final pos = _add02Pos(terms);
    final neg = _add02Neg(terms);
    final leftSteps = <String>[];
    var run = terms.first;
    leftSteps.add('${_formatParen(run)}');
    for (var i = 1; i < terms.length; i++) {
      run += terms[i];
      leftSteps.add('${_formatParen(run)}');
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$sum',
      explanation: DualPaneText.encode(
        '정답 $sum\n$expr = $sum',
        '왼쪽부터: ${leftSteps.join(' → ')}.\n'
            '묶기: 양수 합 $pos, 음수 합 $neg, $pos+($neg)=$sum.',
      ),
      horizontalLayout: true,
      hint: '왼쪽부터 두 항씩, 또는 양수끼리·음수끼리 묶기.',
    );
  }

  MathProblem _add02SignMc(List<int> terms) {
    final sum = terms.fold(0, (a, b) => a + b);
    final label = sum > 0
        ? '양수'
        : sum < 0
            ? '음수'
            : '0';
    final pos = _add02Pos(terms);
    final negAbs = -_add02Neg(terms);
    return _add01FourChoice(
      stem: '${_add02Expr(terms)}의 결과는 양수, 음수, 0 중 무엇입니까?',
      correct: label,
      distractors: const ['양수', '음수', '0', '알 수 없다'],
      left: '정답 $label\n${_add02Expr(terms)} = $sum',
      right:
          '양수의 합 $pos, 음수의 절댓값 합 $negAbs. '
          '${pos > negAbs ? '양수 쪽이 더 큽니다.' : pos < negAbs ? '음수 쪽이 더 큽니다.' : '크기가 같아 0입니다.'}',
    )!;
  }

  MathProblem _add02MethodMc(List<int> terms) {
    final expr = _add02Expr(terms);
    final a = terms[0];
    final b = terms[1];
    return _add01FourChoice(
      stem: '$expr를 계산하는 방법으로 옳지 않은 것은?',
      correct: '절댓값만 모두 더한 뒤 첫 번째 수의 부호를 붙인다',
      distractors: [
        '${_formatParen(a)}+${_formatParen(b)}을 먼저 계산한다',
        '양수끼리와 음수끼리를 각각 먼저 계산한다',
        '항의 순서를 바꾸어 같은 부호끼리 모아 계산한다',
        '왼쪽부터 두 항씩 차례로 계산한다',
      ],
      left: '정답: 절댓값만 모두 더하면 안 된다',
      right:
          '덧셈은 왼쪽부터 해도 되고 같은 부호끼리 묶어도 됩니다. '
          '양수·음수가 섞여 있을 때 절댓값만 모두 더하면 방향(부호)이 사라집니다.',
    )!;
  }

  MathProblem _add02PrincipleMc(List<int> terms) {
    return _add01FourChoice(
      stem:
          '${_add02Expr(terms)}에서 양수끼리와 음수끼리 먼저 묶어 계산할 수 있는 이유로 가장 알맞은 것은?',
      correct: '덧셈에서는 항의 순서와 묶는 방법을 바꾸어도 결과가 같기 때문이다',
      distractors: const [
        '음수는 항상 마지막에 계산해야 하기 때문이다',
        '괄호가 있는 수는 모두 먼저 계산해야 하기 때문이다',
        '양수의 절댓값이 항상 음수의 절댓값보다 크기 때문이다',
      ],
      left: '정답: 교환법칙·결합법칙',
      right:
          'a+b=b+a, (a+b)+c=a+(b+c) 이므로 편한 항끼리 먼저 묶어도 됩니다. '
          '양수의 절댓값이 항상 더 큰 것은 아닙니다.',
    )!;
  }

  /// M-ADD-03: 부호를 보고 빠르게 계산. 개념 MC보다 연산형을 고르게.
  List<MathProblem> _generateAdd03(int count) {
    final buckets = [
      _add03PairsSamePos(),
      _add03PairsSameNeg(),
      _add03PairsOppPosLargerBehind(), // a>0, b<0, |a|>|b|
      _add03PairsOppNegLargerBehind(), // a>0, b<0, |b|>|a|
      _add03PairsOppPosLargerFront(), // a<0, b>0, |b|>|a|
      _add03PairsOppNegLargerFront(), // a<0, b>0, |a|>|b|
      _add03PairsCancel(),
      _add03PairsZero(),
      _add03PairsSmallDiff(),
      _add03PairsLargeDiff(),
    ];
    for (final b in buckets) {
      b.shuffle(_random);
    }
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 20) {
      final bucket = buckets[i % buckets.length];
      i++;
      if (bucket.isEmpty) continue;
      final pair = bucket.removeLast();
      final p = _add03Compute(pair.$1, pair.$2);
      if (seen.add(p.question)) out.add(p);
    }
    return out;
  }

  String _add03Expr(int a, int b) => '${_format(a)} + ${_format(b)}';

  List<(int, int)> _add03PairsSamePos() => [
        for (final a in [3, 4, 5, 8, 10, 12, 15])
          for (final b in [2, 4, 5, 7])
            if (a != b || a >= 4) (a, b),
      ];

  List<(int, int)> _add03PairsSameNeg() => [
        for (final a in [3, 4, 6, 8, 9, 11, 15])
          for (final b in [2, 5, 7, 9])
            if (a != b) (-a, -b),
      ];

  List<(int, int)> _add03PairsOppPosLargerBehind() => [
        (9, -4),
        (10, -3),
        (8, -3),
        (17, -5),
        (15, -9),
        (12, -5),
        (11, -2),
        (14, -6),
        (7, -1),
        (13, -4),
      ];

  List<(int, int)> _add03PairsOppNegLargerBehind() => [
        (6, -11),
        (5, -11),
        (4, -9),
        (3, -8),
        (2, -7),
        (8, -15),
        (7, -12),
        (1, -9),
        (9, -16),
        (5, -8),
      ];

  List<(int, int)> _add03PairsOppPosLargerFront() => [
        (-6, 13),
        (-4, 10),
        (-3, 8),
        (-5, 12),
        (-2, 9),
        (-7, 15),
        (-1, 8),
        (-8, 14),
        (-4, 11),
        (-6, 9),
      ];

  List<(int, int)> _add03PairsOppNegLargerFront() => [
        (-12, 7),
        (-15, 9),
        (-9, 5),
        (-11, 4),
        (-8, 3),
        (-14, 6),
        (-10, 2),
        (-13, 5),
        (-16, 7),
        (-9, 8),
      ];

  List<(int, int)> _add03PairsCancel() => [
        for (final k in [5, 6, 7, 8, 9, 11, 12, 13, 4, 15]) ...[
          (k, -k),
          (-k, k),
        ],
      ];

  List<(int, int)> _add03PairsZero() => [
        for (final a in [5, 8, -6, -13, 11, -4, 9, -15, 7, -10]) (a, 0),
        for (final b in [3, -8, 12, -5]) (0, b),
      ];

  List<(int, int)> _add03PairsSmallDiff() => [
        (-9, 8),
        (9, -8),
        (-8, 7),
        (8, -7),
        (-6, 5),
        (6, -5),
        (-12, 11),
        (11, -10),
        (-4, 3),
        (5, -4),
      ];

  List<(int, int)> _add03PairsLargeDiff() => [
        (17, -5),
        (-18, 3),
        (16, -2),
        (-15, 4),
        (19, -6),
        (-17, 2),
        (14, -3),
        (-19, 5),
        (18, -4),
        (-16, 1),
      ];

  MathProblem _add03Compute(int a, int b) {
    final sum = a + b;
    final expr = _add03Expr(a, b);
    final da = a.abs();
    final db = b.abs();
    final left = '정답 $sum\n$expr = $sum';
    late final String right;
    if (b == 0 || a == 0) {
      right = '0을 더해도 값이 변하지 않습니다. 결과는 ${a == 0 ? b : a}입니다.';
    } else if (sum == 0) {
      right = '부호가 반대이고 절댓값이 같아 완전히 상쇄되므로 0입니다.';
    } else if ((a < 0) == (b < 0)) {
      right = a < 0
          ? '둘 다 음수이므로 절댓값을 더합니다. $da+$db=${da + db}, 부호는 음수 → $sum.'
          : '부호가 같고 둘 다 양수이므로 절댓값을 더합니다. $da+$db=$sum.';
    } else {
      final big = da > db ? da : db;
      final small = da > db ? db : da;
      final signSrc = da > db ? a : b;
      right =
          '부호가 다르므로 절댓값의 차 $big−$small=${big - small}. '
          '절댓값이 더 큰 수가 ${signSrc < 0 ? '음수' : '양수'}이므로 결과는 $sum.';
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$sum',
      explanation: DualPaneText.encode(left, right),
      horizontalLayout: true,
      hint: '먼저 부호, 그다음 절댓값.',
    );
  }

  /// M-ADD-04: 괄호 없는 정수 혼합 −5−3+4. +는 오른쪽, −는 왼쪽.
  List<MathProblem> _generateAdd04(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard++ < count * 40) {
      final n = 3 + _random.nextInt(3); // 3~5
      final terms = _add04Terms(n);
      final expr = _formatBareSignedChain(terms);
      if (!seen.add(expr)) continue;
      final sum = terms.fold<int>(0, (a, b) => a + b);
      out.add(_add04Problem(terms, expr, sum));
    }
    return out;
  }

  List<int> _add04Terms(int n) {
    for (var attempt = 0; attempt < 40; attempt++) {
      final terms = <int>[];
      for (var i = 0; i < n; i++) {
        var v = 1 + _random.nextInt(9);
        if (_random.nextBool()) v = -v;
        terms.add(v);
      }
      final restPos = terms.skip(1).every((t) => t > 0);
      final restNeg = terms.skip(1).every((t) => t < 0);
      if (restPos || restNeg) terms[1] = -terms[1];
      var run = 0;
      var ok = true;
      for (final t in terms) {
        run += t;
        if (run.abs() > 18) {
          ok = false;
          break;
        }
      }
      if (ok) return terms;
    }
    return [-5, -3, 4];
  }

  String _formatBareSignedChain(List<int> terms) {
    final buf = StringBuffer();
    for (var i = 0; i < terms.length; i++) {
      final v = terms[i];
      if (i == 0) {
        buf.write('$v');
      } else if (v >= 0) {
        buf.write('+$v');
      } else {
        buf.write('$v');
      }
    }
    return buf.toString();
  }

  MathProblem _add04Problem(List<int> terms, String expr, int sum) {
    final steps = <String>[];
    var pos = terms.first;
    steps.add('출발 ${terms.first}');
    for (var i = 1; i < terms.length; i++) {
      final t = terms[i];
      final next = pos + t;
      if (t >= 0) {
        steps.add('$pos에서 오른쪽 $t칸 → $next');
      } else {
        steps.add('$pos에서 왼쪽 ${-t}칸 → $next');
      }
      pos = next;
    }
    final paren = terms.map(_formatParen).join('+');
    return MathProblem(
      question: '$expr = ',
      answer: '$sum',
      explanation: DualPaneText.encode(
        '정답 $sum\n$expr = $sum',
        '${steps.join('. ')}.\n'
            '$expr = $paren 이므로 괄호 덧셈과 같습니다. +는 오른쪽, −는 왼쪽입니다.',
      ),
      horizontalLayout: true,
      hint: '+는 오른쪽, −는 왼쪽. 왼쪽부터 한 칸씩.',
    );
  }

  /// M-ADD-05: 유리수 2항. 통분 후 수직선 이동.
  List<MathProblem> _generateAdd05(int count) {
    final buckets = <List<MathProblem> Function()>[
      () => [_add06FracChain(2, sameDen: true)].whereType<MathProblem>().toList(),
      () => [_add06FracChain(2, sameDen: false)].whereType<MathProblem>().toList(),
      () => [_add06DecimalChain(2)].whereType<MathProblem>().toList(),
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 30) {
      final made = buckets[i % buckets.length]();
      i++;
      for (final p in made) {
        if (seen.add(p.question)) out.add(p);
        if (out.length >= count) break;
      }
    }
    return out;
  }

  /// M-ADD-06: 유리수 3~4항. 통분 후 수직선처럼 이어 더한다.
  List<MathProblem> _generateAdd06(int count) {
    final buckets = <List<MathProblem> Function()>[
      () => [_add06FracChain(3, sameDen: true)].whereType<MathProblem>().toList(),
      () => [_add06FracChain(3, sameDen: false)].whereType<MathProblem>().toList(),
      () => [_add06FracChain(4, sameDen: false)].whereType<MathProblem>().toList(),
      () => [_add06WordStyle()].whereType<MathProblem>().toList(),
      () => [_add06DecimalChain(3)].whereType<MathProblem>().toList(),
      () => [_add06MixedFracDecimal()].whereType<MathProblem>().toList(),
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 30) {
      final made = buckets[i % buckets.length]();
      i++;
      for (final p in made) {
        if (seen.add(p.question)) out.add(p);
        if (out.length >= count) break;
      }
    }
    return out;
  }

  MathProblem? _add06FracChain(int n, {required bool sameDen}) {
    final dens = sameDen
        ? List.filled(n, [2, 3, 4, 5, 6, 8][_random.nextInt(6)])
        : List.generate(n, (_) => [2, 3, 4, 5, 6, 8, 10][_random.nextInt(7)]);
    final terms = <(int, int)>[];
    for (var i = 0; i < n; i++) {
      final d = dens[i];
      var num = 1 + _random.nextInt(d - 1);
      if (_random.nextBool()) num = -num;
      terms.add((num, d));
    }
    if (terms.every((t) => t.$1 > 0) || terms.every((t) => t.$1 < 0)) {
      terms[1] = (-terms[1].$1, terms[1].$2);
    }
    return _add06FromFracs(terms, parenNeg: true);
  }

  MathProblem? _add06WordStyle() {
    // 1/2 + (−1/3) + 1/6 계열
    const pool = <List<(int, int)>>[
      [(1, 2), (-1, 3), (1, 6)],
      [(1, 2), (-1, 4), (1, 4)],
      [(2, 3), (-1, 2), (1, 6)],
      [(1, 3), (1, 6), (-1, 2)],
      [(3, 4), (-1, 2), (1, 4)],
      [(1, 5), (-2, 5), (3, 10)],
      [(5, 6), (-1, 3), (-1, 6)],
      [(1, 4), (1, 3), (-1, 6)],
    ];
    final terms = pool[_random.nextInt(pool.length)];
    return _add06FromFracs(terms, parenNeg: true);
  }

  MathProblem? _add06DecimalChain(int n) {
    const cents = [25, 50, 75, 20, 40, 5, 15, 80];
    final terms = <(int, int)>[];
    for (var i = 0; i < n; i++) {
      var c = cents[_random.nextInt(cents.length)];
      if (_random.nextBool()) c = -c;
      terms.add((c, 100));
    }
    if (terms.skip(1).every((t) => t.$1 > 0) ||
        terms.skip(1).every((t) => t.$1 < 0)) {
      terms[1] = (-terms[1].$1, 100);
    }
    return _add06FromFracs(terms, asDecimal: true, parenNeg: true);
  }

  MathProblem? _add06MixedFracDecimal() {
    final a = (1, 2);
    final b = _random.nextBool() ? (-1, 4) : (-25, 100);
    final c = _random.nextBool() ? (1, 4) : (25, 100);
    return _add06FromFracs([a, b, c], parenNeg: true);
  }

  MathProblem? _add06FromFracs(
    List<(int, int)> terms, {
    bool parenNeg = false,
    bool asDecimal = false,
  }) {
    if (terms.length < 2) return null;
    var accN = 0;
    var accD = 1;
    final shown = <String>[];
    final moves = <String>[];
    for (var i = 0; i < terms.length; i++) {
      final t = terms[i];
      final g = gcd(t.$1.abs(), t.$2);
      final n = t.$1 ~/ g;
      final d = t.$2 ~/ g;
      shown.add(_add06ShowTerm(n, d, asDecimal: asDecimal, parenIfNeg: parenNeg));
      if (i == 0) {
        accN = n;
        accD = d;
        moves.add('출발 ${_add06ShowTerm(n, d, asDecimal: asDecimal)}');
      } else {
        final prev = reducedFraction(accN, accD);
        accN = accN * d + n * accD;
        accD = accD * d;
        final g2 = gcd(accN.abs(), accD);
        accN ~/= g2;
        accD ~/= g2;
        final here = reducedFraction(accN, accD);
        final dist = _add06ShowTerm(n.abs(), d, asDecimal: asDecimal);
        if (n >= 0) {
          moves.add('$prev에서 오른쪽 $dist → $here');
        } else {
          moves.add('$prev에서 왼쪽 $dist → $here');
        }
      }
    }
    final pretty = <String>[];
    for (var i = 0; i < shown.length; i++) {
      if (i == 0) {
        pretty.add(shown[i]);
      } else {
        pretty.add(' + ${shown[i]}');
      }
    }
    final question = '${pretty.join()} = ';
    final ans = reducedFraction(accN, accD);
    final left = '정답 $ans\n${pretty.join()} = $ans';
    final lcdHint = _add06LcdHint(terms, ans);
    return MathProblem(
      question: question,
      answer: ans,
      explanation: DualPaneText.encode(
        left,
        '${moves.join('. ')}.\n$lcdHint',
      ),
      horizontalLayout: true,
      hint: '분모를 맞춘 뒤, +는 오른쪽 −는 왼쪽으로 이어 갑니다.',
    );
  }

  String _add06ShowTerm(
    int n,
    int d, {
    bool asDecimal = false,
    bool parenIfNeg = false,
  }) {
    late final String core;
    if (asDecimal && (d == 2 || d == 4 || d == 5 || d == 10 || d == 20 || d == 25 || d == 50 || d == 100)) {
      final v = n / d;
      core = v == v.roundToDouble()
          ? '${v.toInt()}'
          : v.toString();
    } else {
      core = reducedFraction(n, d);
    }
    if (parenIfNeg && n < 0) return '($core)';
    return core;
  }

  String _add06LcdHint(List<(int, int)> terms, String ans) {
    var lcd = 1;
    for (final t in terms) {
      lcd = lcm(lcd, t.$2.abs());
    }
    final parts = terms.map((t) {
      final n = t.$1 * (lcd ~/ t.$2.abs());
      return '$n/$lcd';
    }).join(' + ');
    return '분모 $lcd으로 맞추면 $parts = $ans 입니다. 유리수는 칸의 크기를 맞춰 이동하는 정수입니다.';
  }

  /// M-DIV-01: 괄호 2항 정수 나눗셈. 방향 먼저, 칸 수 나중.
  List<MathProblem> _generateDiv01(int count) {
    final rng = Random(levelIdSeed('M-DIV-01') ^ 0xd01);
    const pairs = <(int, int)>[
      (12, -4),
      (-18, 3),
      (-20, -5),
      (0, -7),
      (15, 5),
      (-24, -6),
      (8, -2),
      (-9, 3),
      (16, 4),
      (-12, -3),
      (10, -5),
      (-14, 7),
      (21, -7),
      (-16, -4),
      (18, 6),
      (-27, 9),
      (0, 5),
      (12, 3),
      (-8, -1),
      (9, -3),
    ];
    var pairI = 0;
    final concept = _div01ConceptBank()..shuffle(rng);
    var conceptI = 0;
    final buckets = <List<MathProblem> Function()>[
      () {
        final (a, b) = pairs[pairI % pairs.length];
        pairI++;
        return [_div01Compute(a, b)];
      },
      () {
        final p = concept[conceptI % concept.length];
        conceptI++;
        return [p];
      },
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      final made = buckets[i % buckets.length]();
      i++;
      for (final p in made) {
        if (seen.add(p.question)) out.add(p);
        if (out.length >= count) break;
      }
    }
    return out;
  }

  MathProblem _div01Compute(int a, int b) {
    final q = a ~/ b;
    final same = (a < 0) == (b < 0);
    final da = a.abs();
    final db = b.abs();
    final expr = '${_formatParen(a)} ÷ ${_formatParen(b)}';
    final left =
        '【적용공식】\n같은 부호 +, 다른 부호 −\n|$da| ÷ |$db|\n\n정답 $q\n$expr = $q';
    final String right;
    if (a == 0) {
      right = '0은 방향이 없습니다. 0을 어떤 0이 아닌 수로 나누어도 0입니다. 검산: $q × $b = $a.';
    } else if (same) {
      right =
          '부호가 같으므로 결과는 양수입니다. 칸 수 $da÷$db=${da ~/ db} → $q. '
          '검산: $q × $b = $a.';
    } else {
      right =
          '부호가 다르므로 결과는 음수입니다. 칸 수 $da÷$db=${da ~/ db}에 −를 붙여 $q. '
          '검산: $q × $b = $a.';
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$q',
      explanation: DualPaneText.encode(left, right),
      hint: '부호를 먼저 정하고, 절댓값만 나눕니다.',
      horizontalLayout: true,
    );
  }

  List<MathProblem> _div01ConceptBank() => [
        _add01FourChoice(
          stem: '부호가 다른 두 정수를 나누면 결과는?',
          correct: '음수',
          distractors: const ['양수', '항상 0', '나누는 수의 부호와 같다'],
          left: '【적용공식】\n다른 부호 → −\n\n정답 음수',
          right: '(+)÷(−)와 (−)÷(+)는 모두 음수입니다. 칸 수와 관계없이 부호가 다르면 결과가 뒤(−)입니다.',
        )!,
        _add01FourChoice(
          stem: '(-20) ÷ (-5)의 부호는?',
          correct: '양수',
          distractors: const ['음수', '0', '알 수 없다'],
          left: '【적용공식】\n같은 부호 → +\n\n정답 양수\n20÷5=4',
          right: '둘 다 음수이므로 같은 방향입니다. 칸 수 20÷5=4이고 부호는 양수입니다.',
        )!,
        _add01FourChoice(
          stem: '다음 중 나눌 수 없는 것은?',
          correct: '어떤 수를 0으로 나누기',
          distractors: const [
            '0을 0이 아닌 수로 나누기',
            '음수를 양수로 나누기',
            '음수를 음수로 나누기',
          ],
          left: '【적용공식】\n나누는 수 ≠ 0\n\n정답: 0으로 나누기 불가',
          right: '0÷7=0은 가능합니다. 7÷0처럼 나누는 수가 0이면 나눗셈을 정의하지 않습니다.',
        )!,
        _add01FourChoice(
          stem: '12 ÷ (-4) = -3 을 검산하는 곱셈은?',
          correct: '(-3) × (-4) = 12',
          distractors: const [
            '(-3) × 4 = 12',
            '3 × (-4) = 12',
            '12 × (-4) = -3',
          ],
          left: '【적용공식】\n몫 × 나누는 수 = 처음 수\n\n정답 (-3)×(-4)=12',
          right: '나눗셈 결과는 곱셈으로 검산합니다. −3에 −4를 곱하면 12가 되어 처음 수와 같습니다.',
        )!,
      ];

  /// M-DIV-02: 괄호 3~5항. 왼쪽부터 차례로, 각 단계 정수 몫.
  List<MathProblem> _generateDiv02(int count) {
    final rng = Random(levelIdSeed('M-DIV-02') ^ 0xd02);
    const curated = <List<int>>[
      [24, -6, 2],
      [-36, 6, -2],
      [-48, -4, -3],
      [-8, 1, 1],
      [5, -1, 1],
      [-7, -1, -1],
      [-72, -6, 3, -2],
      [96, -8, -3, 2],
      [0, -8, 7, -5],
      [-120, -5, 3, -2, 2],
      [-48, -6, 4, 2],
      [60, -5, 3, 4],
      [24, 6, 2],
      [-24, -6, -2],
      [18, -3, -2],
      [-90, 5, -3, 2],
      [12, -1, -1, 3],
      [0, 4, -2, 5],
      [-36, -3, 2, 2],
      [48, -4, 2, -3],
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(List<int> terms) {
      if (out.length >= count) return;
      final p = _div02Compute(terms);
      if (seen.add(p.question)) out.add(p);
    }

    for (final t in curated) {
      add(t);
      if (out.length >= count) return out;
    }
    var i = 0;
    while (out.length < count && i < count * 40) {
      final n = 3 + (i % 3);
      add(_div02RandomTerms(n, rng));
      i++;
    }
    return out;
  }

  List<int> _div02RandomTerms(int n, Random rng) {
    if (rng.nextInt(8) == 0) {
      return [
        0,
        for (var i = 1; i < n; i++) _div02Small(rng, allowOne: true, maxMag: 8),
      ];
    }
    final maxMag = n >= 5 ? 3 : (n == 4 ? 4 : 6);
    var acc = rng.nextBool() ? 1 : -1;
    if (rng.nextBool()) acc *= 1 + rng.nextInt(3);
    final rest = <int>[];
    for (var i = 0; i < n - 1; i++) {
      final d = _div02Small(rng, allowOne: rng.nextBool(), maxMag: maxMag);
      rest.add(d);
      acc *= d;
    }
    if (acc.abs() > 240 || acc == 0) {
      return n <= 3 ? [24, -6, 2] : (n == 4 ? [-72, -6, 3, -2] : [-120, -5, 3, -2, 2]);
    }
    return [acc, ...rest];
  }

  int _div02Small(Random rng, {required bool allowOne, required int maxMag}) {
    final mag = allowOne ? (1 + rng.nextInt(maxMag)) : (2 + rng.nextInt(maxMag - 1));
    return rng.nextBool() ? mag : -mag;
  }

  MathProblem _div02Compute(List<int> terms) {
    var acc = terms.first;
    final steps = <String>[];
    for (var i = 1; i < terms.length; i++) {
      final d = terms[i];
      assert(d != 0, 'M-DIV-02는 0으로 나누는 식을 만들지 않습니다.');
      final prev = acc;
      acc = acc ~/ d;
      steps.add('${_formatParen(prev)}÷${_formatParen(d)}=$acc');
    }
    final expr = terms.map(_formatParen).join('÷');
    final left =
        '【적용공식】\n왼쪽부터 두 항씩 나눈다\n같은 부호 +, 다른 부호 −\n\n정답 $acc\n$expr = $acc';
    final String right;
    if (terms.first == 0) {
      right =
          '0을 0이 아닌 수로 나누면 0입니다. ${steps.join(', ')}이므로 이후에도 결과는 계속 $acc입니다.';
    } else if (terms.skip(1).every((d) => d.abs() == 1)) {
      right = '÷1은 값이 그대로, ÷(−1)은 부호만 바뀝니다. ${steps.join(', ')}이므로 결과는 $acc입니다.';
    } else {
      right = '왼쪽부터 계산합니다. ${steps.join('이고, ')}이므로 결과는 $acc입니다.';
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$acc',
      explanation: DualPaneText.encode(left, right),
      hint: '왼쪽부터 한 단계씩. 부호를 매 단계 확인합니다.',
      horizontalLayout: true,
    );
  }

  /// M-DIV-03: 괄호 없는 정수 2항. 부호 먼저, 절댓값 나눗셈.
  List<MathProblem> _generateDiv03(int count) {
    final rng = Random(levelIdSeed('M-DIV-03') ^ 0xd03);
    const curated = <(int, int)>[
      (-4, 4),
      (18, -3),
      (-5, -5),
      (42, 7),
      (-9, 1),
      (7, -1),
      (-12, -1),
      (-15, 15),
      (-13, -13),
      (0, -6),
      (-72, 8),
      (56, -7),
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(int a, int b) {
      if (out.length >= count || b == 0) return;
      final p = _div03Compute(a, b);
      if (seen.add(p.question)) out.add(p);
    }

    for (final (a, b) in curated) {
      add(a, b);
      if (out.length >= count) return out;
    }
    var i = 0;
    while (out.length < count && i < count * 40) {
      final (a, b) = _div03Random(rng);
      add(a, b);
      i++;
    }
    return out;
  }

  (int, int) _div03Random(Random rng) {
    if (rng.nextInt(10) == 0) {
      return (0, _div03Divisor(rng, allowOne: true));
    }
    final flavor = rng.nextInt(8);
    final int d;
    final int q;
    if (flavor == 0) {
      d = rng.nextBool() ? 1 : -1;
      q = (1 + rng.nextInt(12)) * (rng.nextBool() ? 1 : -1);
    } else if (flavor == 1) {
      d = _div03Divisor(rng, allowOne: false);
      q = rng.nextBool() ? 1 : -1;
    } else if (flavor == 2) {
      d = _div03Divisor(rng, allowOne: false);
      final a = d.abs() * (rng.nextBool() ? 1 : -1);
      return (a, d);
    } else {
      d = _div03Divisor(rng, allowOne: rng.nextBool());
      q = (1 + rng.nextInt(flavor == 7 ? 12 : 10)) * (rng.nextBool() ? 1 : -1);
    }
    var a = q * d;
    if (a.abs() > 96) {
      a = (q.sign * (2 + rng.nextInt(8))) * d;
    }
    return (a, d);
  }

  int _div03Divisor(Random rng, {required bool allowOne}) {
    final mag = allowOne ? (1 + rng.nextInt(9)) : (2 + rng.nextInt(8));
    return rng.nextBool() ? mag : -mag;
  }

  String _div03Expr(int a, int b) => '${_div03Num(a)}÷${_div03Num(b)}';

  String _div03Num(int n) => n < 0 ? '−${n.abs()}' : '$n';

  MathProblem _div03Compute(int a, int b) {
    final q = a ~/ b;
    final same = (a < 0) == (b < 0);
    final da = a.abs();
    final db = b.abs();
    final expr = _div03Expr(a, b);
    final left =
        '【적용공식】\n같은 부호 +, 다른 부호 −\n|$da| ÷ |$db|\n\n정답 $q\n$expr = $q';
    final String right;
    if (a == 0) {
      right = '0을 0이 아닌 수로 나누면 결과는 0입니다.';
    } else if (db == 1 && b > 0) {
      right = '1로 나누면 원래 수의 값이 변하지 않으므로 결과는 $q입니다.';
    } else if (db == 1 && b < 0) {
      right =
          '−1로 나누면 절댓값은 그대로이고 부호가 반대로 바뀝니다. 따라서 결과는 $q입니다.';
    } else if (da == db) {
      right = same
          ? '두 수의 부호가 같으므로 결과는 양수이고 $da÷$db=1이므로 결과는 $q입니다.'
          : '두 수의 부호가 다르므로 결과는 음수이고 $da÷$db=1이므로 결과는 $q입니다.';
    } else if (same) {
      right = a > 0
          ? '두 수가 모두 양수이므로 결과도 양수입니다. $da÷$db=$q입니다.'
          : '두 수의 부호가 같으므로 결과는 양수입니다. $da÷$db=${da ~/ db}이므로 결과는 $q입니다.';
    } else {
      right =
          '두 수의 부호가 다르므로 결과는 음수입니다. $da÷$db=${da ~/ db}이므로 결과는 $q입니다.';
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$q',
      explanation: DualPaneText.encode(left, right),
      hint: '부호를 먼저 정하고, 절댓값만 나눕니다.',
      horizontalLayout: true,
    );
  }

  /// M-DIV-04: 괄호 없는 정수 3~5항. 왼쪽부터, 뒤 음수만 괄호.
  List<MathProblem> _generateDiv04(int count) {
    final rng = Random(levelIdSeed('M-DIV-04') ^ 0xd04);
    const curated = <List<int>>[
      [24, 6, 2],
      [24, -6, 2],
      [-36, 6, -2],
      [-48, -4, -3],
      [3, -1, -1],
      [6, 3, 1],
      [96, -8, -3, 2],
      [-72, 6, -3, -2],
      [0, -2, -4],
      [-120, -5, 3, -2, 2],
      [48, -6, -4, 2],
      [60, -5, 3, 4],
    ];
    final out = <MathProblem>[];
    final seen = <String>{};
    void add(List<int> terms) {
      if (out.length >= count) return;
      final p = _div04Compute(terms);
      if (seen.add(p.question)) out.add(p);
    }

    for (final t in curated) {
      add(t);
      if (out.length >= count) return out;
    }
    var i = 0;
    while (out.length < count && i < count * 40) {
      final n = 3 + (i % 3);
      add(_div02RandomTerms(n, rng));
      i++;
    }
    return out;
  }

  String _div04Expr(List<int> terms) {
    final buf = StringBuffer(_div03Num(terms.first));
    for (var i = 1; i < terms.length; i++) {
      final v = terms[i];
      buf.write(v < 0 ? '÷(${_div03Num(v)})' : '÷$v');
    }
    return buf.toString();
  }

  MathProblem _div04Compute(List<int> terms) {
    var acc = terms.first;
    final steps = <String>[];
    for (var i = 1; i < terms.length; i++) {
      final d = terms[i];
      assert(d != 0, 'M-DIV-04는 0으로 나누는 식을 만들지 않습니다.');
      final prev = acc;
      acc = acc ~/ d;
      steps.add('${_div04Expr([prev, d])}=$acc');
    }
    final expr = _div04Expr(terms);
    final left =
        '【적용공식】\n왼쪽부터 두 항씩 나눈다\n같은 부호 +, 다른 부호 −\n\n정답 $acc\n$expr = $acc';
    final String right;
    if (terms.first == 0) {
      right =
          '0을 0이 아닌 수로 나누면 0입니다. ${steps.join('이고, ')}이므로 결과는 $acc입니다.';
    } else if (terms.skip(1).every((d) => d.abs() == 1)) {
      right =
          '÷1은 값이 그대로, ÷(−1)은 부호만 바뀝니다. ${steps.join('이고, ')}이므로 결과는 $acc입니다.';
    } else {
      right = '왼쪽부터 계산하면 ${steps.join('이고, ')}이므로 결과는 $acc입니다.';
    }
    return MathProblem(
      question: '$expr = ',
      answer: '$acc',
      explanation: DualPaneText.encode(left, right),
      hint: '왼쪽부터 한 단계씩. 부호를 매 단계 확인합니다.',
      horizontalLayout: true,
    );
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
          explanation: _integerOpDual(op, [a, b], question.trim(), result),
          horizontalLayout: true,
          hint: op == _IntegerOp.sub
              ? '빼기는 반대 방향으로 이동합니다.'
              : op == _IntegerOp.mul
                  ? '방향 먼저, 칸 수 나중.'
                  : null,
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
      if (op == _IntegerOp.mul &&
          termCount == 5 &&
          (result <= -10000 || result >= 10000)) {
        continue;
      }

      problems.add(
        MathProblem(
          question: question,
          answer: '$result',
          explanation: _integerOpDual(op, values, question.trim(), result),
          horizontalLayout: true,
          hint: op == _IntegerOp.sub
              ? '각 − 를 +반대수로 바꾼 뒤 왼쪽부터.'
              : op == _IntegerOp.mul
                  ? '왼쪽부터 두 항씩. 음수 개수가 홀수면 −.'
                  : null,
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
          explanation: _integerOpDual(op, [a, b], '$question =', result),
          horizontalLayout: true,
          hint: op == _IntegerOp.sub
              ? '빼기는 반대 방향으로 이동합니다.'
              : op == _IntegerOp.mul
                  ? '방향 먼저, 칸 수 나중.'
                  : null,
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
          explanation: _integerOpDual(op, values, '$question =', result),
          horizontalLayout: true,
          hint: op == _IntegerOp.sub
              ? '각 − 를 +반대수로 바꾼 뒤 왼쪽부터.'
              : op == _IntegerOp.mul
                  ? '왼쪽부터 두 항씩. 음수 개수가 홀수면 −.'
                  : null,
        ),
      );
    }
    return problems;
  }

  String _integerOpDual(
    _IntegerOp op,
    List<int> values,
    String expr,
    int result,
  ) {
    final left = '정답 $result\n$expr $result';
    if (op == _IntegerOp.sub) {
      if (values.length == 2) {
        final a = values[0];
        final b = values[1];
        final flip = -b;
        final dir = flip >= 0 ? '오른쪽' : '왼쪽';
        return DualPaneText.encode(
          left,
          '뺄셈은 반대 방향 이동입니다. ${_formatParen(a)} − ${_formatParen(b)} = ${_formatParen(a)} + ($flip).\n'
          '${_formatParen(a)}에서 $dir ${flip.abs()}칸 → $result.',
        );
      }
      final steps = <String>[];
      var acc = values.first;
      for (var i = 1; i < values.length; i++) {
        final b = values[i];
        final next = acc - b;
        final flip = -b;
        final dir = flip >= 0 ? '오른쪽' : '왼쪽';
        steps.add(
          '${_formatParen(acc)} − ${_formatParen(b)} → $dir ${flip.abs()}칸 → $next',
        );
        acc = next;
      }
      return DualPaneText.encode(
        left,
        '각 − 를 +반대수로 바꾼 뒤 왼쪽부터 이동합니다.\n${steps.join('\n')}',
      );
    }
    if (op == _IntegerOp.mul) {
      if (values.contains(0)) {
        return DualPaneText.encode(left, '0이 하나라도 있으면 곱은 0입니다.');
      }
      if (values.length == 2) {
        final a = values[0];
        final b = values[1];
        final same = (a < 0) == (b < 0);
        return DualPaneText.encode(
          left,
          '곱셈은 방향 먼저, 칸 수 나중입니다. 부호가 ${same ? '같으면 +' : '다르면 −'}입니다.\n'
          '칸 수 ${a.abs()}×${b.abs()}=${a.abs() * b.abs()} → $result.',
        );
      }
      final steps = <String>[];
      var acc = values.first;
      for (var i = 1; i < values.length; i++) {
        final next = acc * values[i];
        steps.add('${_formatParen(acc)} × ${_formatParen(values[i])} = $next');
        acc = next;
      }
      final neg = values.where((v) => v < 0).length;
      final signTalk = neg % 2 == 0 ? '음수가 짝수 개라 결과는 +' : '음수가 홀수 개라 결과는 −';
      return DualPaneText.encode(
        left,
        '왼쪽부터 두 항씩 곱합니다. $signTalk.\n${steps.join('\n')}',
      );
    }
    return DualPaneText.encode(left, '$expr $result');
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

  (int, int) _redPair(int n, int d) {
    if (n == 0) return (0, 1);
    final g = gcd(n.abs(), d.abs());
    n ~/= g;
    d ~/= g;
    if (d < 0) {
      n = -n;
      d = -d;
    }
    return (n, d);
  }

  String _pairStr((int, int) p) => reducedFraction(p.$1, p.$2);

  String _joinSignedFracs(List<(int, int)> terms) {
    final buf = StringBuffer(_add06ShowTerm(terms[0].$1, terms[0].$2));
    for (var i = 1; i < terms.length; i++) {
      final n = terms[i].$1;
      final d = terms[i].$2;
      if (n >= 0) {
        buf.write(' + ${_add06ShowTerm(n, d)}');
      } else {
        buf.write(' − ${_add06ShowTerm(-n, d)}');
      }
    }
    return buf.toString();
  }

  MathProblem? _subFromFracs(List<(int, int)> terms) {
    if (terms.length < 2) return null;
    var accN = 0;
    var accD = 1;
    final moves = <String>[];
    for (var i = 0; i < terms.length; i++) {
      final t = _redPair(terms[i].$1, terms[i].$2);
      if (i == 0) {
        accN = t.$1;
        accD = t.$2;
        moves.add('출발 ${_pairStr(t)}');
      } else {
        final prev = reducedFraction(accN, accD);
        accN = accN * t.$2 + t.$1 * accD;
        accD = accD * t.$2;
        final g2 = gcd(accN.abs(), accD);
        accN ~/= g2;
        accD ~/= g2;
        final here = reducedFraction(accN, accD);
        final dist = _add06ShowTerm(t.$1.abs(), t.$2);
        if (t.$1 >= 0) {
          moves.add('$prev에서 오른쪽 $dist → $here');
        } else {
          moves.add('$prev에서 왼쪽 $dist → $here');
        }
      }
    }
    final expr = _joinSignedFracs(terms);
    final ans = reducedFraction(accN, accD);
    return MathProblem(
      question: '$expr = ',
      answer: ans,
      explanation: DualPaneText.encode(
        '정답 $ans\n$expr = $ans',
        '뺄셈은 +반대수입니다. ${moves.join('. ')}.\n'
        '분모를 맞춘 뒤 왼쪽·오른쪽으로 이동합니다.',
      ),
      horizontalLayout: true,
      hint: '− 를 +반대수로 바꾼 뒤 통분합니다.',
    );
  }

  List<(int, int)> _randomSignedFracs(int n, {bool sameDen = false}) {
    final dens = sameDen
        ? List.filled(n, [2, 3, 4, 5, 6, 8][_random.nextInt(6)])
        : List.generate(n, (_) => [2, 3, 4, 5, 6, 8, 10][_random.nextInt(7)]);
    final terms = <(int, int)>[];
    for (var i = 0; i < n; i++) {
      final d = dens[i];
      var num = 1 + _random.nextInt(d - 1);
      if (i == 0) {
        if (_random.nextBool()) num = -num;
      } else {
        num = -num;
      }
      terms.add((num, d));
    }
    if (n >= 2 && terms.skip(1).every((t) => t.$1 < 0) && _random.nextBool()) {
      terms[1] = (-terms[1].$1, terms[1].$2);
    }
    return terms;
  }

  List<MathProblem> _generateSub05(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      i++;
      final p = _subFromFracs(_randomSignedFracs(2, sameDen: i.isEven));
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  List<MathProblem> _generateSub06(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      i++;
      final n = i.isEven ? 3 : 4;
      final p = _subFromFracs(_randomSignedFracs(n));
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _mulFromFracs(List<(int, int)> terms) {
    if (terms.length < 2) return null;
    var n = 1;
    var d = 1;
    final shown = <String>[];
    for (final t in terms) {
      final p = _redPair(t.$1, t.$2);
      n *= p.$1;
      d *= p.$2;
      shown.add(p.$1 < 0 ? '(${_pairStr(p)})' : _pairStr(p));
    }
    final ansP = _redPair(n, d);
    final ans = _pairStr(ansP);
    final expr = shown.join(' × ');
    final neg = terms.where((t) => t.$1 < 0).length;
    return MathProblem(
      question: '$expr = ',
      answer: ans,
      explanation: DualPaneText.encode(
        '정답 $ans\n$expr = $ans',
        '분자끼리 곱, 분모끼리 곱한 뒤 약분합니다. '
        '음수가 ${neg}개이므로 결과는 ${neg % 2 == 0 ? '+' : '−'}입니다.',
      ),
      horizontalLayout: true,
      hint: '곱셈은 통분이 필요 없습니다. 약분은 틈날 때.',
    );
  }

  List<(int, int)> _randomMulFracs(int n) {
    const dens = [2, 3, 4, 5, 6, 8, 9, 10];
    return List.generate(n, (i) {
      final d = dens[_random.nextInt(dens.length)];
      var num = 1 + _random.nextInt(d - 1);
      if (i > 0 && _random.nextBool()) num = -num;
      return (num, d);
    });
  }

  List<MathProblem> _generateMul05(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      i++;
      final p = _mulFromFracs(_randomMulFracs(2));
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  List<MathProblem> _generateMul06(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 40) {
      i++;
      final p = _mulFromFracs(_randomMulFracs(i.isEven ? 3 : 4));
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  MathProblem? _fourChoiceMath({
    required String stem,
    required String correct,
    required List<String> distractors,
    required String left,
    required String right,
    String? hint,
  }) {
    final seen = <String>{correct};
    final wrongs = <String>[];
    for (final d in distractors) {
      if (!seen.add(d)) continue;
      wrongs.add(d);
      if (wrongs.length >= 3) break;
    }
    if (wrongs.length < 3) return null;
    final opts = [correct, ...wrongs.take(3)];
    opts.shuffle(Random(stem.hashCode ^ correct.hashCode));
    final idx = opts.indexOf(correct) + 1;
    final buf = StringBuffer('$stem\n(답: 번호 1~4)\n');
    for (var i = 0; i < 4; i++) {
      buf.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString().trimRight(),
      answer: '$idx',
      explanation: DualPaneText.encode(left, right),
      horizontalLayout: true,
      multipleChoiceGridLayout: true,
      hint: hint,
    );
  }

  List<String> _fracDistractors((int, int) correct, List<(int, int)> alts) {
    final c = _pairStr(correct);
    final out = <String>[];
    for (final a in alts) {
      final s = _pairStr(a);
      if (s != c && !out.contains(s)) out.add(s);
    }
    return out;
  }

  MathProblem? _divFromFracs(List<(int, int)> terms) {
    if (terms.length < 2) return null;
    if (terms.any((t) => t.$1 == 0 && t != terms.first)) return null;
    var acc = _redPair(terms[0].$1, terms[0].$2);
    final shown = <String>[];
    final steps = <String>[];
    shown.add(terms[0].$1 < 0 ? '(${_pairStr(acc)})' : _pairStr(acc));
    for (var i = 1; i < terms.length; i++) {
      final t = _redPair(terms[i].$1, terms[i].$2);
      if (t.$1 == 0) return null;
      shown.add(t.$1 < 0 ? '(${_pairStr(t)})' : _pairStr(t));
      final next = _redPair(acc.$1 * t.$2, acc.$2 * t.$1);
      steps.add(
        '${_pairStr(acc)} ÷ ${_pairStr(t)} = ${_pairStr(acc)} × ${_pairStr((t.$2, t.$1))} = ${_pairStr(next)}',
      );
      acc = next;
    }
    final expr = '${shown.join(' ÷ ')} =';
    final correct = _pairStr(acc);
    final last = _redPair(terms.last.$1, terms.last.$2);
    final first = _redPair(terms[0].$1, terms[0].$2);
    final mulWrong = _redPair(first.$1 * last.$1, first.$2 * last.$2);
    final noInvert = _redPair(first.$1 * last.$2, first.$2 * last.$1);
    final recFirst = _redPair(first.$2, first.$1);
    final extra = _redPair(acc.$1, acc.$2 + 1);
    return _fourChoiceMath(
      stem: expr,
      correct: correct,
      distractors: _fracDistractors(acc, [
        mulWrong,
        noInvert,
        recFirst,
        extra,
        (acc.$2, acc.$1),
        (-acc.$1, acc.$2),
      ]),
      left: '정답 $correct\n$expr $correct',
      right: '나눗셈은 나누는 수의 역수를 곱합니다.\n${steps.join('\n')}',
      hint: '÷ → ×역수, 그다음 약분.',
    );
  }

  List<(int, int)> _randomDivFracs(int n) {
    const dens = [2, 3, 4, 5, 6, 8, 9];
    return List.generate(n, (i) {
      final d = dens[_random.nextInt(dens.length)];
      var num = 1 + _random.nextInt(d - 1);
      if (i > 0 && _random.nextBool()) num = -num;
      return (num, d);
    });
  }

  List<MathProblem> _generateDiv05(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 50) {
      i++;
      final p = _divFromFracs(_randomDivFracs(2));
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  List<MathProblem> _generateDiv06(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    var i = 0;
    while (out.length < count && i < count * 50) {
      i++;
      final p = _divFromFracs(_randomDivFracs(i.isEven ? 3 : 4));
      if (p == null || !seen.add(p.question)) continue;
      out.add(p);
    }
    return out;
  }

  // ===== 무리수 연산 (간단화·객관식). 근호 안 완전제곱 금지, 나눗셈은 MC =====

  static const _sqFree = [2, 3, 5, 6, 7, 10, 11, 13, 14, 15];

  String _sqrt(int n) => '√$n';

  (int, int) _simpRad(int c, int n) {
    var rad = n;
    var coeff = c;
    var p = 2;
    while (p * p <= rad) {
      while (rad % (p * p) == 0) {
        rad ~/= p * p;
        coeff *= p;
      }
      p++;
    }
    return (coeff, rad);
  }

  String _radStr(int c, int n) {
    final s = _simpRad(c, n);
    final coeff = s.$1;
    final rad = s.$2;
    if (rad == 1) return '$coeff';
    if (coeff == 1) return '√$rad';
    if (coeff == -1) return '−√$rad';
    if (coeff < 0) return '−${-coeff}√$rad';
    return '$coeff√$rad';
  }

  int _pickSqFree({int? avoid}) {
    final pool = [for (final r in _sqFree) if (r != avoid) r];
    return pool[_random.nextInt(pool.length)];
  }

  List<MathProblem> _generateLikeRadicalAdd(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r = _pickSqFree();
      final c1 = 1 + _random.nextInt(5);
      final c2 = 1 + _random.nextInt(5);
      final expr = '${_radStr(c1, r)} + ${_radStr(c2, r)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(c1 + c2, r);
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '같은 근호끼리만 계수를 더합니다. $c1+$c2=${c1 + c2}이므로 $ans.',
          ),
          horizontalLayout: true,
          hint: '같은 √만 계수끼리 더합니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateSquareFactorAdd(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r = _pickSqFree();
      final k1 = 2 + _random.nextInt(4);
      final k2 = 2 + _random.nextInt(4);
      final n1 = k1 * k1 * r;
      final n2 = k2 * k2 * r;
      final expr = '${_sqrt(n1)} + ${_sqrt(n2)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(k1 + k2, r);
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '√$n1=${_radStr(k1, r)}, √$n2=${_radStr(k2, r)}. 같은 근호라 계수 $k1+$k2 → $ans.',
          ),
          horizontalLayout: true,
          hint: '완전제곱수를 근호 밖으로 뺀 뒤 동류끼리.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateMultipleIrrationalAdd(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r1 = _pickSqFree();
      final r2 = _pickSqFree(avoid: r1);
      final c1 = 1 + _random.nextInt(3);
      final c2 = 1 + _random.nextInt(3);
      final c3 = 1 + _random.nextInt(2);
      final expr =
          '${_radStr(c1, r1)} + ${_radStr(c2, r2)} + ${_radStr(c3, r1)} =';
      if (!used.add(expr)) continue;
      final ans = '${_radStr(c1 + c3, r1)} + ${_radStr(c2, r2)}';
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '√$r1끼리 계수 $c1+$c3=${c1 + c3}, √$r2는 그대로 ${_radStr(c2, r2)}.',
          ),
          horizontalLayout: true,
          hint: '같은 근호만 모읍니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateRationalIrrationalMixAdd(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rat1 = 1 + _random.nextInt(5);
      final rat2 = 1 + _random.nextInt(3);
      final r = _pickSqFree();
      final c = 1 + _random.nextInt(4);
      final totalRat = rat1 + rat2;
      final rad = _radStr(c, r);
      final expr = '$rat1 + $rad + $rat2 =';
      if (!used.add(expr)) continue;
      final correct = '$totalRat + $rad';
      final p = _fourChoiceMath(
        stem: expr,
        correct: correct,
        distractors: [
          '${totalRat + 1} + $rad',
          '$totalRat + ${_radStr(c + 1, r)}',
          '$totalRat + $c',
          '$rat1 + $rad',
        ],
        left: '정답 $correct\n$expr $correct',
        right: '유리수끼리 $rat1+$rat2=$totalRat, 무리수는 $rad 그대로. 합치면 $correct.',
        hint: '유리수와 근호는 따로 모읍니다.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateLikeRadicalSub(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r = _pickSqFree();
      final c1 = 3 + _random.nextInt(5);
      final c2 = 1 + _random.nextInt(c1 - 1);
      final expr = '${_radStr(c1, r)} − ${_radStr(c2, r)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(c1 - c2, r);
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '같은 근호끼리 계수를 뺍니다. $c1−$c2=${c1 - c2}이므로 $ans.',
          ),
          horizontalLayout: true,
          hint: '같은 √만 계수끼리 뺍니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateSquareFactorSub(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r = _pickSqFree();
      final k1 = 3 + _random.nextInt(3);
      final k2 = 1 + _random.nextInt(k1 - 1);
      final n1 = k1 * k1 * r;
      final n2 = k2 * k2 * r;
      final expr = '${_sqrt(n1)} − ${_sqrt(n2)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(k1 - k2, r);
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '√$n1=${_radStr(k1, r)}, √$n2=${_radStr(k2, r)}. 계수 $k1−$k2 → $ans.',
          ),
          horizontalLayout: true,
          hint: '완전제곱수를 뺀 뒤 동류끼리 뺍니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateMultipleIrrationalSub(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r1 = _pickSqFree();
      final r2 = _pickSqFree(avoid: r1);
      final c1 = 3 + _random.nextInt(3);
      final c2 = 1 + _random.nextInt(2);
      final expr = '${_radStr(c1, r1)} − ${_radStr(c2, r2)} =';
      if (!used.add(expr)) continue;
      final ans = '${_radStr(c1, r1)} − ${_radStr(c2, r2)}';
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '근호가 다르면 계수끼리 빼지 않습니다. $ans 가 끝입니다.',
          ),
          horizontalLayout: true,
          hint: '다른 √는 그대로 둡니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateRationalIrrationalMixSub(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rat1 = 4 + _random.nextInt(4);
      final rat2 = 1 + _random.nextInt(3);
      final r = _pickSqFree();
      final c = 2 + _random.nextInt(3);
      final totalRat = rat1 - rat2;
      final rad = _radStr(c, r);
      final expr = '$rat1 − $rad − $rat2 =';
      if (!used.add(expr)) continue;
      final correct = '$totalRat − $rad';
      final p = _fourChoiceMath(
        stem: expr,
        correct: correct,
        distractors: [
          '${totalRat + 1} − $rad',
          '$totalRat − ${_radStr(c + 1, r)}',
          '$totalRat − $c',
          '$rat1 − $rad',
        ],
        left: '정답 $correct\n$expr $correct',
        right: '유리수끼리 $rat1−$rat2=$totalRat, 무리수는 $rad 그대로.',
        hint: '유리수와 근호는 따로 모읍니다.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  // Mul
  List<MathProblem> _generateLikeRadicalMul(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r = _pickSqFree();
      final c1 = 1 + _random.nextInt(4);
      final c2 = 1 + _random.nextInt(4);
      final expr = '${_radStr(c1, r)} × ${_radStr(c2, r)} =';
      if (!used.add(expr)) continue;
      final ans = '${c1 * c2 * r}';
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: ans,
          explanation: DualPaneText.encode(
            '정답 $ans\n$expr $ans',
            '같은 근호를 곱하면 근호 안이 됩니다. $c1×$c2×$r=$ans.',
          ),
          horizontalLayout: true,
          hint: '√a × √a = a. 계수는 따로 곱합니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateCoeffRadicalMul(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final r1 = _pickSqFree();
      final r2 = _pickSqFree(avoid: r1);
      final c1 = 2 + _random.nextInt(3);
      final c2 = 2 + _random.nextInt(3);
      final expr = '${_radStr(c1, r1)} × ${_radStr(c2, r2)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(c1 * c2, r1 * r2);
      final p = _fourChoiceMath(
        stem: expr,
        correct: ans,
        distractors: [
          _radStr(c1 * c2, r1 + r2),
          _radStr(c1 + c2, r1 * r2),
          '${c1 * c2}',
          _radStr(c1 * c2, r1),
        ],
        left: '정답 $ans\n$expr $ans',
        right: '계수는 $c1×$c2=${c1 * c2}, 근호는 √($r1×$r2)=${_radStr(1, r1 * r2)}. 곱하면 $ans.',
        hint: '계수끼리, 근호 안끼리 곱한 뒤 간단화.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateMultipleIrrationalMul(int count) {
    const bank = <(String, String, String)>[
      ('√2 × √8', '4', '√2×√8=√16=4'),
      ('√3 × √12', '6', '√3×√12=√36=6'),
      ('√2 × √3 × √6', '6', '√2×√3×√6=√36=6'),
      ('√5 × √5', '5', '√5×√5=5'),
      ('√2 × √18', '6', '√2×√18=√36=6'),
      ('√8 × √2', '4', '√8×√2=√16=4'),
      ('√6 × √6', '6', '√6×√6=6'),
      ('√3 × √27', '9', '√3×√27=√81=9'),
      ('2√3 × √3', '6', '2√3×√3=2×3=6'),
      ('√2 × √32', '8', '√2×√32=√64=8'),
      ('√7 × √7', '7', '√7×√7=7'),
      ('√2 × √50', '10', '√2×√50=√100=10'),
    ];
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final item = bank[_random.nextInt(bank.length)];
      final expr = '${item.$1} =';
      if (!used.add(expr)) continue;
      problems.add(
        MathProblem(
          question: '$expr ',
          answer: item.$2,
          explanation: DualPaneText.encode(
            '정답 ${item.$2}\n$expr ${item.$2}',
            item.$3,
          ),
          horizontalLayout: true,
          hint: '근호 안을 곱한 뒤 제곱수를 꺼냅니다.',
        ),
      );
    }
    return problems;
  }

  List<MathProblem> _generateRationalIrrationalMixMul(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rat = 2 + _random.nextInt(4);
      final c = 2 + _random.nextInt(3);
      final r = _pickSqFree();
      final expr = '$rat × ${_radStr(c, r)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(rat * c, r);
      final p = _fourChoiceMath(
        stem: expr,
        correct: ans,
        distractors: [
          _radStr(rat + c, r),
          '${rat * c}',
          _radStr(rat, r),
          _radStr(c, r * rat),
        ],
        left: '정답 $ans\n$expr $ans',
        right: '유리수는 계수에 곱합니다. $rat×$c=${rat * c}이므로 $ans.',
        hint: '유리수 × a√k = (유리수·a)√k.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateLikeRadicalDiv(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final r = _pickSqFree();
      final c2 = 2 + _random.nextInt(5);
      final c1 = c2 + 1 + _random.nextInt(6);
      final expr = '${_radStr(c1, r)} ÷ ${_radStr(c2, r)} =';
      if (!used.add(expr)) continue;
      final ansP = _redPair(c1, c2);
      final ans = _pairStr(ansP);
      final p = _fourChoiceMath(
        stem: expr,
        correct: ans,
        distractors: [
          '${c1 ~/ c2}',
          _radStr(c1 ~/ c2, r),
          _pairStr((c2, c1)),
          _radStr(1, r),
        ],
        left: '정답 $ans\n$expr $ans',
        right: '같은 근호는 약분되어 사라집니다. 계수 $c1÷$c2=$ans.',
        hint: 'a√k ÷ b√k = a/b.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateSquareFactorDiv(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final r = _pickSqFree();
      final k1 = 3 + _random.nextInt(4);
      final k2 = 1 + _random.nextInt(k1 - 1);
      final n1 = k1 * k1 * r;
      final n2 = k2 * k2 * r;
      final expr = '${_sqrt(n1)} ÷ ${_sqrt(n2)} =';
      if (!used.add(expr)) continue;
      final ans = _pairStr(_redPair(k1, k2));
      final p = _fourChoiceMath(
        stem: expr,
        correct: ans,
        distractors: [
          _radStr(k1 ~/ k2, r),
          '$k1',
          _pairStr(_redPair(k2, k1)),
          _radStr(1, r),
        ],
        left: '정답 $ans\n$expr $ans',
        right: '√$n1=${_radStr(k1, r)}, √$n2=${_radStr(k2, r)}. 같은 근호가 약분되어 $k1÷$k2=$ans.',
        hint: '간단화한 뒤 같은 √는 지웁니다.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateMultipleIrrationalDiv(int count) {
    const bank = <(String, String, String)>[
      ('√12 ÷ √3', '2', '√12÷√3=√4=2'),
      ('√18 ÷ √2', '3', '√18÷√2=√9=3'),
      ('√50 ÷ √2', '5', '√50÷√2=√25=5'),
      ('√8 ÷ √2', '2', '√8÷√2=√4=2'),
      ('√27 ÷ √3', '3', '√27÷√3=√9=3'),
      ('√32 ÷ √2', '4', '√32÷√2=√16=4'),
      ('√48 ÷ √3', '4', '√48÷√3=√16=4'),
      ('√75 ÷ √3', '5', '√75÷√3=√25=5'),
      ('√20 ÷ √5', '2', '√20÷√5=√4=2'),
      ('√45 ÷ √5', '3', '√45÷√5=√9=3'),
      ('√28 ÷ √7', '2', '√28÷√7=√4=2'),
      ('√72 ÷ √2', '6', '√72÷√2=√36=6'),
    ];
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final item = bank[_random.nextInt(bank.length)];
      final expr = '${item.$1} =';
      if (!used.add(expr)) continue;
      final p = _fourChoiceMath(
        stem: expr,
        correct: item.$2,
        distractors: [
          '${int.parse(item.$2) + 1}',
          _sqrt(int.parse(item.$2)),
          '${int.parse(item.$2) * 2}',
          '1',
        ],
        left: '정답 ${item.$2}\n$expr ${item.$2}',
        right: item.$3,
        hint: '√a ÷ √b = √(a/b). 제곱수면 꺼냅니다.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateRationalIrrationalMixDiv(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final r = _pickSqFree();
      final c = 1 + _random.nextInt(3);
      final k = 2 + _random.nextInt(4);
      final rat = k * c * r;
      final expr = '$rat ÷ ${_radStr(c, r)} =';
      if (!used.add(expr)) continue;
      final ans = _radStr(k, r);
      final p = _fourChoiceMath(
        stem: expr,
        correct: ans,
        distractors: [
          '${rat ~/ c}',
          _radStr(rat ~/ c, r),
          '$k',
          _radStr(k * r, r),
        ],
        left: '정답 $ans\n$expr $ans',
        right: '분모의 근호를 없애려면 켤레 √$r 를 곱합니다.\n'
            '$rat ÷ ${_radStr(c, r)} = $rat√$r / ($c·$r) = ${_radStr(k, r)}.',
        hint: '분모·분자에 같은 근호를 곱해 유리화합니다.',
      );
      if (p == null) continue;
      problems.add(p);
    }
    return problems;
  }

  List<MathProblem> _generateIrrationalAddMix(int count) {
    final p1 = _generateSquareFactorAdd( (count ~/ 2).clamp(1, count) );
    final p2 = _generateMultipleIrrationalAdd( (count - p1.length).clamp(1, count) );
    return p1 + p2;
  }
  List<MathProblem> _generateIrrationalSubMix(int count) {
    final p1 = _generateSquareFactorSub( (count ~/ 2).clamp(1, count) );
    final p2 = _generateMultipleIrrationalSub( (count - p1.length).clamp(1, count) );
    return p1 + p2;
  }
  List<MathProblem> _generateIrrationalMulMix(int count) {
    final p1 = _generateCoeffRadicalMul( (count ~/ 2).clamp(1, count) );
    final p2 = _generateMultipleIrrationalMul( (count - p1.length).clamp(1, count) );
    return p1 + p2;
  }
  List<MathProblem> _generateIrrationalDivMix(int count) {
    final p1 = _generateSquareFactorDiv( (count ~/ 2).clamp(1, count) );
    final p2 = _generateMultipleIrrationalDiv( (count - p1.length).clamp(1, count) );
    return p1 + p2;
  }

  // ============================================================
  // M-MONO / M-POLY parametric generators (중등 수와 연산 expressionCalculation)
  // - 기존 M-MONO-*.json / M-POLY-*.json bank (repetitive 50 MC, 짧은 expl) 를 대체하기 위한 코드.
  // - 기존 내용 변경: assets/questions/middle/M-MONO-01~08.json, M-POLY-01~08.json 삭제 예정 (parametric 강제, 과거 EXP-01~05 삭제와 동일 패턴).
  // - 명칭: m-mono-01 대신 levels 파일/widget titleKo ('문자의 곱셈' 등) 기반 직관적 메서드명 사용 (사용자 선호).
  // - MC 4지선다 (문자 입력 피함, choice panel), horizontal, while unique + seed, rich "왜" expl (단계 설명).
  // - 50+ variants 목표 (사용자 요청: M-MONO-02/03 특히 단항식 곱셈 전체 개수 확대 + 계수/차수 질문 다양화: 차수합, x차수, y차수 위주). distractors 는 흔한 오류(계수합, 지수곱/합 착각, concat 등).
  // ============================================================

  String _sup(int e) {
    const m = {'0':'⁰','1':'¹','2':'²','3':'³','4':'⁴','5':'⁵','6':'⁶','7':'⁷','8':'⁸','9':'⁹'};
    return '$e'.split('').map((d)=> m[d] ?? d).join();
  }

  String _mn(int v) => v < 0 ? '−${-v}' : '$v';

  /// 계수 1 생략 항: 1·x → x, −1·x → −x, 3·x → 3x
  String _termText(int coef, String part) {
    if (coef == 1) return part;
    if (coef == -1) return '−$part';
    return '${_mn(coef)}$part';
  }

  /// 단항식 문자열: 계수 · x 지수 · y 지수 (지수 0은 생략, 1은 위첨자 없이).
  String _monoText(int c, int ex, int ey) {
    final vars = StringBuffer();
    if (ex > 0) vars.write(ex == 1 ? 'x' : 'x${_sup(ex)}');
    if (ey > 0) vars.write(ey == 1 ? 'y' : 'y${_sup(ey)}');
    if (vars.isEmpty) return _mn(c);
    return _termText(c, vars.toString());
  }

  /// 보기 중복 판정용: 공백 제거, 하이픈을 마이너스(−)로 통일.
  String _normOpt(String s) =>
      s.replaceAll(RegExp(r'\s+'), '').replaceAll('-', '−');

  /// 1x → x, x¹ → x
  String _cleanMonoText(String s) => _stripUnitCoeffX(s).replaceAll(')¹', ')').replaceAllMapped(
        RegExp(r'([xy])¹(?![⁰¹²³⁴⁵⁶⁷⁸⁹])'),
        (m) => m.group(1)!,
      );

  /// 정답에서 실제로 있을 법한 오답(부호·지수·숫자 한 곳만 틀린 꼴)을 만든다.
  List<String> _plausibleWrongCandidates(String correct) {
    final t = correct.trim();
    final out = <String>[];
    final asInt = int.tryParse(t.replaceAll('−', '-'));
    if (asInt != null) {
      for (final d in const [1, -1, 2, -2, 3, -3, 10, -10]) {
        out.add(_mn(asInt + d));
      }
      out.add(_mn(-asInt));
      out.add(_mn(asInt * 2));
      return out;
    }
    for (final sign in const [' + ', ' − ']) {
      final other = sign == ' + ' ? ' − ' : ' + ';
      var from = 0;
      while (true) {
        final i = t.indexOf(sign, from);
        if (i < 0) break;
        out.add(t.replaceRange(i, i + sign.length, other));
        from = i + sign.length;
      }
    }
    const sup = '⁰¹²³⁴⁵⁶⁷⁸⁹';
    for (var i = 0; i < t.length; i++) {
      final e = sup.indexOf(t[i]);
      if (e < 0) continue;
      for (final d in const [1, -1]) {
        final ne = e + d;
        if (ne < 1 || ne > 9) continue;
        out.add(t.replaceRange(i, i + 1, sup[ne]));
      }
    }
    for (final d in const [1, -1, 2, -2]) {
      for (final m in RegExp(r'\d+').allMatches(t)) {
        final v = int.parse(m.group(0)!) + d;
        if (v < 1) continue;
        out.add(t.replaceRange(m.start, m.end, '$v'));
      }
    }
    if (!t.startsWith('(')) out.add(t.startsWith('−') ? t.substring(1) : '−$t');
    out.shuffle(Random(t.hashCode));
    out.addAll(['$t + 1', '$t − 1', '$t + 2']);
    return out;
  }

  MathProblem _makeMonoPolyMc({
    required String stem,
    required String correct,
    required List<String> wrongsIn,
    required String reason,
    required String levelIdForSeed,
    required int idx,
    String? formula,
  }) {
    // 1x → x 등 계수 1 표기 통일 (보기·해설 포함)
    final c = _cleanMonoText(correct).trim();
    final keys = <String>{_normOpt(c)};
    final ws = <String>[];
    void tryAdd(String raw) {
      if (ws.length >= 3) return;
      final sw = _cleanMonoText(raw).trim();
      if (sw.isEmpty) return; // 빈 보기 금지
      if (keys.add(_normOpt(sw))) ws.add(sw);
    }

    for (final w in wrongsIn) {
      tryAdd(w);
    }
    // 오답이 모자라면 정답을 한 곳만 틀리게 바꾼 보기로 채운다 (자리표시자 금지).
    if (ws.length < 3) {
      for (final w in _plausibleWrongCandidates(c)) {
        tryAdd(w);
      }
    }
    final st = _cleanMonoText(stem);
    final rs = _cleanMonoText(reason);
    final q = '$st\n1. $c\n2. ${ws[0]}\n3. ${ws[1]}\n4. ${ws[2]}';
    return MathProblem(
      question: q,
      answer: '1',
      explanation: formula == null
          ? '정답: $c\n$rs'
          : HighGeometryExplanation.build(
              formula: formula,
              steps: [rs],
              solutionSteps: '$rs\n정답: $c',
            ),
      horizontalLayout: true,
    );
  }

  // M-MONO-01 '문자의 곱셈' (a b 등 변수)
  List<MathProblem> _generateMonomialCharacterMultiplication(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-01');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final c1 = 1 + rng.nextInt(6);
      final c2 = 1 + rng.nextInt(6);
      final v1 = ['a','b','x','y'][rng.nextInt(4)];
      final v2 = (v1 == 'a' || v1 == 'x') ? (v1=='a'?'b':'y') : (v1=='b'?'a':'x');
      final correct = '${c1*c2}$v1$v2';
      final stem = '${c1}$v1 × ${c2}$v2를 간단히 하면?';
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: ['${c1+c2}$v1$v2', '$c1$v1+$c2$v2', '${c1*c2}$v1+$v2'],
        reason: '계수는 곱($c1×$c2), 다른 문자는 그대로 붙여 $correct. (동류항 아님)',
        levelIdForSeed: 'M-MONO-01',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-02 '단항식의 계수·차수'
  // 사용자 요청: 질문 다양화 (차수의 합, x의 차수, y의 차수 등), 50개 이상 생성 가능하게 범위 확대
  List<MathProblem> _generateMonomialCoefficientDegree(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-02');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      // 확장된 범위: 계수 -9~9 (0 제외), 지수 0~5 , x/y 모두 지원, pure x or y 가능
      int coef = rng.nextInt(9) + 1;
      if (rng.nextBool()) coef = -coef;
      final ex = rng.nextInt(6); // 0~5
      final ey = rng.nextInt(6);
      final deg = ex + ey;
      final xpart = ex > 0 ? 'x${_sup(ex)}' : '';
      final ypart = ey > 0 ? 'y${_sup(ey)}' : '';
      String mon = '$coef';
      if (xpart.isNotEmpty || ypart.isNotEmpty) mon += ' ';
      mon += xpart + ypart;
      if (mon.trim() == '$coef') mon = '$coef'; // constant case

      // 질문 유형 다양화 (사용자 요청: 차수 합 / x차수 / y차수 위주)
      final ask = rng.nextInt(4); // 0: 계수+차수, 1: 차수합, 2: x차수, 3: y차수
      String stem, correct, reason;
      List<String> wrongs;
      if (ask == 0) {
        stem = '단항식 $mon 의 계수와 차수는?';
        correct = '계수 $coef, 차수 $deg';
        wrongs = ['계수 $deg, 차수 $coef', '계수 ${coef.abs()}, 차수 $ex', '계수 $coef, 차수 $ex'];
        reason = '계수는 숫자 부분 $coef, 차수 = 모든 변수 지수의 합 $ex + $ey = $deg.';
      } else if (ask == 1) {
        stem = '단항식 $mon 의 차수의 합은?';
        correct = '$deg';
        wrongs = ['$ex', '$ey', '${ex + ey + 1}'];
        reason = '차수의 합은 x와 y (또는 모든 문자)의 지수를 더한 값입니다: $ex + $ey = $deg.';
      } else if (ask == 2) {
        stem = '단항식 $mon 의 x의 차수는?';
        correct = '$ex';
        wrongs = ['$deg', '$ey', '1'];
        reason = 'x의 차수는 x의 지수 $ex 입니다 (y 부분 무시).';
      } else {
        stem = '단항식 $mon 의 y의 차수는?';
        correct = '$ey';
        wrongs = ['$deg', '$ex', '0'];
        reason = 'y의 차수는 y의 지수 $ey 입니다 (x 부분 무시).';
      }

      final stemKey = stem; // uniqueness on the asked question
      if (!used.add(stemKey)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: wrongs,
        reason: reason,
        levelIdForSeed: 'M-MONO-02',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-03 '단항식 곱셈'
  // 사용자 요청: 50개 이상 생성 가능하게 범위 대폭 확대 (계수 2~9, 지수 0~5, x/y 지원)
  // 차수 합/개별 차수 관련 질문도 자연스럽게 커버 (지수 더하기 중심)
  List<MathProblem> _generateMonomialMultiplication(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-03');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      // 큰 범위: 계수 2~9, 지수 0~5 → 8*8*6*6 = 2304+ variants, y 지원으로 더 많음. 50+ 충분.
      final a = 2 + rng.nextInt(8); // 2~9
      final b = 2 + rng.nextInt(8);
      final m = rng.nextInt(6); // 0~5
      final n = rng.nextInt(6);
      // y 항 지원 (사용자 요청의 차수 관련 일관성)
      final py = rng.nextInt(4); // 0~3
      final qy = rng.nextInt(4);
      final x1 = m > 0 ? 'x${_sup(m)}' : '';
      final y1 = py > 0 ? 'y${_sup(py)}' : '';
      final x2 = n > 0 ? 'x${_sup(n)}' : '';
      final y2 = qy > 0 ? 'y${_sup(qy)}' : '';
      String mono1 = '$a';
      if (x1.isNotEmpty || y1.isNotEmpty) mono1 += ' ';
      mono1 += x1 + y1;
      String mono2 = '$b';
      if (x2.isNotEmpty || y2.isNotEmpty) mono2 += ' ';
      mono2 += x2 + y2;

      final stem = '($mono1) × ($mono2)를 계산하면?';
      final cx = a * b;
      final dx = m + n;
      final dy = py + qy;
      String ans = '$cx';
      if (dx > 0 || dy > 0) ans += ' ';
      if (dx > 0) ans += 'x${_sup(dx)}';
      if (dy > 0) ans += 'y${_sup(dy)}';
      final correct = ans.trim();

      // 흔한 오류 distractors (계수 더하기, 지수 곱하기/빼기/무시, y 차수 오류 등)
      final wrong1 = '${a + b} ${dx > 0 ? 'x${_sup(dx)}' : ''}${dy > 0 ? 'y${_sup(dy)}' : ''}'.trim();
      final wrong2 = '$cx ${ (m*n) > 0 ? 'x${_sup(m*n)}' : '' }${ (py*qy)>0 ? 'y${_sup(py*qy)}' : '' }'.trim();
      final wrong3 = '$cx ${dx > 0 ? 'x${_sup(dx)}' : ''}${ (py + qy) > 0 ? 'y${_sup(py + qy)}' : '' }'.trim(); // y 무시 오타 유사
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [wrong1, wrong2, wrong3],
        reason: '계수: $a × $b = $cx. 지수: x는 $m+$n=${dx}, y는 $py+$qy=$dy. (지수법칙: 같은 문자끼리 지수 더하기)',
        levelIdForSeed: 'M-MONO-03',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-04 '단항식 나눗셈'
  // 확대: 부호(음수 계수), y 변수, 지수 0~5, 50+ variants
  List<MathProblem> _generateMonomialDivision(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-04');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      // 계수 b,q 음수 가능, 큰 범위
      int b = 2 + rng.nextInt(8);
      if (rng.nextBool()) b = -b;
      int q = 2 + rng.nextInt(8);
      if (rng.nextBool()) q = -q;
      final m = 2 + rng.nextInt(4); // 2~5
      final n = 1 + rng.nextInt(m - 1); // 1~m-1 (지수 차가 항상 양수)
      // y 지원
      final py = 1 + rng.nextInt(3); //1~3
      final qy = rng.nextInt(py); // 0~py-1 (지수 차가 항상 양수)
      final x1 = m > 0 ? 'x${_sup(m)}' : '';
      final y1 = py > 0 ? 'y${_sup(py)}' : '';
      final x2 = n > 0 ? 'x${_sup(n)}' : '';
      final y2 = qy > 0 ? 'y${_sup(qy)}' : '';
      String num = '${b * q}';
      if (x1.isNotEmpty || y1.isNotEmpty) num += ' ';
      num += x1 + y1;
      String den = '$b';
      if (x2.isNotEmpty || y2.isNotEmpty) den += ' ';
      den += x2 + y2;
      final stem = '($num) ÷ ($den)를 계산하면?';
      final cx = q; // b*q / b = q , signs handled
      final dx = m - n;
      final dy = py - qy;
      String ans = '$cx';
      if (dx != 0 || dy != 0) ans += ' ';
      if (dx > 0) ans += 'x${_sup(dx)}';
      if (dx < 0) ans += 'x${_sup(dx)}'; // negative exp rare but ok for monomial? usually >=0, but for variety
      // for simplicity clamp or note, but for middle usually positive result
      if (dy > 0) ans += 'y${_sup(dy)}';
      if (dy < 0) ans += 'y${_sup(dy)}';
      final correct = ans.trim();
      // 좋은 distractors: 계수 부호/값 오류, 지수 + 대신 -, y 무시 등
      final wrong1 = '${q + 1} ${dx > 0 ? 'x${_sup(dx)}' : ''}${dy > 0 ? 'y${_sup(dy)}' : ''}'.trim();
      final wrong2 = '$q ${ (m+n) > 0 ? 'x${_sup(m+n)}' : '' }${ (py+qy)>0 ? 'y${_sup(py+qy)}' : '' }'.trim();
      final wrong3 = '${(b*q)~/b} ${dx > 0 ? 'x${_sup(dx)}' : ''}${dy > 0 ? 'y${_sup(dy)}' : ''}'.trim();
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [wrong1, wrong2, wrong3],
        reason: '계수: ($b*$q)/$b = $q. 지수: x $m-$n=$dx, y $py-$qy=$dy. (지수 빼기 법칙)',
        levelIdForSeed: 'M-MONO-04',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-05 '단항식 거듭제곱'
  // 추가 난이도: 부호, 다변수(x y), 괄호 지수 (ax^m y^n)^p , 범위 확대 50+
  List<MathProblem> _generateMonomialPower(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-05');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      int a = 2 + rng.nextInt(4); // 2~5
      if (rng.nextBool()) a = -a;
      final m = 1 + rng.nextInt(4); // x 지수 1~4
      final py = rng.nextInt(4); // y 지수 0~3
      final p = 2 + rng.nextInt(2); // 거듭제곱 2~3
      final coefP = pow(a, p).toInt();
      final stem = '(${_monoText(a, m, py)})${_sup(p)} 을 계산하면?';
      if (!used.add(stem)) continue;
      final correct = _monoText(coefP, m * p, py * p);
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _monoText(a * p, m * p, py * p), // 계수에 지수를 곱함
          _monoText(-coefP, m * p, py * p), // 부호 실수
          _monoText(coefP, m + p, py > 0 ? py + p : 0), // 지수를 곱하지 않고 더함
          _monoText(a, m * p, py * p), // 계수에 거듭제곱 빠뜨림
        ],
        reason:
            '계수: (${_mn(a)})${_sup(p)} = ${_mn(coefP)}, '
            '지수: 괄호 안 각 문자의 지수에 $p를 곱한다 '
            '(x: $m×$p = ${m * p}${py > 0 ? ', y: $py×$p = ${py * p}' : ''}) '
            '이므로 $correct',
        levelIdForSeed: 'M-MONO-05',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-06 '곱셈·나눗셈 혼합'
  // 추가: 부호 다양, 괄호, 다변수, 50+ 
  List<MathProblem> _generateMonomialMixedOps(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-06');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      int d = 2 + rng.nextInt(5); // 2~6
      if (rng.nextBool()) d = -d;
      int k = 1 + rng.nextInt(4); // 1~4
      if (rng.nextBool()) k = -k;
      int b = 2 + rng.nextInt(6); // 2~7
      if (rng.nextBool()) b = -b;
      final a = d * k; // a는 d의 배수 → 계수가 항상 정수로 나누어떨어짐
      final m = 1 + rng.nextInt(3);
      final n = rng.nextInt(3);
      final py = rng.nextInt(3);
      final qy = rng.nextInt(3);
      final cx = k * b; // a × b ÷ d
      final dx = m + n;
      final dy = py + qy;
      final dText = d < 0 ? '(${_mn(d)})' : '$d';
      final stem =
          '(${_monoText(a, m, py)}) × (${_monoText(b, n, qy)}) ÷ $dText 를 간단히 하면?';
      if (!used.add(stem)) continue;
      final correct = _monoText(cx, dx, dy);
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _monoText(a * b, dx, dy), // 나눗셈을 빠뜨림
          _monoText(-cx, dx, dy), // 부호 실수
          _monoText(cx, m * n, py * qy), // 지수를 더하지 않고 곱함
        ],
        reason:
            '계수: ${_mn(a)}×${_mn(b)}÷${_mn(d)} = ${_mn(cx)}, '
            '지수는 같은 문자끼리 더한다 (x: $m+$n=$dx, y: $py+$qy=$dy).',
        levelIdForSeed: 'M-MONO-06',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-07 '식의 값' (대입)
  List<MathProblem> _generateMonomialEvaluate(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-07');
    const shapes = [(2, 1), (1, 2), (2, 2), (3, 1), (1, 1)];
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      int c = 2 + rng.nextInt(3); // 2~4
      if (rng.nextInt(3) == 0) c = -c;
      final shape = shapes[rng.nextInt(shapes.length)];
      final ex = shape.$1;
      final ey = shape.$2;
      int x = 1 + rng.nextInt(3);
      if (rng.nextBool()) x = -x;
      int y = 1 + rng.nextInt(3);
      if (rng.nextBool()) y = -y;
      final expr = _monoText(c, ex, ey);
      final stem = 'x=${_mn(x)}, y=${_mn(y)} 일 때 $expr 의 값은?';
      if (!used.add(stem)) continue;
      final xp = pow(x, ex).toInt();
      final yp = pow(y, ey).toInt();
      final val = c * xp * yp;
      String pw(int v, int e) =>
          e == 1 ? '(${_mn(v)})' : '(${_mn(v)})${_sup(e)}';
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: _mn(val),
        wrongsIn: [
          _mn(c * (x * ex) * (y * ey)), // 지수를 곱셈으로 착각
          _mn(-val), // 부호 실수
          _mn(c * (xp + yp)), // 곱해야 할 것을 더함
          _mn(c * x * y), // 지수 무시
        ],
        reason:
            '대입: ${_mn(c)} × ${pw(x, ex)} × ${pw(y, ey)} '
            '= ${_mn(c)} × ${_mn(xp)} × ${_mn(yp)} = ${_mn(val)} '
            '(거듭제곱을 먼저, 그다음 곱셈).',
        levelIdForSeed: 'M-MONO-07',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-MONO-08 '단항식 활용'
  List<MathProblem> _generateMonomialApplications(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-MONO-08');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;
      switch (rng.nextInt(6)) {
        case 0:
          {
            final c = 2 + rng.nextInt(8); // 2~9
            stem = '한 변의 길이가 ${c}x 인 정사각형의 둘레는?';
            correct = '${4 * c}x';
            wrongs = ['${c + 4}x', '${2 * c}x', '${4 * c}x²'];
            reason = '정사각형의 둘레 = 4×(한 변) = 4×${c}x = $correct.';
          }
        case 1:
          {
            final c = 2 + rng.nextInt(8); // 2~9
            stem = '한 변의 길이가 ${c}x 인 정삼각형의 둘레는?';
            correct = '${3 * c}x';
            wrongs = ['${c + 3}x', '${2 * c}x', '${3 * c}x²'];
            reason = '정삼각형의 둘레 = 3×(한 변) = 3×${c}x = $correct.';
          }
        case 2:
          {
            final a = 2 + rng.nextInt(6); // 2~7
            var b = 2 + rng.nextInt(6);
            if (b == a) b = a % 6 + 2;
            stem = '가로가 ${a}x, 세로가 ${b}x 인 직사각형의 둘레는?';
            correct = '${2 * (a + b)}x';
            wrongs = ['${a + b}x', '${2 * a * b}x', '${a * b}x²'];
            reason =
                '직사각형의 둘레 = 2×(가로+세로) = 2×(${a}x+${b}x) = $correct.';
          }
        case 3:
          {
            final a = 2 + rng.nextInt(4); // 2~5
            final b = 2 + rng.nextInt(4);
            stem = '가로가 ${a}x, 세로가 ${b}y 인 직사각형의 넓이는?';
            correct = '${a * b}xy';
            wrongs = ['${a + b}xy', '${a * b}(x + y)', '${a * b}x²y²'];
            reason =
                '직사각형의 넓이 = 가로×세로 = ${a}x×${b}y = ${a * b}xy '
                '(계수끼리, 문자끼리 곱한다).';
          }
        case 4:
          {
            final c = 2 + rng.nextInt(5); // 2~6
            stem = '한 변의 길이가 ${c}x 인 정사각형의 넓이는?';
            correct = '${c * c}x²';
            wrongs = ['${2 * c}x²', '${c * c}x', '${c}x²'];
            reason =
                '정사각형의 넓이 = (한 변)² = (${c}x)² = ${c * c}x² '
                '(계수도 제곱한다).';
          }
        default:
          {
            final a = 2 + rng.nextInt(4); // 2~5
            final n = 3 + rng.nextInt(7); // 3~9
            stem = '한 개에 ${a}x원인 물건 $n개의 값은?';
            correct = '${a * n}x원';
            wrongs = ['${a + n}x원', '${a * n}x²원', '${a * n}원'];
            reason = '(한 개의 값)×(개수) = ${a}x×$n = $correct.';
          }
      }
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: wrongs,
        reason: reason,
        levelIdForSeed: 'M-MONO-08',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-01 '동류항 찾기'
  List<MathProblem> _generatePolynomialLikeTermsIdentify(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-01');
    const parts = [
      'x', 'y', 'x²', 'y²', 'xy', 'x²y', 'xy²', 'a', 'b', 'ab', 'a²', 'a²b',
    ];
    int share(String p, String q) => q
        .split('')
        .where((ch) => RegExp(r'[a-z]').hasMatch(ch) && p.contains(ch))
        .length;
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final p = parts[rng.nextInt(parts.length)];
      int c = 2 + rng.nextInt(8); // 2~9
      if (rng.nextInt(3) == 0) c = -c;
      int c2 = 1 + rng.nextInt(9); // 1~9
      if (rng.nextInt(3) == 0) c2 = -c2;
      if (c2 == c) continue;
      final stem = '${_termText(c, p)} 와 동류항인 것은?';
      if (!used.add(stem)) continue;
      final others = parts.where((q) => q != p).toList()..shuffle(rng);
      others.sort((u, v) => share(p, v).compareTo(share(p, u)));
      final wrongs = [
        for (final q in others.take(3)) _termText(1 + rng.nextInt(9), q),
      ];
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: _termText(c2, p),
        wrongsIn: wrongs,
        reason: '동류항은 문자와 그 지수가 모두 같은 항이야. 계수는 달라도 돼. '
            '여기서는 $p 가 같은 ${_termText(c2, p)} 만 동류항이야.',
        levelIdForSeed: 'M-POLY-01',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-02 '동류항 정리'
  List<MathProblem> _generatePolynomialCombineLike(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-02');
    const vars = ['x', 'y', 'a'];
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final form = rng.nextInt(3);
      final v = vars[rng.nextInt(vars.length)];
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;
      if (form == 0) {
        final c1 = 1 + rng.nextInt(9);
        final c2 = 1 + rng.nextInt(9);
        final minus = rng.nextBool();
        final res = minus ? c1 - c2 : c1 + c2;
        if (res == 0) continue;
        final alt = minus ? c1 + c2 : c1 - c2;
        stem = '${_termText(c1, v)} ${minus ? '−' : '+'} ${_termText(c2, v)} 를 간단히 하면?';
        correct = _termText(res, v);
        wrongs = [
          _termText(c1 * c2, v),
          _termText(res, '$v²'),
          if (alt != 0) _termText(alt, v),
        ];
        reason =
            '같은 문자 $v 의 계수끼리 계산해: $c1 ${minus ? '−' : '+'} $c2 = ${_mn(res)} 이므로 답은 $correct.';
      } else if (form == 1) {
        final a = 1 + rng.nextInt(6);
        final b = 1 + rng.nextInt(6);
        final k = 1 + rng.nextInt(9);
        stem = '${_termText(a, 'x')} + $k + ${_termText(b, 'x')} 를 간단히 하면?';
        correct = _formatLinear(a + b, k);
        wrongs = [
          _xCoeff(a + b + k),
          _formatLinear(a + b, -k),
          _formatLinear(a * b, k),
        ];
        reason = 'x 항끼리 ${a}x + ${b}x = ${a + b}x, 상수 $k 는 그대로 이므로 답은 $correct.';
      } else {
        final a = 1 + rng.nextInt(6);
        final b = 1 + rng.nextInt(6);
        final c = 1 + rng.nextInt(6);
        stem =
            '${_termText(a, 'x')} + ${_termText(b, 'y')} + ${_termText(c, 'x')} 를 간단히 하면?';
        correct = '${_termText(a + c, 'x')} + ${_termText(b, 'y')}';
        wrongs = [
          _termText(a + b + c, 'x'),
          '${_termText(a + b, 'x')} + ${_termText(c, 'y')}',
          '${_termText(a * c, 'x')} + ${_termText(b, 'y')}',
        ];
        reason = '문자가 같은 항끼리만 더해: x 항 ${a}x + ${c}x = ${a + c}x, y 항은 그대로 이므로 답은 $correct.';
      }
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: wrongs,
        reason: reason,
        levelIdForSeed: 'M-POLY-02',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-03 '다항식 덧셈'
  List<MathProblem> _generatePolynomialAddition(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-03');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final a = 1 + rng.nextInt(4);
      final b = 1 + rng.nextInt(6);
      final c = 1 + rng.nextInt(4);
      final d = 1 + rng.nextInt(6);
      final stem = '(${_formatLinear(a, b)}) + (${_formatLinear(c, d)}) =';
      final correct = _formatLinear(a + c, b + d);
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _formatLinear(a + c, b * d),
          _formatLinear(a * c, b + d),
          _xCoeff(a + b + c + d),
        ],
        reason: 'x 항끼리, 상수끼리: $correct.',
        levelIdForSeed: 'M-POLY-03',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-04 '다항식 뺄셈'
  List<MathProblem> _generatePolynomialSubtraction(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-04');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final a = 2 + rng.nextInt(6); // 2~7
      final b = 1 + rng.nextInt(6); // 1~6
      final p = 1 + rng.nextInt(9);
      final q = 1 + rng.nextInt(9);
      if (a == b) continue;
      final stem = '(${_formatLinear(a, p)}) − (${_formatLinear(b, q)}) =';
      final correct = _formatLinear(a - b, p - q);
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _formatLinear(a - b, p + q), // 뒤 괄호 상수의 부호를 안 바꿈
          _formatLinear(a + b, p - q),
          _formatLinear(a - b, q - p),
        ],
        reason:
            '뒤 괄호 앞의 −를 분배해 부호를 모두 바꿔: '
            '${_xCoeff(a)} − ${_xCoeff(b)} + $p − $q 이므로 답은 $correct.',
        levelIdForSeed: 'M-POLY-04',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-05 '괄호 풀기'
  List<MathProblem> _generatePolynomialExpandParens(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-05');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final a = 1 + rng.nextInt(5);
      int c = 1 + rng.nextInt(5);
      if (rng.nextInt(3) == 0) c = -c;
      int b = 1 + rng.nextInt(9);
      if (rng.nextBool()) b = -b;
      int d = 1 + rng.nextInt(9);
      if (rng.nextBool()) d = -d;
      if (a + c == 0) continue;
      if (b >= 0 && d >= 0 && c > 0) continue; // 음수가 하나도 없으면 덧셈 레벨과 같아짐
      final stem = '(${_formatLinear(a, b)}) + (${_formatLinear(c, d)}) =';
      if (!used.add(stem)) continue;
      final correct = _formatLinear(a + c, b + d);
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _formatLinear(a + c, b - d),
          _formatLinear(a - c, b + d),
          _formatLinear(a + c, -(b + d)),
        ],
        reason:
            '+ 괄호는 부호를 그대로 두고 풀어: '
            'x 항 ${_mn(a)}+(${_mn(c)}) = ${_mn(a + c)}, '
            '상수 ${_mn(b)}+(${_mn(d)}) = ${_mn(b + d)} 이므로 답은 $correct.',
        levelIdForSeed: 'M-POLY-05',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-06 '분배법칙'
  List<MathProblem> _generatePolynomialDistributive(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-06');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final k = 2 + rng.nextInt(8); // 2~9
      final m = 1 + rng.nextInt(9); // 1~9
      final a = rng.nextBool() ? 1 : 2 + rng.nextInt(3); // 안쪽 x의 계수 1~4
      final stem = '$k(${_formatLinear(a, m)}) =';
      if (!used.add(stem)) continue;
      final correct = _formatLinear(k * a, k * m);
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _formatLinear(k * a, m), // 상수항에 분배 안 함
          _formatLinear(k + a, k * m),
          _formatLinear(k * a, k + m),
          _formatLinear(k * a, -k * m),
        ],
        reason: '분배: $k×${_xCoeff(a)} + $k×$m = $correct',
        levelIdForSeed: 'M-POLY-06',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-07 '분배법칙 (괄호 2개)' — k(x+b)(x+c) 또는 (x+b)(x+c)
  List<MathProblem> _generatePolynomialDistributiveDoubleParen(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-07');
    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final variant = rng.nextInt(3);
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;

      if (variant == 0) {
        final k = 2 + rng.nextInt(3);
        final b = 1 + rng.nextInt(3);
        final c = 1 + rng.nextInt(3);
        final sum = b + c;
        final prod = b * c;
        stem = '$k(x + $b)(x + $c) =';
        correct = _formatQuadratic(k, k * sum, k * prod);
        wrongs = [
          _formatQuadratic(k, sum, prod),
          _formatQuadratic(k, k * sum + 1, k * prod),
          _formatQuadratic(1, k * sum, k * prod),
        ];
        reason =
            '안쪽 분배: (x+$b)(x+$c)=${_formatQuadratic(1, sum, prod)} '
            '→ ${k}배: $correct';
      } else if (variant == 1) {
        final b = 1 + rng.nextInt(3);
        final c = 1 + rng.nextInt(3);
        final sum = b + c;
        final prod = b * c;
        stem = '(x + $b)(x + $c) =';
        correct = _formatQuadratic(1, sum, prod);
        wrongs = [
          _formatQuadratic(1, sum + 1, prod),
          _formatQuadratic(1, sum, prod + 1),
          _formatQuadratic(sum, 0, prod),
        ];
        reason =
            '분배법칙으로 전개: x×x + x×$c + $b×x + $b×$c '
            '= ${_formatQuadratic(1, sum, prod)}';
      } else {
        final k = 2 + rng.nextInt(2);
        final b = 2 + rng.nextInt(3);
        final c = 1 + rng.nextInt(2);
        final innerSum = b - c;
        final innerProd = -b * c;
        stem = '$k(x + $b)(x - $c) =';
        correct = _formatQuadratic(k, k * innerSum, k * innerProd);
        wrongs = [
          _formatQuadratic(k, k * (b + c), k * innerProd),
          _formatQuadratic(k, k * innerSum, -k * innerProd),
          _formatQuadratic(1, innerSum, innerProd),
        ];
        reason =
            '(x+$b)(x−$c)=${_formatQuadratic(1, innerSum, innerProd)} '
            '→ ×$k = $correct';
      }

      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: wrongs,
        reason: reason,
        levelIdForSeed: 'M-POLY-07',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-08 '분배법칙 Lv5 (−상수)' — -k(x + m)
  List<MathProblem> _generatePolynomialDistributiveNegLv5(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-08');
    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final k = 2 + rng.nextInt(4);
      final m = 1 + rng.nextInt(5);
      final stem = '-$k(x + $m) =';
      final correct = _formatLinear(-k, -k * m);
      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _formatLinear(-k, k * m),
          _formatLinear(k, -k * m),
          _formatLinear(-k, m),
        ],
        reason: '−$k를 분배: (−$k)×x + (−$k)×$m = $correct',
        levelIdForSeed: 'M-POLY-08',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-09 '분배법칙 Lv6 (−상수)' — -k(x - m), -k(ax + b), -(x + m)
  List<MathProblem> _generatePolynomialDistributiveNegLv6(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-09');
    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final variant = rng.nextInt(3);
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;

      if (variant == 0) {
        final k = 2 + rng.nextInt(4);
        final m = 1 + rng.nextInt(5);
        stem = '-$k(x - $m) =';
        correct = _formatLinear(-k, k * m);
        wrongs = [
          _formatLinear(-k, -k * m),
          _formatLinear(k, k * m),
          _formatLinear(-k, m),
        ];
        reason = '−$k×(x−$m) = −$k x + $k×$m = $correct';
      } else if (variant == 1) {
        final k = 2 + rng.nextInt(3);
        final a = 2 + rng.nextInt(3);
        final b = 1 + rng.nextInt(4);
        stem = '-$k(${a}x + $b) =';
        correct = _formatLinear(-k * a, -k * b);
        wrongs = [
          _formatLinear(k * a, -k * b),
          _formatLinear(-k * a, k * b),
          _formatLinear(-(k + a), -b),
        ];
        reason = '−$k×${a}x + (−$k)×$b = $correct';
      } else {
        final m = 1 + rng.nextInt(5);
        stem = '-(x + $m) =';
        correct = _formatLinear(-1, -m);
        wrongs = [
          _formatLinear(1, -m),
          _formatLinear(-1, m),
          'x - $m',
        ];
        reason = '−1을 분배: −x − $m = $correct';
      }

      if (!used.add(stem)) continue;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: wrongs,
        reason: reason,
        levelIdForSeed: 'M-POLY-09',
        idx: problems.length,
      ));
    }
    return problems;
  }

  /// 계수 1 → 생략: 1x→x, −1x→−x (변수 기본 x)
  String _xCoeff(int c, {String v = 'x', bool leading = false}) {
    if (c == 0) return '';
    if (c == 1) return leading ? '+ $v' : v;
    if (c == -1) return leading ? '− $v' : '−$v';
    if (c > 0) return leading ? '+ $c$v' : '$c$v';
    return leading ? '− ${-c}$v' : '−${-c}$v';
  }

  /// 공백 없는 콤팩트 표기 (방정식 한 줄용): x²−x+2
  String _xCoeffCompact(int c, {String v = 'x', bool leading = false}) {
    if (c == 0) return '';
    if (c == 1) return leading ? '+$v' : v;
    if (c == -1) return leading ? '−$v' : '−$v';
    if (c > 0) return leading ? '+$c$v' : '$c$v';
    return leading ? '−${-c}$v' : '−${-c}$v';
  }

  String _formatLinear(int a, int b) {
    if (a == 0) return '$b';
    final xPart = _xCoeff(a);
    if (b == 0) return xPart;
    if (b > 0) return '$xPart + $b';
    return '$xPart − ${-b}';
  }

  /// 공백 있는 이차식: x² + x − 2 (계수 1 생략)
  String _formatQuadratic(int a, int b, int c) {
    final buf = StringBuffer();
    if (a != 0) {
      buf.write(a == 1
          ? 'x²'
          : a == -1
              ? '−x²'
              : a > 0
                  ? '${a}x²'
                  : '−${-a}x²');
    }
    if (b != 0) {
      if (buf.isNotEmpty) {
        buf.write(b > 0
            ? (b == 1 ? ' + x' : ' + ${b}x')
            : (b == -1 ? ' − x' : ' − ${-b}x'));
      } else {
        buf.write(_xCoeff(b));
      }
    }
    if (c != 0) {
      if (buf.isNotEmpty) {
        buf.write(c > 0 ? ' + $c' : ' − ${-c}');
      } else {
        buf.write('$c');
      }
    }
    return buf.isEmpty ? '0' : buf.toString();
  }

  /// 공백 없는 이차식: x²−x+2 (방정식 표기용, 계수 1 생략)
  String _formatQuadraticCompact(int a, int b, int c) {
    final buf = StringBuffer();
    if (a != 0) {
      buf.write(a == 1
          ? 'x²'
          : a == -1
              ? '−x²'
              : a > 0
                  ? '${a}x²'
                  : '−${-a}x²');
    }
    if (b != 0) {
      buf.write(buf.isNotEmpty
          ? _xCoeffCompact(b, leading: true)
          : _xCoeffCompact(b));
    }
    if (c != 0) {
      if (buf.isNotEmpty) {
        buf.write(c > 0 ? '+$c' : '−${-c}');
      } else {
        buf.write('$c');
      }
    }
    return buf.isEmpty ? '0' : buf.toString();
  }

  /// 실수로 남은 `1x`/`-1x`/`+1x` 제거 (생성기 누락 대비)
  String _stripUnitCoeffX(String s) {
    return s
        .replaceAllMapped(
          RegExp(r'(?<![0-9.])\+1x\b'),
          (_) => '+x',
        )
        .replaceAllMapped(
          RegExp(r'(?<![0-9.])-1x\b'),
          (_) => '-x',
        )
        .replaceAllMapped(
          RegExp(r'(?<![0-9.])−1x\b'),
          (_) => '−x',
        )
        .replaceAllMapped(
          RegExp(r'(?<![0-9.])1x\b'),
          (_) => 'x',
        );
  }

  // M-POLY-10 '일차식의 곱셈'
  List<MathProblem> _generatePolynomialLinearProducts(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-10');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final a = 1 + rng.nextInt(3);
      final b = 1 + rng.nextInt(3);
      final p = 1 + rng.nextInt(5);
      int q = 1 + rng.nextInt(5);
      if (rng.nextInt(3) == 0) q = -q;
      final mid = a * q + b * p;
      if (mid == 0) continue;
      final stem = '(${_formatLinear(a, p)})(${_formatLinear(b, q)}) =';
      if (!used.add(stem)) continue;
      final correct = _formatQuadratic(a * b, mid, p * q);
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: [
          _formatQuadratic(a * b, a * p + b * q, p * q), // 곱을 엇갈리게 계산
          _formatQuadratic(a * b, mid, p + q), // 상수항을 더함
          _formatQuadratic(a + b, mid, p * q), // x² 계수를 더함
        ],
        reason:
            '분배법칙으로 전개: x²항 ${a}x·${b}x = ${a * b}x², '
            'x항 ${a}x·(${_mn(q)}) + (${_mn(p)})·${b}x = ${_mn(mid)}x, '
            '상수항 $p·(${_mn(q)}) = ${_mn(p * q)} 이므로 답은 $correct.',
        levelIdForSeed: 'M-POLY-10',
        formula: '(ax + b)(cx + d) = acx² + (ad + bc)x + bd',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-11 '다항식 식의 값'
  List<MathProblem> _generatePolynomialEvaluate(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-POLY-11');
    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final rng = Random(baseSeed + attempts * 97);
      final a = 1 + rng.nextInt(3);
      int b = 1 + rng.nextInt(4);
      if (rng.nextBool()) b = -b;
      final c = rng.nextInt(7) - 3; // −3~3
      int x = 1 + rng.nextInt(3);
      if (rng.nextBool()) x = -x;
      final stem = 'x=${_mn(x)} 일 때 ${_formatQuadratic(a, b, c)} 의 값은?';
      if (!used.add(stem)) continue;
      final val = a * x * x + b * x + c;
      problems.add(_makeMonoPolyMc(
        stem: stem,
        correct: _mn(val),
        wrongsIn: [
          _mn(a * 2 * x + b * x + c), // x²을 2x로 착각
          _mn(a * x * x + b * x - c), // 상수항 부호 실수
          _mn(-(a * x * x) + b * x + c), // (−x)²의 부호 실수
          _mn(a * x * x + b + c), // 일차항에 x를 안 곱함
        ],
        reason:
            'x=${_mn(x)} 대입: $a×(${_mn(x)})² + (${_mn(b)})×(${_mn(x)}) + (${_mn(c)}) '
            '= ${a * x * x} + (${_mn(b * x)}) + (${_mn(c)}) = ${_mn(val)}. (거듭제곱, 곱, 덧셈 순서로 계산)',
        levelIdForSeed: 'M-POLY-11',
        idx: problems.length,
      ));
    }
    return problems;
  }

  // M-POLY-12 '곱셈공식 기본'
  List<MathProblem> _generatePolynomialIdentitiesBasic(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 70) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-12') + attempts * 97);
      final a = 1 + rng.nextInt(20);
      final type = rng.nextInt(3);
      final stem = switch (type) {
        0 => '(x + $a)² 를 전개하면?',
        1 => '(x - $a)² 를 전개하면?',
        _ => '(x + $a)(x - $a) 를 전개하면?',
      };
      final correct = switch (type) {
        0 => _formatQuadratic(1, 2 * a, a * a),
        1 => _formatQuadratic(1, -2 * a, a * a),
        _ => _formatQuadratic(1, 0, -a * a),
      };
      if (!used.add(stem)) continue;
      final midA = _xCoeff(a);
      final midNegA = _xCoeff(-a);
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: switch (type) {
            0 => [
                _formatQuadratic(1, a, a * a),
                _formatQuadratic(1, 2 * a, -a * a),
                _formatQuadratic(1, 0, a * a),
              ],
            1 => [
                _formatQuadratic(1, -a, a * a),
                _formatQuadratic(1, -2 * a, -a * a),
                _formatQuadratic(1, 0, a * a),
              ],
            _ => [
                _formatQuadratic(1, 0, a * a),
                _formatQuadratic(1, -2 * a, -a * a),
                _formatQuadratic(1, -a, a * a),
              ],
          },
          reason: switch (type) {
            0 =>
              '(x+a)² = x²+2ax+a²\n'
              '전개: x² + ${midA} + ${midA} + ${a * a}\n'
              '  (${midA}+${midA}=${_xCoeff(2 * a)}) → $correct',
            1 =>
              '(x−a)² = x²−2ax+a²\n'
              '전개: x² + $midNegA + $midNegA + ${a * a}\n'
              '  → $correct',
            _ =>
              '(x+$a)(x−$a) 전개:\n'
              'x² + $midNegA + $midA − ${a * a}\n'
              '가운데 $midNegA+$midA = 0 (서로 지움)\n'
              '→ $correct',
          },
          levelIdForSeed: 'M-POLY-12',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-18 '곱셈공식2 · (x+a)(x+b)'
  List<MathProblem> _generatePolynomialIdentityXaXb(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 80) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-18') + attempts * 99);
      var a = rng.nextInt(11) - 5; // -5..5
      var b = rng.nextInt(11) - 5;
      if (a == 0) a = 2;
      if (b == 0) b = 3;
      if (a == b) b = a + (a > 0 ? 1 : -1);
      final sum = a + b;
      final prod = a * b;
      if (sum == 0 || prod == 0) continue; // x항·상수항 생략 표기 회피
      String sp(int v) => v >= 0 ? '+ $v' : '− ${-v}';
      final stem = '(x ${sp(a)})(x ${sp(b)}) 를 전개하면?';
      final correctFmt = _formatQuadratic(1, sum, prod);
      if (!used.add(stem)) continue;
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correctFmt,
          wrongsIn: [
            _formatQuadratic(1, sum, -prod),
            _formatQuadratic(1, -sum, prod),
            _formatQuadratic(1, a * b, a + b),
          ],
          reason:
              '(x+a)(x+b)=x²+(a+b)x+ab\n'
              'a=$a, b=$b 이므로 a+b=$sum, ab=$prod\n'
              '→ $correctFmt',
          levelIdForSeed: 'M-POLY-18',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-13 '활용1 · 곱셈공식으로 수 계산'
  List<MathProblem> _generatePolynomialIdentitiesUse(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 70) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-13') + attempts * 101);
      final base = 20 + rng.nextInt(50);
      final d = 1 + rng.nextInt(9);
      final useSumDiff = rng.nextBool();
      final stem = useSumDiff
          ? '${base + d} × ${base - d} 를 곱셈공식으로 계산하면?'
          : '${base + d}² 을 (a+b)² 꼴로 계산하면?';
      final correctValue = useSumDiff
          ? base * base - d * d
          : (base + d) * (base + d);
      if (!used.add(stem)) continue;
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: '$correctValue',
          wrongsIn: ['${correctValue + 2 * d}', '${correctValue - d * d}', '${base * base + d * d}'],
          reason: useSumDiff
              ? '(a+b)(a-b)=a²-b². 여기서는 a=$base, b=$d 이므로 $base²-$d²=$correctValue.'
              : '(a+b)²=a²+2ab+b². 여기서는 a=$base, b=$d 이므로 값은 $correctValue.',
          levelIdForSeed: 'M-POLY-13',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-19 '활용2 · 식으로 간단히' — 곱셈공식으로 식 전개·정리
  List<MathProblem> _generatePolynomialIdentitiesSimplify(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 90) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-19') + attempts * 113);
      final a = 1 + rng.nextInt(6); // 1..6
      final b = 1 + rng.nextInt(6);
      if (a == b) continue;
      final type = rng.nextInt(4);
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;
      switch (type) {
        case 0: // (x+a)² − (x−a)² = 4ax
          stem = '(x+$a)² − (x−$a)² 을 간단히 하면?';
          correct = _xCoeff(4 * a);
          wrongs = [
            _xCoeff(2 * a),
            '0',
            '${_formatQuadratic(0, 4 * a, 2 * a * a)}',
            'x²',
          ];
          reason =
              '(x+$a)²=${_formatQuadratic(1, 2 * a, a * a)}, '
              '(x−$a)²=${_formatQuadratic(1, -2 * a, a * a)}\n'
              '빼면 ${_xCoeff(4 * a)} (합차·완전제곱 활용).';
        case 1: // (x+a)² + (x−a)² = 2x² + 2a²
          stem = '(x+$a)² + (x−$a)² 을 간단히 하면?';
          correct = _formatQuadratic(2, 0, 2 * a * a);
          wrongs = [
            '2x²',
            _formatQuadratic(2, 0, a * a),
            _xCoeff(2 * a),
            _formatQuadratic(1, 0, 2 * a * a),
          ];
          reason =
              '각각 전개: x²±${_xCoeff(2 * a)}+${a * a}\n'
              '더하면 ${_formatQuadratic(2, 0, 2 * a * a)} (x항 소거).';
        case 2: // (x+a)(x−a) + a² = x²
          stem = '(x+$a)(x−$a) + ${a * a} 을 간단히 하면?';
          correct = 'x²';
          wrongs = [
            _formatQuadratic(1, 0, 2 * a * a),
            _formatQuadratic(1, 0, -a * a),
            _xCoeff(2 * a),
            '0',
          ];
          reason =
              '(x+$a)(x−$a)=${_formatQuadratic(1, 0, -a * a)}\n'
              '${_formatQuadratic(1, 0, -a * a)}+${a * a}=x².';
        default: // (x+a)(x+b) − ab  (상수항 소거 → x²+(a+b)x)
          final sum = a + b;
          final prod = a * b;
          stem = '(x+$a)(x+$b) − $prod 을 간단히 하면?';
          correct = _formatQuadratic(1, sum, 0);
          wrongs = [
            _formatQuadratic(1, sum, prod),
            _formatQuadratic(1, prod, 0),
            _formatQuadratic(1, -sum, 0),
            _xCoeff(sum),
          ];
          reason =
              '(x+$a)(x+$b)=${_formatQuadratic(1, sum, prod)}\n'
              '상수항 $prod를 빼면 ${_formatQuadratic(1, sum, 0)}.';
      }
      if (!used.add(stem)) continue;
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: wrongs,
          reason: reason,
          levelIdForSeed: 'M-POLY-19',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-23 '활용3 · 곱셈공식의 변형 (주어진 식의 값으로 다른 식의 값 구하기)'
  // a+b·ab → a²+b², a−b·ab → a²+b², a+b·a−b → ab, x+1/x → x²+1/x², x−1/x → x²+1/x²,
  // 조건을 두 곱셈공식에 대입해 미지수·식의 값 구하기. 값은 모두 정수(깔끔한 수)만 쓴다.
  List<MathProblem> _generatePolynomialIdentityTransform(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    // 중복 제거 등으로 문제가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    while (problems.length < count && attempts < count * 100) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-23') + attempts * 131);
      String sg(int n) => n < 0 ? '−${-n}' : '$n'; // 표시용 부호(−)
      String par(int n) => n < 0 ? '(−${-n})' : '$n'; // 대입 시 음수는 괄호
      int nz(int lo, int hi) {
        final k = lo + rng.nextInt(hi - lo + 1);
        return k == 0 ? hi : k;
      }

      const names = [
        ['a', 'b'],
        ['x', 'y'],
        ['m', 'n'],
      ];
      final nm = names[rng.nextInt(names.length)];
      final u = nm[0];
      final v = nm[1];
      final uv = '$u$v';

      // 숨은 정수쌍 (u,v): 합·차·곱·제곱합이 모두 정수가 되도록 먼저 정하고 조건만 제시
      final a = nz(-7, 7);
      var b = nz(-7, 7);
      if (b == a) b = a == -1 ? 2 : a + 1;
      final s = a + b; // u+v
      final d = a - b; // u−v
      final p = a * b; // uv
      final q = a * a + b * b; // u²+v²
      if (s == 0 || d == 0 || p == 0) continue;

      final type = rng.nextInt(12);
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;

      switch (type) {
        case 0: // u+v, uv → u²+v²
          final r = s * s - 2 * p;
          stem = '$u + $v = ${sg(s)}, $uv = ${sg(p)} 일 때,\n$u² + $v² 의 값은?';
          correct = sg(r);
          wrongs = [
            sg(s * s),
            sg(s * s + 2 * p),
            sg(s * s - p),
            sg(s * s - 4 * p),
          ];
          reason =
              '$u², $v² 를 각각 구하지 말고 합과 곱으로 바꿔 쓰자.\n'
              '($u + $v)² = $u² + 2$uv + $v² 이므로\n'
              '$u² + $v² = ($u + $v)² − 2$uv\n'
              '  = ${par(s)}² − 2·${par(p)}\n'
              '  = ${s * s} − ${par(2 * p)} = ${sg(r)}';
        case 1: // u−v, uv → u²+v²
          final r = d * d + 2 * p;
          stem = '$u − $v = ${sg(d)}, $uv = ${sg(p)} 일 때,\n$u² + $v² 의 값은?';
          correct = sg(r);
          wrongs = [
            sg(d * d),
            sg(d * d - 2 * p),
            sg(d * d + p),
            sg(d * d + 4 * p),
          ];
          reason =
              '($u − $v)² = $u² − 2$uv + $v² 이므로\n'
              '$u² + $v² = ($u − $v)² + 2$uv\n'
              '  = ${par(d)}² + 2·${par(p)}\n'
              '  = ${d * d} + ${par(2 * p)} = ${sg(r)}\n'
              '※ 차로 주어져도 곱의 2배를 더해 준다(합일 때는 빼 준다).';
        case 2: // u+v, u−v → uv
          if ((s * s - d * d) % 4 != 0) continue;
          stem = '$u + $v = ${sg(s)}, $u − $v = ${sg(d)} 일 때,\n$uv 의 값은?';
          correct = sg(p);
          wrongs = [sg(4 * p), sg(2 * p), sg(s * d), sg(-p)];
          reason =
              '($u + $v)² − ($u − $v)² = 4$uv  (가운데 항이 ±2$uv 라서 4$uv 가 남는다)\n'
              '4$uv = ${par(s)}² − ${par(d)}² = ${s * s} − ${d * d} = ${sg(s * s - d * d)}\n'
              '$uv = ${sg(s * s - d * d)} ÷ 4 = ${sg(p)}';
        case 3: // x+1/x → x²+1/x²
          final k = nz(-9, 9);
          if (k.abs() < 3) continue;
          final r = k * k - 2;
          stem = 'x + 1/x = ${sg(k)} 일 때,\nx² + 1/x² 의 값은?';
          correct = sg(r);
          wrongs = [sg(k * k), sg(k * k + 2), sg(2 * k), sg(k * k - 4)];
          reason =
              '(x + 1/x)² = x² + 2·x·(1/x) + 1/x² = x² + 1/x² + 2\n'
              '(x · 1/x = 1 이라서 가운데 항이 2 가 된다)\n'
              '이므로 x² + 1/x² = (x + 1/x)² − 2\n'
              '  = ${par(k)}² − 2 = ${k * k} − 2 = ${sg(r)}';
        case 4: // x−1/x → x²+1/x²
          final k = nz(-8, 8);
          final r = k * k + 2;
          stem = 'x − 1/x = ${sg(k)} 일 때,\nx² + 1/x² 의 값은?';
          correct = sg(r);
          wrongs = [sg(k * k), sg(k * k - 2), sg(k * k + 4), sg(k + 2)];
          reason =
              '(x − 1/x)² = x² − 2·x·(1/x) + 1/x² = x² + 1/x² − 2\n'
              '이므로 x² + 1/x² = (x − 1/x)² + 2\n'
              '  = ${par(k)}² + 2 = ${k * k} + 2 = ${sg(r)}\n'
              '※ 차로 주어지면 더하기 2, 합으로 주어지면 빼기 2.';
        case 5: // u+v, u²+v² → uv
          if ((s * s - q) % 2 != 0) continue;
          stem = '$u + $v = ${sg(s)}, $u² + $v² = $q 일 때,\n$uv 의 값은?';
          correct = sg(p);
          wrongs = [sg(2 * p), sg(-p), sg(q - p), sg(s * s + q)];
          reason =
              '($u + $v)² = $u² + 2$uv + $v² 에 대입하면\n'
              '${par(s)}² = $q + 2$uv\n'
              '2$uv = ${s * s} − $q = ${sg(s * s - q)}\n'
              '$uv = ${sg(p)}';
        case 6: // u²+v², uv → (u±v)²
          if (rng.nextBool()) {
            final r = q + 2 * p;
            stem = '$u² + $v² = $q, $uv = ${sg(p)} 일 때,\n($u + $v)² 의 값은?';
            correct = sg(r);
            wrongs = [sg(q - 2 * p), sg(q), sg(q + p), sg(2 * q + p)];
            reason =
                '($u + $v)² = $u² + 2$uv + $v² 이므로\n'
                '  = $q + 2·${par(p)} = $q + ${par(2 * p)} = ${sg(r)}';
          } else {
            final r = q - 2 * p;
            stem = '$u² + $v² = $q, $uv = ${sg(p)} 일 때,\n($u − $v)² 의 값은?';
            correct = sg(r);
            wrongs = [sg(q + 2 * p), sg(q), sg(q - p), sg(q - 4 * p)];
            reason =
                '($u − $v)² = $u² − 2$uv + $v² 이므로\n'
                '  = $q − 2·${par(p)} = $q − ${par(2 * p)} = ${sg(r)}';
          }
        case 7: // x² ∓ kx + 1 = 0 → x²+1/x²
          final k = 3 + rng.nextInt(6); // 3..8
          final neg = rng.nextBool();
          final r = k * k - 2;
          stem = neg
              ? 'x² + ${k}x + 1 = 0 일 때,\nx² + 1/x² 의 값은?'
              : 'x² − ${k}x + 1 = 0 일 때,\nx² + 1/x² 의 값은?';
          correct = sg(r);
          wrongs = [sg(k * k), sg(k * k + 2), sg(k), sg(k * k - 4)];
          reason =
              'x ≠ 0 이므로 양변을 x 로 나누면\n'
              '${neg ? 'x + $k + 1/x = 0 → x + 1/x = −$k' : 'x − $k + 1/x = 0 → x + 1/x = $k'}\n'
              '이제 x² + 1/x² = (x + 1/x)² − 2\n'
              '  = ${par(neg ? -k : k)}² − 2 = ${sg(r)}';
        case 8: // x>0, x²+1/x² = q → x+1/x
          final t = 3 + rng.nextInt(6); // 3..8
          final w = t * t - 2;
          stem = 'x > 0 이고 x² + 1/x² = $w 일 때,\nx + 1/x 의 값은?';
          correct = sg(t);
          wrongs = [sg(-t), sg(w + 2), sg(w - 2), sg(t + 2)];
          reason =
              '(x + 1/x)² = x² + 1/x² + 2 = $w + 2 = ${t * t}\n'
              '그러므로 x + 1/x = ±$t\n'
              'x > 0 이면 x + 1/x > 0 이므로 x + 1/x = $t';
        case 9: // (u+v, u²−v²) 또는 (u−v, u²−v²)
          if (rng.nextBool()) {
            final m = s * d;
            stem = '$u + $v = ${sg(s)}, $u² − $v² = ${sg(m)} 일 때,\n$u − $v 의 값은?';
            correct = sg(d);
            wrongs = [sg(-d), sg(2 * d), sg(s + d), sg(m - s)];
            reason =
                '$u² − $v² = ($u + $v)($u − $v) 에 대입하면\n'
                '${sg(m)} = ${par(s)}·($u − $v)\n'
                '$u − $v = ${sg(m)} ÷ ${par(s)} = ${sg(d)}';
          } else {
            final m = s * d;
            stem = '$u − $v = ${sg(d)}, $u² − $v² = ${sg(m)} 일 때,\n$u + $v 의 값은?';
            correct = sg(s);
            wrongs = [sg(-s), sg(2 * s), sg(s + d), sg(m - d)];
            reason =
                '$u² − $v² = ($u + $v)($u − $v) 에 대입하면\n'
                '${sg(m)} = ($u + $v)·${par(d)}\n'
                '$u + $v = ${sg(m)} ÷ ${par(d)} = ${sg(s)}';
          }
        case 10: // u+v, uv → (u+k)(v+k)
          final k = 1 + rng.nextInt(4);
          final r = p + k * s + k * k;
          stem = '$u + $v = ${sg(s)}, $uv = ${sg(p)} 일 때,\n($u + $k)($v + $k) 의 값은?';
          correct = sg(r);
          wrongs = [
            sg(p + s + k),
            sg(p + k * s),
            sg(p + k * k),
            sg(p - k * s + k * k),
          ];
          reason =
              '(x + a)(x + b) = x² + (a + b)x + ab 꼴로 전개하면\n'
              '($u + $k)($v + $k) = $uv + $k($u + $v) + ${k * k}\n'
              '  = ${par(p)} + $k·${par(s)} + ${k * k} = ${sg(r)}';
        default: // u+v, uv → (u−v)²
          final r = s * s - 4 * p;
          stem = '$u + $v = ${sg(s)}, $uv = ${sg(p)} 일 때,\n($u − $v)² 의 값은?';
          correct = sg(r);
          wrongs = [
            sg(s * s - 2 * p),
            sg(s * s + 4 * p),
            sg(s * s - p),
            sg(4 * p - s * s),
          ];
          reason =
              '($u − $v)² = ($u + $v)² − 4$uv  (두 곱셈공식의 차에서 4$uv 만 남는다)\n'
              '  = ${par(s)}² − 4·${par(p)}\n'
              '  = ${s * s} − ${par(4 * p)} = ${sg(r)}';
      }
      if (!used.add(stem)) continue;
      // 오답 중복 제거
      final uniqWrongs = <String>{};
      for (final w in wrongs) {
        if (w != correct) uniqWrongs.add(w);
      }
      if (uniqWrongs.length < 3) continue;

      // 적용공식·풀이 순서를 직접 지정한다(공통 해설 자동 생성기는 x² 만 보고 '근의 공식'을 붙이므로 쓰지 않는다).
      late final String formula;
      late final List<String> steps;
      switch (type) {
        case 0:
          formula = '$u² + $v² = ($u + $v)² − 2$uv';
          steps = ['합 $u + $v 와 곱 $uv 의 값을 읽는다', '$u² + $v² 를 합과 곱으로 바꾼다', '값을 대입해 계산한다'];
        case 1:
          formula = '$u² + $v² = ($u − $v)² + 2$uv';
          steps = ['차 $u − $v 와 곱 $uv 의 값을 읽는다', '$u² + $v² 를 차와 곱으로 바꾼다', '값을 대입해 계산한다'];
        case 2:
          formula = '($u + $v)² − ($u − $v)² = 4$uv';
          steps = ['두 공식의 차를 구한다', '4$uv 의 값을 계산한다', '4 로 나눈다'];
        case 3:
          formula = 'x² + 1/x² = (x + 1/x)² − 2';
          steps = ['(x + 1/x)² 을 전개한다', 'x² + 1/x² 가 나오게 옮긴다', '값을 대입해 계산한다'];
        case 4:
          formula = 'x² + 1/x² = (x − 1/x)² + 2';
          steps = ['(x − 1/x)² 을 전개한다', 'x² + 1/x² 가 나오게 옮긴다', '값을 대입해 계산한다'];
        case 5:
          formula = '($u + $v)² = $u² + 2$uv + $v²';
          steps = ['공식에 주어진 값을 대입한다', '2$uv 에 대한 식으로 정리한다', '$uv 를 구한다'];
        case 6:
          formula = stem.contains('($u + $v)²')
              ? '($u + $v)² = $u² + 2$uv + $v²'
              : '($u − $v)² = $u² − 2$uv + $v²';
          steps = ['구하는 식을 전개한 꼴로 쓴다', '$u² + $v² 와 $uv 의 값을 대입한다', '계산한다'];
        case 7:
          formula = 'x² + 1/x² = (x + 1/x)² − 2';
          steps = ['양변을 x 로 나눠 x + 1/x 의 값을 얻는다', '(x + 1/x)² − 2 꼴로 바꾼다', '값을 대입해 계산한다'];
        case 8:
          formula = '(x + 1/x)² = x² + 1/x² + 2';
          steps = ['주어진 값으로 (x + 1/x)² 을 구한다', '제곱근을 구한다', 'x > 0 조건으로 부호를 정한다'];
        case 9:
          formula = '$u² − $v² = ($u + $v)($u − $v)';
          steps = ['합차 공식에 주어진 값을 대입한다', '구할 값만 남기고 정리한다', '나눗셈으로 값을 구한다'];
        case 10:
          formula = '(x + a)(x + b) = x² + (a + b)x + ab';
          steps = ['곱셈공식으로 전개한다', '합과 곱이 나타나게 묶는다', '값을 대입해 계산한다'];
        default:
          formula = '($u − $v)² = ($u + $v)² − 4$uv';
          steps = ['두 곱셈공식의 차에서 4$uv 만 남는다', '합과 곱의 값을 대입한다', '계산한다'];
      }
      final base = _makeMonoPolyMc(
        stem: stem,
        correct: correct,
        wrongsIn: uniqWrongs.toList(),
        reason: reason,
        levelIdForSeed: 'M-POLY-23',
        idx: problems.length,
      );
      problems.add(
        MathProblem(
          question: base.question,
          answer: base.answer,
          horizontalLayout: true,
          explanation: HighGeometryExplanation.build(
            formula: formula,
            steps: steps,
            solutionSteps: '${_stripUnitCoeffX(reason)}\n따라서 정답은 $correct',
          ),
        ),
      );
    }
    return problems;
  }

  // M-POLY-20 '활용4 · 두 근의 제곱의 합·차'
  // 이차방정식의 두 근 α,β 에 대해 합·곱만으로 α²+β², (α−β)² 등 계산
  // (근의 공식으로 근을 구한 뒤 제곱·합하는 것보다 곱셈공식이 간편함을 강조)
  List<MathProblem> _generatePolynomialRootSquareSumDiff(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 100) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-20') + attempts * 127);
      // 정수 근 α,β → 합 s, 곱 p (근을 몰라도 식만 제시)
      var a = rng.nextInt(9) - 4; // -4..4
      var b = rng.nextInt(9) - 4;
      if (a == 0) a = 2;
      if (b == 0) b = -3;
      if (a == b) b = a + 2;
      final s = a + b; // 합
      final p = a * b; // 곱
      // 모식 x² − (합)x + (곱) = 0  → 계수 b = −s (1x는 x로)
      final eq = '${_formatQuadraticCompact(1, -s, p)}=0';

      final type = rng.nextInt(4);
      late final String stem;
      late final String correct;
      late final List<String> wrongs;
      late final String reason;

      final sumSq = s * s - 2 * p; // α²+β²
      final diffSq = s * s - 4 * p; // (α−β)²
      final sumCube = s * s * s - 3 * s * p; // α³+β³ = (α+β)(α²−αβ+β²) = s(sumSq−p)

      switch (type) {
        case 0:
          stem = '이차방정식 $eq 의 두 근을 α, β라 할 때\nα²+β² 의 값은?';
          correct = '$sumSq';
          wrongs = [
            '${s * s}',
            '${s * s + 2 * p}',
            '${a * a + b * b + 1}',
            '${s + p}',
          ];
          reason =
              '【왜 곱셈공식을 쓰나?】\n'
              '근의 공식으로 α, β를 구한 뒤 각각 제곱해 더하면\n'
              '계산이 길고 부호 실수가 나기 쉽습니다.\n\n'
              '합 α+β=$s, 곱 αβ=$p (계수에서 바로 읽기)\n'
              'α²+β² = (α+β)² − 2αβ\n'
              '  = $s² − 2·($p) = $sumSq\n'
              '→ 근을 직접 구하지 않아도 됩니다.';
        case 1:
          stem = '이차방정식 $eq 의 두 근을 α, β라 할 때\n(α−β)² 의 값은?';
          correct = '$diffSq';
          wrongs = [
            '$sumSq',
            '${s * s}',
            '${4 * p}',
            '${diffSq + 2}',
          ];
          reason =
              '합 α+β=$s, 곱 αβ=$p\n'
              '(α−β)² = (α+β)² − 4αβ\n'
              '  = $s² − 4·($p) = $diffSq\n\n'
              '※ 근의 공식의 판별식 D=(α−β)² 와 같습니다.';
        case 2:
          stem = '이차방정식 $eq 의 두 근을 α, β라 할 때\nα²+β²+αβ 의 값은?';
          final v = sumSq + p;
          correct = '$v';
          wrongs = ['$sumSq', '${s * s}', '${s * s - p}', '${v + 1}'];
          reason =
              'α²+β² = (α+β)²−2αβ = $sumSq\n'
              'α²+β²+αβ = $sumSq + ($p) = $v';
        default:
          stem = '이차방정식 $eq 의 두 근을 α, β라 할 때\nα³+β³ 의 값은?';
          correct = '$sumCube';
          wrongs = [
            '$sumSq',
            '${s * sumSq}',
            '${s * s * s}',
            '${sumCube + s}',
          ];
          reason =
              'α³+β³ = (α+β)(α²−αβ+β²)\n'
              '  = (α+β){(α²+β²)−αβ}\n'
              '  = (α+β){((α+β)²−2αβ)−αβ}\n'
              '  = (α+β)((α+β)²−3αβ)\n'
              '  = $s·($s²−3·($p)) = $sumCube\n\n'
              '근을 구한 뒤 세제곱하는 것보다 훨씬 짧습니다.';
      }
      if (!used.add(stem)) continue;
      // 오답 중복 제거
      final uniqWrongs = <String>{};
      for (final w in wrongs) {
        if (w != correct) uniqWrongs.add(w);
      }
      if (uniqWrongs.length < 3) continue;
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: uniqWrongs.toList(),
          reason: reason,
          levelIdForSeed: 'M-POLY-20',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-14 '공통인수 인수분해'
  List<MathProblem> _generatePolynomialFactorCommon(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 70) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-14') + attempts * 103);
      final k = 2 + rng.nextInt(8);
      final a = 1 + rng.nextInt(6);
      final b = 1 + rng.nextInt(9);
      final stem = '${_formatLinear(k * a, k * b)} 를 인수분해하면?';
      final correct = '$k(${_formatLinear(a, b)})';
      if (!used.add(stem)) continue;
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: [
            '$k(${_formatLinear(a, -b)})',
            '${_xCoeff(k * a)}(x + $b)',
            '$a(${_formatLinear(k, k * b)})',
          ],
          reason:
              '두 항의 공통인수 $k를 밖으로 묶습니다.\n'
              '${_xCoeff(k * a)}÷$k=${_xCoeff(a)}, ${k * b}÷$k=$b.',
          levelIdForSeed: 'M-POLY-14',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-15 '합차공식 인수분해'
  List<MathProblem> _generatePolynomialFactorDifferenceSquares(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 70) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-15') + attempts * 107);
      final a = 2 + rng.nextInt(29);
      final stem = '${_formatQuadratic(1, 0, -a * a)} 를 인수분해하면?';
      final correct = '(x + $a)(x − $a)';
      if (!used.add(stem)) continue;
      final midA = _xCoeff(a);
      final midNegA = _xCoeff(-a);
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: ['(x − $a)²', '(x + $a)²', '(x + ${a * a})(x − 1)'],
          reason:
              '${_formatQuadratic(1, 0, -a * a)}=x²−$a² → 합차 a²−b²=(a+b)(a−b)\n'
              '→ (x+$a)(x−$a)\n\n'
              '검산 전개: x² + $midNegA + $midA − ${a * a}\n'
              '  ($midNegA+$midA=0, 가운데 사라짐)\n'
              '  = ${_formatQuadratic(1, 0, -a * a)}',
          levelIdForSeed: 'M-POLY-15',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-16 '완전제곱식 인수분해'
  List<MathProblem> _generatePolynomialFactorPerfectSquare(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 70) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-16') + attempts * 109);
      final a = 1 + rng.nextInt(30);
      final negative = rng.nextBool();
      final middle = 2 * a;
      final stem =
          '${_formatQuadratic(1, negative ? -middle : middle, a * a)} 를 인수분해하면?';
      final correct = negative ? '(x − $a)²' : '(x + $a)²';
      if (!used.add(stem)) continue;
      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: negative
              ? ['(x + $a)²', '(x − ${a * a})²', '(x − $middle)(x − $a)']
              : ['(x − $a)²', '(x + ${a * a})²', '(x + $middle)(x + $a)'],
          reason:
              '첫째항·상수항이 제곱이고, 가운데 항이 '
              '${_xCoeff(negative ? -middle : middle)} '
              '(= ${negative ? '−' : ''}2·$a·x) 이므로 완전제곱식입니다.',
          levelIdForSeed: 'M-POLY-16',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-17 '(x±a)(x±b) 인수분해 · 합과 곱'
  // 전개: (x+p)(x+q)=x²+(p+q)x+pq  →  역: 합·곱으로 p,q 찾기
  // (x−a)(x−b)=x²−(a+b)x+ab  포함
  List<MathProblem> _generatePolynomialFactorQuadratic(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    String lin(int v) => v >= 0 ? '(x+$v)' : '(x−${-v})';
    String polyOf(int p, int q) =>
        _formatQuadraticCompact(1, p + q, p * q);

    while (problems.length < count && attempts < count * 100) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-17') + attempts * 113);
      // 가중: (x+a)(x+b), (x−a)(x−b) 위주 + 혼합
      final kind = rng.nextInt(5); // 0–1 +, 2–3 −, 4 혼합
      var p = 0;
      var q = 0;
      if (kind <= 1) {
        // 둘 다 양수 → (x+a)(x+b)
        p = 1 + rng.nextInt(7);
        q = 1 + rng.nextInt(7);
        if (p == q) q = p + 1;
      } else if (kind <= 3) {
        // 둘 다 음수 → (x−a)(x−b), a,b>0
        final a = 1 + rng.nextInt(7);
        final b = 1 + rng.nextInt(7);
        p = -a;
        q = (a == b) ? -(a + 1) : -b;
      } else {
        // 이호: (x+a)(x−b)
        final a = 1 + rng.nextInt(6);
        final b = 1 + rng.nextInt(6);
        p = a;
        q = (a == b) ? -(a + 1) : -b;
      }
      if (p > q) {
        final t = p;
        p = q;
        q = t;
      }

      final sum = p + q;
      final prod = p * q;
      final poly = polyOf(p, q);
      final correct = '${lin(p)}${lin(q)}';
      final stem = '$poly 를 인수분해하면?';
      if (!used.add(stem)) continue;

      // 오답: 부호 반대, 합·곱 혼동
      final wrongs = <String>{
        '${lin(-p)}${lin(-q)}',
        '${lin(p)}${lin(-q)}',
        '${lin(sum)}${lin(prod == 0 ? 1 : prod)}',
        '(x+$sum)(x+$prod)',
        '(x-${sum.abs()})(x-${prod.abs()})',
      }..remove(correct);
      if (wrongs.length < 3) continue;

      final kindNote = (p < 0 && q < 0)
          ? '(x−a)(x−b) 꼴 (a=${-p}, b=${-q})'
          : (p > 0 && q > 0)
              ? '(x+a)(x+b) 꼴'
              : '(x+a)(x−b) 혼합 부호';

      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: wrongs.toList(),
          reason:
              '【곱셈공식 전개 → 합·곱】\n'
              '(x+p)(x+q) = x² + (p+q)x + pq\n\n'
              '이 식 $poly 에서\n'
              '  · x 계수 = 합 = $sum\n'
              '  · 상수항 = 곱 = $prod\n'
              '→ 합 $sum, 곱 $prod 인 두 수: $p, $q\n'
              '→ $correct\n'
              '($kindNote)\n\n'
              '검산: 다시 전개하면 원래 식.',
          levelIdForSeed: 'M-POLY-17',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  // M-POLY-21 'ax²+bx+c 인수분해' (a≠1)
  // (px+q)(rx+s) 전개: pr=a, qs=c, ps+qr=b
  List<MathProblem> _generatePolynomialFactorAx2BxC(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    while (problems.length < count && attempts < count * 100) {
      attempts++;
      final rng = Random(levelIdSeed('M-POLY-21') + attempts * 131);
      // (px+q)(rx+s), p,r ≥ 1, 주로 p=a 계수
      final p = 2 + rng.nextInt(3); // 2..4
      final r = 1 + rng.nextInt(2); // 1..2
      if (p * r > 6) continue; // 계수 과대 방지
      var q = rng.nextInt(7) - 3; // -3..3
      var s = rng.nextInt(7) - 3;
      if (q == 0) q = 1;
      if (s == 0) s = 2;
      final a = p * r;
      final b = p * s + q * r;
      final c = q * s;
      if (b == 0 && c == 0) continue;

      String lin(int coef, int constTerm) {
        final xPart = coef == 1
            ? 'x'
            : coef == -1
                ? '-x'
                : '${coef}x';
        if (constTerm == 0) return '($xPart)';
        if (constTerm > 0) return '($xPart+$constTerm)';
        return '($xPart${constTerm})'; // already has -
      }

      final poly = _formatQuadraticCompact(a, b, c);

      // 정답 순서: 절댓값 큰 일차 계수 먼저 (또는 p≥r)
      final f1 = lin(p, q);
      final f2 = lin(r, s);
      final correct = p >= r ? '$f1$f2' : '$f2$f1';
      final alt = p >= r ? '$f2$f1' : '$f1$f2';

      final stem = '$poly 를 인수분해하면?';
      if (!used.add(stem)) continue;

      final wrongs = <String>{
        lin(p, s) + lin(r, q),
        lin(a, c) + lin(1, b == 0 ? 1 : b),
        '(${a}x+${c.abs()})(x+1)',
        lin(p, -q) + lin(r, -s),
        alt == correct ? '(${p}x+${q + 1})(${r}x+$s)' : alt,
      }..remove(correct);
      // alt may be same as correct for order - remove if equal
      wrongs.removeWhere((w) => w == correct || w == alt && alt == correct);
      if (wrongs.length < 3) {
        wrongs.add('(${a}x+$c)(x+1)');
        wrongs.add('(x+$q)(x+$s)');
      }
      if (wrongs.length < 3) continue;

      problems.add(
        _makeMonoPolyMc(
          stem: stem,
          correct: correct,
          wrongsIn: wrongs.toList(),
          reason:
              '【ax²+bx+c 인수분해】\n'
              '$poly = (px+q)(rx+s)\n'
              '  · p·r = a = $a\n'
              '  · q·s = c = $c\n'
              '  · ps+qr = b = $b\n\n'
              '→ $correct\n'
              '검산: 전개하면 $poly',
          levelIdForSeed: 'M-POLY-21',
          idx: problems.length,
        ),
      );
    }
    return problems;
  }

  /// M-POLY-22 인수분해 종합 — 적용 순서 판정 + 묶기
  List<MathProblem> _generatePolynomialFactorToolboxFlow(int count) {
    final pool = <MathProblem>[
      _polyFactorSynthMc(
        stem: '3x² + 6x 를 인수분해하면?',
        correct: '3x(x+2)',
        wrongs: const ['3(x²+6x)', 'x(3x+6)', '3x(x+6)'],
        summary: '공통인수O 인수분해(추가)X\n'
            '1. 공통인수를 묶는다.\n'
            '2. 남은 괄호는 일차라 끝.',
        detail: '모든 항에 3과 x가 있습니다. 3x(x+2).\n'
            '양변을 x로 나누는 식이 아니므로 3x를 밖으로 뺍니다. '
            '남은 x+2는 일차라 한 번 더 쪼갤 필요가 없습니다.',
        idx: 0,
      ),
      _polyFactorSynthMc(
        stem: '2x² + 8x + 6 를 인수분해하면?',
        correct: '2(x+1)(x+3)',
        wrongs: const ['2(x+2)(x+3)', '(2x+1)(x+3)', '2(x+1)(x+6)'],
        summary: '공통인수O 합·곱가능O\n'
            '1. 공통인수를 묶는다.\n'
            '2. 인수분해를 한다.',
        detail: '숫자 2가 모든 항의 공통인수입니다. 2(x²+4x+3).\n'
            '남은 이차는 더해서 4, 곱해서 3인 1과 3.\n'
            '2(x+1)(x+3). 공통을 안 빼고 합·곱을 하면 숫자가 커집니다.',
        idx: 1,
      ),
      _polyFactorSynthMc(
        stem: '3x² − 12 를 인수분해하면?',
        correct: '3(x−2)(x+2)',
        wrongs: const ['3(x−4)(x+4)', '(3x−2)(x+2)', '3(x−12)'],
        summary: '공통인수O 합차O\n'
            '1. 공통인수를 묶는다.\n'
            '2. 제곱의 차로 쪼갠다.',
        detail: '3이 공통입니다. 3(x²−4)=3(x−2)(x+2).\n'
            '합차부터 보면 12가 제곱수가 아니라 막힙니다. 공통을 뺀 뒤 합차입니다.',
        idx: 2,
      ),
      _polyFactorSynthMc(
        stem: 'x² + 6x + 9 를 인수분해하면?',
        correct: '(x+3)²',
        wrongs: const ['(x+9)(x+1)', '(x+3)(x−3)', '(x+6)²'],
        summary: '공통인수X 완전제곱O\n'
            '1. 끝항이 제곱수인지 본다.\n'
            '2. 가운데가 2□인지 검산한다.',
        detail: '세 항에 공통 문자가 없습니다. 끝 9=3², 가운데 6=2·3이므로 (x+3)².\n'
            '합·곱으로 3과 3을 찾아도 같은 인수입니다. 가운데=2□이면 제곱으로 묶는 편이 빠릅니다.',
        idx: 3,
      ),
      _polyFactorSynthMc(
        stem: 'x² − 9 를 인수분해하면?',
        correct: '(x−3)(x+3)',
        wrongs: const ['(x−9)(x+1)', '(x−3)²', '(x+9)(x−1)'],
        summary: '공통인수X 합차O\n'
            '1. 가운데가 없고 빼기 제곱인지 본다.\n'
            '2. (차)(합)으로 쪼갠다.',
        detail: 'x²−3² 이므로 (x−3)(x+3).\n'
            'x²+9 는 합차가 아닙니다. (x−9)(x+1)은 전개하면 x²−8x−9 입니다.',
        idx: 4,
      ),
      _polyFactorSynthMc(
        stem: 'x² − 5x + 6 를 인수분해하면?',
        correct: '(x−2)(x−3)',
        wrongs: const ['(x+2)(x+3)', '(x−1)(x−6)', '(x−5)(x+6)'],
        summary: '공통인수X 합·곱가능O\n'
            '1. 합·곱으로 두 수를 찾는다.\n'
            '2. (x±□)(x±△)로 쓴다.',
        detail: '공통인수·완전제곱·합차가 아닙니다. 더해서 −5, 곱해서 6인 쌍은 −2, −3.\n'
            '(x−2)(x−3). 정수 쌍이 보이면 ac나 공식까지 가지 않습니다.',
        idx: 5,
      ),
      _polyFactorSynthMc(
        stem: '2x² + 7x + 3 를 인수분해하면?',
        correct: '(2x+1)(x+3)',
        wrongs: const ['(2x+3)(x+1)', '(2x+7)(x+3)', '(x+1)(x+3)'],
        summary: '공통인수X a≠1O\n'
            '1. ac 쌍을 찾는다.\n'
            '2. 가운데를 쪼개 묶는다.',
        detail: 'a=2이므로 c의 약수만 보면 안 됩니다. ac=6, 1+6=7.\n'
            '7x=x+6x 로 쪼개면 x(2x+1)+3(2x+1)=(2x+1)(x+3).\n'
            '감으로 (2x+3)(x+1)을 찍으면 전개가 2x²+5x+3 입니다. '
            'ac법과 맞는 감은 같은 인수입니다. ac법이 체계적이라 익혀 둡니다.',
        idx: 6,
      ),
      _polyFactorSynthMc(
        stem: 'x² + 4x − 1 를 인수분해하면? (정수 범위)',
        correct: '정수 범위에서 인수분해되지 않음',
        wrongs: const ['(x+1)(x+4)', '(x−1)(x+4)', '(x+2)²−5'],
        summary: '공통인수X 인수분해가능X\n'
            '정수 범위에서 인수분해하지 않는다.',
        detail: '더해서 4, 곱해서 −1인 정수 쌍이 없습니다. (x+1)(x+4)=x²+5x+4 입니다.\n'
            '이 단원은 여기서 멈춥니다. 해를 구하는 일은 이차방정식 종합의 완전제곱 만들기·근의 공식입니다.',
        idx: 7,
      ),
      _polyFactorSynthMc(
        stem: '4x² − 9 를 인수분해하면?',
        correct: '(2x−3)(2x+3)',
        wrongs: const ['(4x−3)(x+3)', '(2x−9)(2x+1)', '4(x−3)(x+3)'],
        summary: '공통인수X 합차O\n'
            '1. 두 제곱의 차인지 본다.\n'
            '2. (차)(합)으로 쪼갠다.',
        detail: '(2x)²−3² 이므로 (2x−3)(2x+3).\n'
            '4를 공통으로 빼면 4(x²−9/4)가 되어 이 단원 정수 연습에 맞지 않습니다. 합차로 한 줄입니다.',
        idx: 8,
      ),
      _polyFactorSynthMc(
        stem: 'x² + x + 1 를 인수분해하면? (정수 범위)',
        correct: '정수 범위에서 인수분해되지 않음',
        wrongs: const ['(x+1)²', '(x+1)(x−1)', 'x(x+1)'],
        summary: '공통인수X 인수분해가능X\n'
            '정수 범위에서 인수분해하지 않는다.',
        detail: '더해서 1, 곱해서 1인 정수 쌍이 없습니다. (x+1)²=x²+2x+1 입니다.\n'
            '억지로 쪼개지 않습니다. 이차방정식에서 근의 공식으로 넘깁니다.',
        idx: 9,
      ),
    ];
    final rng = Random(levelIdSeed('M-POLY-22') + count);
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    return [for (var i = 0; i < count; i++) shuffled[i % shuffled.length]];
  }

  MathProblem _polyFactorSynthMc({
    required String stem,
    required String correct,
    required List<String> wrongs,
    required String summary,
    required String detail,
    required int idx,
  }) {
    final rng = Random(levelIdSeed('M-POLY-22-opt') + idx * 19);
    final opts = <String>[correct, ...wrongs.take(3)];
    opts.shuffle(rng);
    final answer = opts.indexOf(correct) + 1;
    final buf = StringBuffer()..writeln(stem);
    for (var i = 0; i < opts.length; i++) {
      buf.writeln('${i + 1}. ${opts[i]}');
    }
    return MathProblem(
      question: buf.toString().trim(),
      answer: '$answer',
      explanation: DualPaneText.encode(summary, detail),
      horizontalLayout: true,
    );
  }
}

class MiddleEquationGenerator {
  MiddleEquationGenerator({Random? random}) : _random = random ?? Random();

  final Random _random;

  List<MathProblem> generate(String levelId, int count) {
    final raw = switch (levelId) {
      'M-EQ-01' => _generateNoCoefficient(count),
      'M-EQ-02' => _generateWithCoefficient(count),
      'M-EQ-03' => _generatePolynomial(count),
      'M-EQ-04' => _generateDistributiveEquation(count),
      'M-EQ-05' => _generateFractionDecimalEquation(count),
      'M-EQ-06' => _generateNumeratorPolynomialEquation(count),
      'M-EQ-07' => _generateDenominatorPolynomialEquation(count),
      'M-EQ-08' => _generateLinearSystemBasic(count),
      'M-EQ-09' => _generateLinearSystemParen(count),
      'M-EQ-10' => _generateLinearSystemFraction(count),
      'M-EQ-11' => _generateNegativeParenEquation(count),
      'M-EQ-12' => _generateSolutionCheck(count),
      'M-EQ-13' => _generateEquationWordProblem(count),
      'M-EQ-14' => _generateSpecialSolutionEquation(count),
      'M-EQ-15' => _generateProportionEquation(count),
      'M-EQ-16' => _generateLinearSystemElimination(count),
      'M-EQ-17' => _generateLinearSystemSubstitution(count),
      'M-EQ-18' => _generateAbsoluteLinearEquation(count),
      'M-INEQ-01' => _generateInequalitySigns(count),
      'M-INEQ-02' => _generateInequalityNumberLine(count),
      'M-INEQ-03' => _generateInequalityAddSubtract(count),
      'M-INEQ-04' => _generateInequalityPositiveScale(count),
      'M-INEQ-05' => _generateInequalityNegativeScale(count),
      'M-INEQ-06' => _generateInequalityXPlus(count),
      'M-INEQ-07' => _generateInequalityAx(count),
      'M-INEQ-08' => _generateInequalityAxPlus(count),
      'M-INEQ-09' => _generateInequalityBothSides(count),
      'M-INEQ-10' => _generateInequalityParentheses(count),
      'M-INEQ-11' => _generateInequalityFractions(count),
      'M-INEQ-12' => _generateInequalityGraphSolution(count),
      'M-INEQ-13' => _generateInequalityChooseFromGraph(count),
      'M-INEQ-14' => _generateInequalityIntegerCount(count),
      'M-INEQ-15' => _generateInequalityExtremeInteger(count),
      'M-INEQ-16' => _generateInequalityMinMaxApplication(count),
      'M-INEQ-17' => _generateInequalityPriceCountApplication(count),
      'M-INEQ-18' => _generateAbsoluteInequality(count),
      'M-INEQ-19' => _generateCompoundInequality(count),
      'M-QUAD-01' => _generateQuadraticIdentify(count),
      'M-QUAD-26' => _generateQuadraticIdentifyPolyEq(count),
      'M-QUAD-02' => _generateQuadraticStandardForm(count),
      'M-QUAD-03' => _generateQuadraticFactoredForm(count),
      'M-QUAD-27' => _generateQuadraticSumProductFactor(count),
      'M-QUAD-04' => _generateQuadraticCommonFactor(count),
      'M-QUAD-05' => _generateQuadraticPerfectSquareFactor(count),
      'M-QUAD-06' => _generateQuadraticDifferenceSquares(count),
      'M-QUAD-07' => _generateQuadraticSquareRoot(count),
      'M-QUAD-08' => _generateQuadraticShiftedSquareRoot(count),
      'M-QUAD-09' => _generateQuadraticCompleteSquare(count),
      'M-QUAD-10' => _generateQuadraticFormula(count),
      'M-QUAD-11' => _generateQuadraticDiscriminant(count),
      'M-QUAD-12' => _generateQuadraticParameterFromRoot(count),
      'M-QUAD-13' => _generateQuadraticRootSumProduct(count),
      'M-QUAD-14' => _generateQuadraticAreaApplication(count),
      'M-QUAD-15' => _generateQuadraticAreaVariation(count),
      'M-QUAD-16' => _generateQuadraticBorderApplication(count),
      'M-QUAD-17' => _generateQuadraticConsecutiveApplication(count),
      'M-QUAD-18' => _generateQuadraticNumberRelation(count),
      'M-QUAD-19' => _generateQuadraticSpeedApplication(count),
      'M-QUAD-20' => _generateQuadraticMotionGround(count),
      'M-QUAD-21' => _generateQuadraticMotionMaxHeight(count),
      'M-QUAD-22' => _generateQuadraticMotionGivenHeight(count),
      'M-QUAD-23' => _generateQuadraticGraphApplication(count),
      'M-QUAD-24' => _generateQuadraticMaxMinApplication(count),
      'M-QUAD-25' => _generateQuadraticContextRoot(count),
      'M-QUAD-28' => _generateQuadraticToolboxFlow(count),
      _ => const <MathProblem>[],
    };
    // 반말·유니코드 마이너스·숫자 뒤 조사를 한 번에 다듬는다 (답은 그대로).
    return [for (final p in raw) polishMiddleEquationProblem(p)];
  }

  MathProblem _ineqMc({
    required String question,
    required int answer,
    required List<String> options,
    required String explanation,
  }) {
    final four = _fourDistinctChoices(answer, options);
    final stem = StringBuffer()..writeln(question);
    for (var i = 0; i < four.options.length; i++) {
      stem.writeln('${i + 1}. ${four.options[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '${four.answer}',
      explanation: explanation,
    );
  }

  List<MathProblem> _generateInequalitySigns(int count) {
    final out = <MathProblem>[];
    final offset = _random.nextInt(13);
    for (var i = 0; i < count; i++) {
      final value = ((offset + i) % 13) - 6;
      final valueText = _uNum(value);
      if (i.isEven) {
        out.add(_ineqMc(
          question: 'x > $valueText의 뜻으로 알맞은 것은?',
          answer: 2,
          options: [
            'x는 $valueText보다 작아',
            'x는 $valueText보다 커',
            'x는 $valueText와 같아',
            'x는 $valueText 이하야',
          ],
          explanation: '부등식에서 > 는 왼쪽이 오른쪽보다 크다는 뜻이야.',
        ));
      } else {
        out.add(_ineqMc(
          question: 'x ≤ $valueText의 뜻으로 알맞은 것은?',
          answer: 4,
          options: [
            'x는 $valueText보다 커',
            'x는 $valueText 미만이야',
            'x는 $valueText와 달라',
            'x는 $valueText 이하야',
          ],
          explanation: '부등식에서 ≤ 는 왼쪽이 오른쪽보다 작거나 같다는 뜻이야.',
        ));
      }
    }
    return out;
  }

  List<MathProblem> _generateInequalityNumberLine(int count) {
    final out = <MathProblem>[];
    final offset = _random.nextInt(13);
    for (var i = 0; i < count; i++) {
      final value = ((offset + i) % 13) - 6;
      final valueText = _uNum(value);
      final open = i.isEven;
      final right = i % 4 < 2;
      final relation = right
          ? (open ? '>' : '≥')
          : (open ? '<' : '≤');
      final direction = right ? '오른쪽' : '왼쪽';
      final circle = open ? '열린' : '닫힌';
      final correct = 'x $relation $valueText';
      final alternatives = right
          ? ['x > $valueText', 'x ≥ $valueText', 'x < $valueText', 'x ≤ $valueText']
          : ['x < $valueText', 'x ≤ $valueText', 'x > $valueText', 'x ≥ $valueText'];
      out.add(_ineqMc(
        question:
            '수직선에서 $valueText에 $circle 동그라미를 그리고 $direction을 칠했어. 알맞은 부등식은?',
        answer: alternatives.indexOf(correct) + 1,
        options: alternatives,
        explanation:
            '$circle 동그라미는 $valueText${open ? '을 포함하지' : '을 포함하고'}, $direction은 $valueText${right ? '보다 큰' : '보다 작은'} 수야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityAddSubtract(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4463 = 0;
    while (out.length < count && cap4463++ < count * 50) {
      final x = _random.nextInt(13) - 6;
      final a = _random.nextInt(9) + 1;
      final right = x + a;
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 x + $a > ${_uNum(right)}의 해는?',
        answer: 1,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation:
            '양변에서 $a${_eulReul(a)} 빼면 x > $xText야. 더하기를 풀 때는 부등호 방향이 그대로야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityPositiveScale(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4481 = 0;
    while (out.length < count && cap4481++ < count * 50) {
      final a = _random.nextInt(5) + 2;
      final x = _random.nextInt(9) - 4;
      final right = a * x;
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 ${_coefX(a)} < ${_uNum(right)}의 해는?',
        answer: 2,
        options: [
          'x > $xText',
          'x < $xText',
          'x > ${_uNum(right + a)}',
          'x < ${_uNum(right - a)}',
        ],
        explanation:
            '양변을 양수 $a${_euro(a)} 나누면 부등호 방향은 그대로야. 따라서 x < $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityNegativeScale(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4504 = 0;
    while (out.length < count && cap4504++ < count * 50) {
      final a = -(_random.nextInt(5) + 2);
      final x = _random.nextInt(9) - 4;
      final right = a * x;
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 ${_coefX(a)} < ${_uNum(right)}의 해는?',
        answer: 1,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation:
            '양변을 음수 ${_uNum(a)}${_euro(a)} 나누면 부등호 방향이 바뀌어. 따라서 x > $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityXPlus(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4522 = 0;
    while (out.length < count && cap4522++ < count * 50) {
      final a = _random.nextInt(11) - 5;
      final x = _random.nextInt(11) - 5;
      final right = x + a;
      final left = a == 0
          ? 'x'
          : a > 0
              ? 'x + $a'
              : 'x − ${-a}';
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 $left ≥ ${_uNum(right)}의 해는?',
        answer: 3,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation: '상수항을 이항하면 x ≥ $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityAx(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4544 = 0;
    while (out.length < count && cap4544++ < count * 50) {
      final a = _random.nextInt(6) + 2;
      final x = _random.nextInt(9) - 4;
      final right = a * x;
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 ${_coefX(a)} ≥ ${_uNum(right)}의 해는?',
        answer: 3,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation: '양변을 양수 $a${_euro(a)} 나누면 x ≥ $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityAxPlus(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4561 = 0;
    while (out.length < count && cap4561++ < count * 50) {
      final a = _random.nextInt(5) + 2;
      final b = _random.nextInt(9) - 4;
      final x = _random.nextInt(9) - 4;
      final right = a * x + b;
      final left = b == 0
          ? _coefX(a)
          : b > 0
              ? '${_coefX(a)} + $b'
              : '${_coefX(a)} − ${-b}';
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 $left > ${_uNum(right)}의 해는?',
        answer: 1,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation: '상수항을 이항한 뒤 양수 $a${_euro(a)} 나누면 x > $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityBothSides(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4584 = 0;
    while (out.length < count && cap4584++ < count * 50) {
      final a = _random.nextInt(5) + 3;
      final c = _random.nextInt(a - 1) + 1;
      final x = _random.nextInt(9) - 4;
      final b = _random.nextInt(9) - 4;
      final d = (a - c) * x + b;
      String side(int coef, int constant) {
        final head = _coefX(coef);
        if (constant == 0) return head;
        if (constant > 0) return '$head + $constant';
        return '$head − ${-constant}';
      }

      final xText = _uNum(x);
      final gap = a - c;
      out.add(_ineqMc(
        question: '부등식 ${side(a, b)} > ${side(c, d)}의 해는?',
        answer: 1,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation:
            'x항을 한쪽으로 모으면 ${_coefX(gap)} > ${_uNum(d - b)}야. 양수 $gap${_euro(gap)} 나누면 x > $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityParentheses(int count) {
    final out = <MathProblem>[];
    const ops = ['<', '>', '≤', '≥'];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4613 = 0;
    while (out.length < count && cap4613++ < count * 50) {
      final a = _random.nextInt(4) + 2;
      var b = _random.nextInt(7) - 3;
      if (b == 0) b = 2;
      final x = _random.nextInt(9) - 4;
      final op = ops[_random.nextInt(ops.length)];
      final right = a * (x + b);
      final product = a * b;
      final moved = right - product;
      final xText = _uNum(x);
      final options = [for (final o in ops) 'x $o $xText'];
      final move = product > 0
          ? '양변에서 $product${_eulReul(product)} 빼면'
          : '양변에 ${-product}${_eulReul(-product)} 더하면';
      out.add(_ineqMc(
        question: '부등식 $a(x${_sgnTerm(b)}) $op ${_uNum(right)}의 해는?',
        answer: ops.indexOf(op) + 1,
        options: options,
        explanation: _simpleDual(
          '분배법칙 a(x + b) = ax + ab · 양변을 양수로 나누면 부등호 방향은 그대로',
          ['분배법칙으로 괄호 풀기', '상수항을 우변으로 옮기기', 'x의 계수(양수)로 나누기'],
          [
            '① 분배법칙으로 괄호를 풀면 ${a}x${_sgnTerm(product)} $op ${_uNum(right)}야.',
            '② $move ${a}x $op ${_uNum(moved)}야.',
            '③ 양변을 양수 $a${_euro(a)} 나누면 부등호 방향은 그대로라서 x $op $xText야.',
          ],
        ),
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityFractions(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4647 = 0;
    while (out.length < count && cap4647++ < count * 50) {
      final denominator = _random.nextBool() ? 2 : 3;
      // x/denominator + constant ≥ right 꼴로 만들고, x를
      // denominator의 배수로 골라 실제 해가 x ≥ x가 되게 한다.
      final x = denominator * (_random.nextInt(5) - 2);
      final constant = _random.nextInt(5) + 1;
      final right = x ~/ denominator + constant;
      final xText = _uNum(x);
      out.add(_ineqMc(
        question: '부등식 x/$denominator + $constant ≥ ${_uNum(right)}의 해는?',
        answer: 3,
        options: ['x > $xText', 'x < $xText', 'x ≥ $xText', 'x ≤ $xText'],
        explanation:
            '상수항을 이항하면 x/$denominator ≥ ${_uNum(right - constant)}야. '
            '양변에 양수 $denominator${_eulReul(denominator)} 곱하면 x ≥ $xText야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityGraphSolution(int count) {
    final out = <MathProblem>[];
    final offset = _random.nextInt(13);
    const relations = ['>', '≥', '<', '≤'];
    const descriptions = [
      '열린 동그라미, 오른쪽',
      '닫힌 동그라미, 오른쪽',
      '열린 동그라미, 왼쪽',
      '닫힌 동그라미, 왼쪽',
    ];
    for (var i = 0; i < count; i++) {
      final value = ((offset + i) % 13) - 6;
      final valueText = _uNum(value);
      final relationIndex = i % relations.length;
      final relation = relations[relationIndex];
      out.add(_ineqMc(
        question: 'x $relation $valueText의 해를 수직선으로 나타낸 것으로 알맞은 것은?',
        answer: relationIndex + 1,
        options: [
          '$valueText ${descriptions[0]}',
          '$valueText ${descriptions[1]}',
          '$valueText ${descriptions[2]}',
          '$valueText ${descriptions[3]}',
        ],
        explanation:
            '$relation은 기준값을 ${relationIndex.isOdd ? '포함하고' : '포함하지 않고'} '
            '${relationIndex < 2 ? '오른쪽' : '왼쪽'}을 나타내.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityChooseFromGraph(int count) {
    final out = <MathProblem>[];
    final offset = _random.nextInt(13);
    const relations = ['>', '≥', '<', '≤'];
    const descriptions = [
      '열린 동그라미, 오른쪽',
      '닫힌 동그라미, 오른쪽',
      '열린 동그라미, 왼쪽',
      '닫힌 동그라미, 왼쪽',
    ];
    for (var i = 0; i < count; i++) {
      final value = ((offset + i) % 13) - 6;
      final valueText = _uNum(value);
      final relationIndex = i % relations.length;
      final relation = relations[relationIndex];
      out.add(_ineqMc(
        question:
            '수직선에서 $valueText에 ${descriptions[relationIndex]}이야. 알맞은 부등식은?',
        answer: relationIndex + 1,
        options: [
          'x ${relations[0]} $valueText',
          'x ${relations[1]} $valueText',
          'x ${relations[2]} $valueText',
          'x ${relations[3]} $valueText',
        ],
        explanation:
            '${descriptions[relationIndex]}은 x $relation $valueText를 뜻해.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityIntegerCount(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4733 = 0;
    while (out.length < count && cap4733++ < count * 50) {
      final lower = _random.nextInt(5) - 4;
      final upper = lower + _random.nextInt(6) + 4;
      final answer = upper - lower;
      out.add(_ineqMc(
        question:
            '${_uNum(lower)} < x ≤ ${_uNum(upper)}${_eulReul(upper)} 만족하는 정수 x의 개수는?',
        answer: 2,
        options: ['${answer - 1}개', '$answer개', '${answer + 1}개', '${answer + 2}개'],
        explanation:
            '부등식 ${_uNum(lower)} < x ≤ ${_uNum(upper)}${_eulReul(upper)} 만족하는 정수는 ${_uNum(lower + 1)}부터 ${_uNum(upper)}까지라서 $answer개야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityExtremeInteger(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4751 = 0;
    while (out.length < count && cap4751++ < count * 50) {
      final bound = _random.nextInt(9) - 2;
      final askGreatest = _random.nextBool();
      final answer = askGreatest ? bound - 1 : bound + 1;
      final options = askGreatest
          ? ['$answer', '$bound', '${answer - 1}', '${bound + 1}']
          : ['$answer', '$bound', '${answer + 1}', '${bound - 1}'];
      final boundText = _uNum(bound);
      final answerText = _uNum(answer);
      out.add(_ineqMc(
        question: askGreatest
            ? 'x < $boundText${_eulReul(bound)} 만족하는 가장 큰 정수는?'
            : 'x > $boundText${_eulReul(bound)} 만족하는 가장 작은 정수는?',
        answer: 1,
        options: [for (final option in options) _uNum(int.parse(option))],
        explanation: askGreatest
            ? '부등식 x < $boundText에서, $boundText보다 작은 정수 중 가장 큰 수는 $answerText야.'
            : '부등식 x > $boundText에서, $boundText보다 큰 정수 중 가장 작은 수는 $answerText야.',
      ));
    }
    return out;
  }

  /// 금액에 천 단위 쉼표를 붙인다 (예: 4000 → 4,000).
  String _wonText(int value) {
    final digits = value.abs().toString();
    final buf = StringBuffer(value < 0 ? '−' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  List<MathProblem> _generateInequalityMinMaxApplication(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4787 = 0;
    while (out.length < count && cap4787++ < count * 50) {
      final unit = (_random.nextInt(5) + 2) * 1000;
      final countMax = _random.nextInt(5) + 4;
      final remainder = (_random.nextInt(9) + 1) * 100;
      final budget = unit * countMax + remainder;
      out.add(_ineqMc(
        question:
            '한 개에 ${_wonText(unit)}원인 물건을 사는데 예산이 ${_wonText(budget)}원 이하야. 최대 몇 개를 살 수 있을까?',
        answer: 3,
        options: [
          '${countMax - 2}개',
          '${countMax - 1}개',
          '$countMax개',
          '${countMax + 1}개',
        ],
        explanation:
            '${unit}x ≤ $budget이야. $unit × $countMax = ${unit * countMax}이고 남는 돈은 $remainder원이라서 x ≤ $countMax야. 따라서 최대 $countMax개야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateInequalityPriceCountApplication(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4811 = 0;
    while (out.length < count && cap4811++ < count * 50) {
      final fixed = (_random.nextInt(4) + 1) * 1000;
      final unit = (_random.nextInt(4) + 2) * 1000;
      final over = _random.nextInt(4) + 3;
      final target = fixed + unit * over;
      final answer = over + 1;
      out.add(_ineqMc(
        question:
            '기본요금 ${_wonText(fixed)}원에 1개당 ${_wonText(unit)}원이 더해져. 총액이 ${_wonText(target)}원보다 크려면 최소 몇 개가 필요할까?',
        answer: 2,
        options: [
          '${answer - 1}개',
          '$answer개',
          '${answer + 1}개',
          '${answer + 2}개',
        ],
        explanation:
            '$fixed + ${unit}x > $target이야. 양변에서 $fixed${_eulReul(fixed)} 빼면 ${unit}x > ${unit * over}야. '
            '양수 $unit${_euro(unit)} 나누면 x > $over야. 따라서 최소 $answer개야.',
      ));
    }
    return out;
  }

  List<MathProblem> _cycleQuad(int count, String seed, List<MathProblem> pool) {
    final rng =
        Random(seed.codeUnits.fold(0, (a, b) => a + b) + _random.nextInt(9999));
    final shuffled = List<MathProblem>.from(pool)..shuffle(rng);
    return [for (var i = 0; i < count; i++) shuffled[i % shuffled.length]];
  }

  MathProblem _quadMc({
    required String question,
    required int answer,
    required List<String> options,
    required String explanation,
  }) {
    final four = _fourDistinctChoices(answer, options);
    final stem = StringBuffer()..writeln(question);
    for (var i = 0; i < four.options.length; i++) {
      stem.writeln('${i + 1}. ${four.options[i]}');
    }
    return MathProblem(
      question: stem.toString().trim(),
      answer: '${four.answer}',
      explanation: explanation,
    );
  }

  /// 1부터 세는 정답 번호와 보기에서, 서로 다른 4개를 다시 뽑는다.
  ({List<String> options, int answer}) _fourDistinctChoices(
    int answer,
    List<String> options,
  ) {
    if (answer < 1 || answer > options.length) {
      throw ArgumentError(
        '객관식 정답 번호가 보기 범위를 벗어났어: $answer / ${options.length}',
      );
    }
    final correct = options[answer - 1];
    final four = _distinctQuadMcOptions(
      correct,
      [for (final option in options) if (option != correct) option],
      _random,
    );
    return (options: four, answer: four.indexOf(correct) + 1);
  }

  /// 0이면 빈 문자열, 아니면 ' + 3' / ' − 3'.
  /// 적용공식·풀이 순서·이 문제 풀이를 갖춘 표준 DualPane 해설.
  String _simpleDual(String formula, List<String> steps, List<String> solution) {
    final order = [
      for (var i = 0; i < steps.length; i++) '${i + 1}. ${steps[i]}',
    ].join('\n');
    return DualPaneText.encode(
      '【적용공식】\n$formula\n\n【풀이 순서】\n$order',
      '【상세 해설】 단계적으로 해결하기\n[적용공식]\n$formula\n\n'
          '【이 문제 풀이】\n${solution.join('\n')}',
    );
  }

  String _sgnTerm(int value) =>
      value == 0 ? '' : value > 0 ? ' + $value' : ' − ${-value}';

  /// 음수는 괄호로 감싼다: (−3)
  String _paren(int value) => value < 0 ? '(${_uNum(value)})' : '$value';

  /// 화면용 정수. 음수는 유니코드 마이너스.
  String _uNum(int value) => value < 0 ? '−${-value}' : '$value';

  bool _digitBatchim(int n) {
    const batchim = {0, 1, 3, 6, 7, 8};
    return batchim.contains(n.abs() % 10);
  }

  String _iGa(int n) => _digitBatchim(n) ? '이' : '가';

  String _eulReul(int n) => _digitBatchim(n) ? '을' : '를';

  /// 1·7·8(일·칠·팔)은 ㄹ 받침이라 '로'.
  String _euro(int n) => const {0, 3, 6}.contains(n.abs() % 10) ? '으로' : '로';

  String _iya(int n) => _digitBatchim(n) ? '이야' : '야';

  String _inikka(int n) => _digitBatchim(n) ? '이니까' : '니까';

  String _coefX(int coef) {
    if (coef == 1) return 'x';
    if (coef == -1) return '−x';
    return '${_uNum(coef)}x';
  }

  List<MathProblem> _generateQuadraticIdentify(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4926 = 0;
    while (out.length < count && cap4926++ < count * 50) {
      final b = _random.nextInt(19) - 9;
      final c = _random.nextInt(25) - 12;
      final correct = '${_fmtQuadPoly(1, b, c)} = 0';
      if (!seen.add(correct)) continue;

      final linear = 'x ${b.isNegative ? '+' : '−'} ${_uNum(b.abs() + 1)} = 0';
      final rational = '1/x = ${_uNum((c.abs() % 5) + 1)}';
      final cubic = 'x³ ${c.isNegative ? '+' : '−'} ${_uNum(c.abs() + 1)} = 0';
      final options = [correct, linear, rational, cubic];
      out.add(_quadMc(
        question: '다음 중 이차방정식인 것은?',
        answer: 1,
        options: options,
        explanation: '정리한 식의 최고차항이 x²이고 그 계수가 0이 아니면 이차방정식이야.\n'
            '$correct는 x²항이 남아서 이차방정식이고, 나머지는 각각 일차식·분수식·삼차식이야.',
      ));
    }
    return out;
  }

  /// 다항식=다항식 꼴에서 이차방정식 구분 (M-QUAD-26)
  List<MathProblem> _generateQuadraticIdentifyPolyEq(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4951 = 0;
    while (out.length < count && cap4951++ < count * 50) {
      final p = _random.nextInt(8) + 1;
      final q = _random.nextInt(8) + 1;
      final right = _random.nextInt(7) + 1;
      final correct = '(x−$p)(x−$q)=$right';
      if (!seen.add(correct)) continue;
      out.add(_quadMc(
        question: '다음 중 정리하면 이차방정식이 되는 것은?',
        answer: 1,
        options: [
          correct,
          '${p + q}x=${p * q + right}',
          '1/(x−$p)=$q',
          'x³−$right=0',
        ],
        explanation: '$correct를 전개하고 한쪽으로 모으면 '
            'x²−${p + q}x+${p * q - right}=0이야. 최고차항이 x²로 남으니 이차방정식이야.',
      ));
    }
    return out;
  }

  /// 식을 전개하기: (인수)(인수)=상수 → 이차식=상수
  List<MathProblem> _generateQuadraticStandardForm(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap4976 = 0;
    while (out.length < count && cap4976++ < count * 50) {
      final kind = _random.nextInt(3);
      if (kind == 0) {
        final p = _random.nextInt(5) + 1;
        final q = _random.nextInt(5) + 1;
        final r = _random.nextInt(8); // 0 포함
        final sum = p + q;
        final prod = p * q;
        final left = _fmtQuadPoly(1, -sum, prod);
        final correct = '$left = $r';
        out.add(_quadMc(
          question: '(x-$p)(x-$q)=$r 을 전개한 것은?',
          answer: 1,
          options: [
            correct,
            '${_fmtQuadPoly(1, sum, prod)} = $r',
            '${_fmtQuadPoly(1, -sum, -prod)} = $r',
            '${_fmtQuadPoly(1, -prod, sum)} = $r',
          ],
          explanation:
              '(x-$p)(x-$q) = x²-(p+q)x+pq = x²-${sum}x+$prod\n'
              '우변 $r 은 그대로 둡니다.\n'
              '→ $correct\n'
              '※ 꼭 =0 꼴로 옮기지 않아도 전개 결과를 쓸 수 있습니다.',
        ));
      } else if (kind == 1) {
        final p = _random.nextInt(6) + 1;
        final r = _random.nextInt(6) + 1;
        final left = _fmtQuadPoly(1, -p, 0);
        final correct = '$left = $r';
        out.add(_quadMc(
          question: 'x(x-$p)=$r 을 전개한 것은?',
          answer: 1,
          options: [
            correct,
            '${_fmtQuadPoly(1, p, 0)} = $r',
            '${_fmtQuadPoly(1, -p, p)} = $r',
            'x² = $r',
          ],
          explanation: 'x(x-$p)=x²-${p}x → $correct',
        ));
      } else {
        final p = _random.nextInt(4) + 1;
        final r = _random.nextInt(9) + 1;
        final minus = _random.nextBool();
        final stem = minus ? '(x-$p)²=$r' : '(x+$p)²=$r';
        final b = minus ? -2 * p : 2 * p;
        final c = p * p;
        final left = _fmtQuadPoly(1, b, c);
        final correct = '$left = $r';
        out.add(_quadMc(
          question: '$stem 을 전개한 것은?',
          answer: 1,
          options: [
            correct,
            '${_fmtQuadPoly(1, -b, c)} = $r',
            '${_fmtQuadPoly(1, b, -c)} = $r',
            '${_fmtQuadPoly(1, b, 0)} = $r',
          ],
          explanation: minus
              ? '(x-a)²=x²-2ax+a² → a=$p → $correct'
              : '(x+a)²=x²+2ax+a² → a=$p → $correct',
        ));
      }
    }
    return out;
  }

  /// 이차 다항식 표기 (a≠0, b·c=0이면 항 생략)
  String _fmtQuadPoly(int a, int b, int c) {
    if (a == 0) return '0';
    final parts = <String>[];
    if (a == 1) {
      parts.add('x²');
    } else if (a == -1) {
      parts.add('-x²');
    } else {
      parts.add('${a}x²');
    }
    if (b != 0) {
      final ab = b.abs();
      final x = ab == 1 ? 'x' : '${ab}x';
      parts.add(b > 0 ? '+ $x' : '- $x');
    }
    if (c != 0) {
      parts.add(c > 0 ? '+ $c' : '- ${c.abs()}');
    }
    return parts.join(' ');
  }

  /// 인수분해형 (x−p)(x−q)=0 · x(x−p)=0 · x²=0
  ///
  /// p=q(중근)·한 근이 0·x²=0 일 때 보기가 겹치지 않도록 유형별로 생성.
  List<MathProblem> _generateQuadraticFactoredForm(int count) {
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 30) {
      guard++;
      final kind = _random.nextInt(10);
      late final String question;
      late final String correct;
      late final List<String> distractors;
      late final String explanation;

      if (kind == 0) {
        // x² = 0 → 중근 0 (보기에 "x=0" / "x=0, 0" / "x=0만" 이 동시에 있으면 중복 정답)
        question = 'x²=0의 해는?';
        correct = 'x=0 (중근)';
        distractors = [
          'x=1',
          'x=-1',
          'x=±1',
          '해 없음',
          'x=2',
          'x=0, 1',
        ];
        explanation =
            'x²=0 은 x·x=0 이므로 x=0 또는 x=0\n'
            '→ 해는 x=0 (중근, 한 값)입니다.\n'
            '서로 다른 두 근이 아니라 같은 근이 두 번인 경우입니다.';
      } else if (kind == 1) {
        // x(x−p)=0 → 0과 p (p≠0)
        final p = _random.nextInt(6) + 1;
        question = 'x(x-$p)=0의 해는?';
        correct = 'x=0, $p';
        distractors = [
          'x=0, -$p',
          'x=$p만',
          'x=0만',
          'x=-$p만',
          'x=$p, ${p + 1}',
          'x=0, ${p + 1}',
        ];
        explanation =
            'x(x-$p)=0 이므로 x=0 또는 x-$p=0\n'
            '→ x=0 또는 x=$p\n'
            '공통인수 x 때문에 0이 반드시 한 해입니다.';
      } else if (kind == 2) {
        // 중근 (p=q ≠ 0): (x−p)²=0
        final p = _random.nextInt(6) + 1;
        question = '(x-$p)²=0의 해는?';
        correct = 'x=$p (중근)';
        distractors = [
          'x=-$p (중근)',
          'x=$p, ${p + 1}',
          'x=0, $p',
          'x=±$p',
          '해 없음',
          'x=${p + 1}',
        ];
        explanation =
            '(x-$p)(x-$p)=0 이므로 x-$p=0 (두 번)\n'
            '→ 해는 x=$p (중근) 한 값입니다.\n'
            'x=$p, $p 처럼 같은 수를 두 번 쓸 필요 없이 중근 하나로 씁니다.';
      } else {
        // 서로 다른 두 근 p, q (둘 다 0 아님)
        var p = _random.nextInt(6) + 1;
        var q = _random.nextInt(6) + 1;
        if (p == q) {
          q = p == 6 ? p - 1 : p + 1;
        }
        // 보기 표기는 작은 수 먼저 (정답 문자열 일관)
        final lo = p < q ? p : q;
        final hi = p < q ? q : p;
        question = '(x-$p)(x-$q)=0의 해는?';
        correct = 'x=$lo, $hi';
        distractors = [
          'x=-$lo, -$hi',
          'x=$lo만',
          'x=$hi만',
          'x=-$lo, $hi',
          'x=$lo, -$hi',
          'x=0, $lo',
          'x=$lo, ${hi + 1}',
        ];
        explanation =
            '인수분해형 (x-$p)(x-$q)=0의 해를 구하는 핵심:\n'
            '두 수의 곱이 0이 되려면 적어도 하나는 0이어야 합니다.\n'
            '따라서 x-$p=0 또는 x-$q=0\n'
            '→ x=$p 또는 x=$q 가 해입니다.\n'
            "이 원리를 '곱이 0이면 ~'이라고 외워두세요!";
      }

      final options = _distinctQuadMcOptions(correct, distractors, _random);
      final answer = options.indexOf(correct) + 1;
      if (answer < 1) continue;
      // 보기 4개가 모두 서로 다른지 재확인
      if (options.toSet().length != options.length) continue;

      out.add(_quadMc(
        question: question,
        answer: answer,
        options: options,
        explanation: explanation,
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticCommonFactor(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap5178 = 0;
    while (out.length < count && cap5178++ < count * 50) {
      final factor = _random.nextInt(6) + 1;
      final root = _random.nextInt(15) + 1;
      final question = '${factor}x² + ${factor * root}x = 0의 해는?';
      if (!seen.add(question)) continue;
      final correct = 'x=0, −$root';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [
          correct,
          'x=0, $root',
          'x=$root만',
          'x=−$root만',
        ],
        explanation: '${factor}x² + ${factor * root}x = ${factor}x(x+$root)=0이야.\n'
            '곱이 0이 되려면 x=0 또는 x+$root=0이므로 x=0, −$root야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticPerfectSquareFactor(int count) {
    final rng = Random('M-QUAD-05'.hashCode ^ _random.nextInt(9999));
    final out = <MathProblem>[];
    var i = 0;
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final a = (i % 50) - 10;
      i++;
      final b = 2 * a;
      final c = a * a;
      final eq = _fmtQuadStandard(b, c);
      final root = -a;
      // x²=0(중근 0): "x=0" / "x=0, 0" / "x=0만" 동시 출제 금지
      final correct = a == 0 ? 'x=0 (중근)' : 'x=$root';
      final distractors = a == 0
          ? ['x=1', 'x=-1', '해 없음', 'x=2', 'x=-2', 'x=±1', 'x=0, 1']
          : [
              'x=$a',
              'x=±${a.abs()}',
              '해 없음',
              'x=${root + 1}',
              'x=${root - 1}',
              'x=${root + 2}',
              if (root != 0) 'x=0, $root',
            ];
      final options = _distinctQuadMcOptions(correct, distractors, rng);
      final answer = options.indexOf(correct) + 1;
      if (answer < 1 || options.toSet().length != 4) continue;
      final poly = eq.replaceAll(' = 0', '');
      final explanation = a == 0
          ? 'x² = 0 이므로 x=0 (중근)입니다.\n'
              '같은 근이 두 번이어도 답은 x=0 한 값으로 씁니다.'
          : '$poly = ${_binomialSquared(a)} = 0이므로 $correct입니다.';
      out.add(_quadMc(
        question: '$eq의 해는?',
        answer: answer,
        options: options,
        explanation: explanation,
      ));
    }
    return out;
  }

  String _fmtQuadStandard(int b, int c) {
    var bb = '';
    if (b != 0) {
      final s = b > 0 ? '+' : '-';
      final ab = b.abs();
      bb = ' $s ${ab == 1 ? '' : ab}x';
    }
    var cc = '';
    if (c != 0) {
      final s = c > 0 ? '+' : '-';
      cc = ' $s ${c.abs()}';
    }
    var s = 'x²$bb$cc = 0'.replaceAll('  ', ' ').replaceAll('+ -', '- ').trim();
    if (s.startsWith('+')) s = s.substring(1);
    return s;
  }

  String _binomialSquared(int a) {
    if (a == 0) return '0²';
    return a > 0 ? '(x+$a)²' : '(x$a)²';
  }

  List<String> _distinctQuadMcOptions(
    String correct,
    List<String> candidates,
    Random rng,
  ) {
    final seen = <String>{correct};
    final res = <String>[correct];
    final shuffled = List<String>.from(candidates)..shuffle(rng);
    for (final c in shuffled) {
      final t = c.trim();
      if (t.isNotEmpty && !seen.contains(t)) {
        seen.add(t);
        res.add(t);
        if (res.length == 4) break;
      }
    }
    var k = 0;
    while (res.length < 4) {
      final fb = 'x=${k + 20}';
      if (!seen.contains(fb)) {
        seen.add(fb);
        res.add(fb);
      }
      k++;
    }
    res.shuffle(rng);
    return res;
  }

  /// 양의 정수 최대공약수
  int _posGcd(int a, int b) {
    var x = a.abs();
    var y = b.abs();
    if (x == 0 && y == 0) return 1;
    while (y != 0) {
      final t = y;
      y = x % y;
      x = t;
    }
    return x == 0 ? 1 : x;
  }

  /// 기약분수 p/q 를 문자열로 (q=1 이면 정수)
  String _fmtReducedFrac(int p, int q) {
    if (q == 0) return '?';
    if (q < 0) {
      p = -p;
      q = -q;
    }
    final g = _posGcd(p, q);
    p ~/= g;
    q ~/= g;
    if (q == 1) return '$p';
    return '$p/$q';
  }

  /// 합차 해 표기 x=±(기약 p/q)
  String _fmtPmRoot(int p, int q) {
    final s = _fmtReducedFrac(p, q);
    return 'x=±$s';
  }

  /// 합차 객관식 오답: 수치 ± 표기만 (±k, ±p/q). '~만'·'해 없음' 미사용.
  List<String> _diffSquaresNumericDistractors({
    required int num,
    required int den,
    required Random rng,
  }) {
    final correct = _fmtPmRoot(num, den);
    final cands = <String>{
      // 흔한 실수: 상수항 그대로, 계수 혼동, 부호·약분 실수
      _fmtPmRoot(num * den, 1),
      _fmtPmRoot(num * num, 1),
      _fmtPmRoot(den * den, 1),
      _fmtPmRoot(num + 1, den),
      _fmtPmRoot((num - 1).abs().clamp(1, 99), den),
      _fmtPmRoot(num, (den + 1).clamp(1, 99)),
      if (den > 1) _fmtPmRoot(num, den - 1),
      if (den > 1) _fmtPmRoot(den, num == 0 ? 1 : num), // 분자·분모 뒤바꿈
      _fmtPmRoot(num + den, den),
      _fmtPmRoot(num * 2, den),
      if (den > 1) _fmtPmRoot(num * 2, den * 2), // 비약분 동치일 수 있음 → 아래에서 제거
      _fmtPmRoot(num + 2, 1),
      _fmtPmRoot((num + den).clamp(1, 30), 1),
      _fmtPmRoot(num, 1),
      _fmtPmRoot(den, 1),
    };
    cands.remove(correct);
    // 정답과 동일 값(약분 후) 제거
    final list = cands.where((s) => s != correct).toList()..shuffle(rng);
    return list;
  }

  /// (a+b)(a−b)=a²−b² 합차 인수분해형 (최대 50문항 다양성)
  ///
  /// · 정수 계수: x²−k²=0, a²x²−b²=0 (답은 항상 기약)
  /// · 10번 이후: 분수 계수 (1/4, 1/9 등 완전제곱 분수 → 근이 유리수)
  /// · 보기는 모두 수치 형태 x=±… 만 사용 ('~만', '해 없음' 제외)
  List<MathProblem> _generateQuadraticDifferenceSquares(int count) {
    final rng = Random('M-QUAD-06'.hashCode ^ _random.nextInt(9999));
    final out = <MathProblem>[];
    // 완전제곱 분수 분자·분모 후보 (√가 유리)
    const sqNums = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      final index = out.length; // 0-based; 10번 이후 = index >= 10
      final allowFrac = index >= 10;

      late final String question;
      late final String correct;
      late List<String> distractors;
      late final String explanation;

      // 유형 가중치
      final roll = rng.nextInt(allowFrac ? 10 : 6);
      if (roll <= 2) {
        // ① x² − k² = 0 → x = ±k  (k≥1)
        final k = 1 + rng.nextInt(15); // 1..15 (k=1 → x²−1=0)
        question = 'x²-${k * k}=0의 해는?';
        correct = _fmtPmRoot(k, 1);
        // 상수항을 근으로 오해하는 보기 + 수치 오답
        distractors = [
          _fmtPmRoot(k * k, 1),
          ..._diffSquaresNumericDistractors(num: k, den: 1, rng: rng),
        ];
        explanation =
            'A²−B²=(A−B)(A+B)\n'
            'x²-${k * k}=(x-$k)(x+$k)=0\n'
            '→ x=$k 또는 x=${-k}\n'
            '→ $correct\n'
            '※ 상수항 ${k * k} 자체를 근으로 쓰면 안 됩니다 (√${k * k}=$k).';
      } else if (roll <= 5) {
        // ② a²x² − b² = 0 → x = ±b/a (기약)
        // 예: 9x²−9=0 → a=3,b=3 → x=±1 (±3/3 아님)
        var a = 1 + rng.nextInt(8); // 1..8
        var b = 1 + rng.nextInt(12); // 1..12
        // a=1 은 유형①과 겹치므로 가끔만
        if (a == 1 && rng.nextBool()) a = 2 + rng.nextInt(5);
        final aa = a * a;
        final bb = b * b;
        question = '${aa}x²-$bb=0의 해는?';
        correct = _fmtPmRoot(b, a);
        final red = _fmtReducedFrac(b, a);
        distractors = [
          _fmtPmRoot(a, b), // 분자·분모 뒤바꿈
          _fmtPmRoot(b, 1),
          _fmtPmRoot(a, 1),
          _fmtPmRoot(aa, 1),
          _fmtPmRoot(bb, 1),
          _fmtPmRoot(b + a, a),
          _fmtPmRoot(b, a + 1),
          ..._diffSquaresNumericDistractors(num: b, den: a, rng: rng),
        ];
        explanation = a == b && a > 1
            ? '${aa}x²-$bb=0\n'
                '(${a}x)²−$b²=0  또는  $aa(x²−1)=0\n'
                '(${a}x-$b)(${a}x+$b)=0\n'
                '→ ${a}x=±$b → x=±$red\n'
                '→ $correct  (약분! ±$b/$a = ±$red)'
            : a == 1
                ? 'x²-$bb=(x-$b)(x+$b)=0\n'
                    '→ $correct'
                : '(${a}x)²−$b²=(${a}x-$b)(${a}x+$b)=0\n'
                '→ ${a}x=±$b\n'
                '→ $correct'
                    '${_posGcd(a, b) > 1 ? '  (약분 적용)' : ''}';
      } else if (allowFrac && roll <= 7) {
        // ③ x² − (p/q)² = 0  →  x² − p²/q² = 0  → x=±p/q
        // 분수 상수항, 계수는 1 (완전제곱 분수)
        var p = sqNums[rng.nextInt(sqNums.length)];
        var q = sqNums[rng.nextInt(sqNums.length)];
        if (q == 1) q = 2 + rng.nextInt(5); // 진짜 분수 유도
        final g = _posGcd(p, q);
        p ~/= g;
        q ~/= g;
        if (q == 1) {
          // 정수가 되면 유형①로 폴백
          continue;
        }
        final pp = p * p;
        final qq = q * q;
        // 괄호로 x²-1/4 와 (x²-1)/4 혼동 방지
        question = 'x²-($pp/$qq)=0의 해는?';
        correct = _fmtPmRoot(p, q);
        distractors = [
          _fmtPmRoot(q, p),
          _fmtPmRoot(pp, qq),
          _fmtPmRoot(p, 1),
          _fmtPmRoot(q, 1),
          _fmtPmRoot(p + 1, q),
          _fmtPmRoot(p, q + 1),
          ..._diffSquaresNumericDistractors(num: p, den: q, rng: rng),
        ];
        explanation =
            'x² − ($p/$q)² = 0\n'
            'x² − $pp/$qq = 0\n'
            '(x − $p/$q)(x + $p/$q) = 0\n'
            '→ x = ±$p/$q\n'
            '→ $correct\n'
            '※ $pp/$qq 는 ($p/$q)² 이므로 근은 ±√($pp/$qq)=±$p/$q (유리수).';
      } else if (allowFrac) {
        // ④ (m/n)² x² − (p/q)² = 0 → x = ± (p/q)·(n/m) = ±(pn)/(qm)
        // 예: (1/4)x² − 1/9 = 0 → (x/2)² − (1/3)² → x/2=±1/3 → x=±2/3
        var m = sqNums[rng.nextInt(sqNums.length)];
        var n = sqNums[rng.nextInt(sqNums.length)];
        var p = sqNums[rng.nextInt(sqNums.length)];
        var q = sqNums[rng.nextInt(sqNums.length)];
        if (n == 1 && m == 1) n = 2;
        // 기약
        final gm = _posGcd(m, n);
        m ~/= gm;
        n ~/= gm;
        final gp = _posGcd(p, q);
        p ~/= gp;
        q ~/= gp;
        // 계수 분수가 아니면 건너뛰고 다양성 확보
        if (n == 1 && q == 1) continue;

        final mm = m * m;
        final nn = n * n;
        final pp = p * p;
        final qq = q * q;
        // 계수 표시: (m/n)²x² → mm/nn x²
        final coefPart = nn == 1 ? '${mm}x²' : '($mm/$nn)x²';
        final constPart = qq == 1 ? '$pp' : '($pp/$qq)';
        question = '$coefPart-$constPart=0의 해는?';

        // x = ± (p/q) / (m/n) = ± (p n)/(q m)
        final rootP = p * n;
        final rootQ = q * m;
        correct = _fmtPmRoot(rootP, rootQ);
        final red = _fmtReducedFrac(rootP, rootQ);
        distractors = [
          _fmtPmRoot(rootQ, rootP),
          _fmtPmRoot(p, q),
          _fmtPmRoot(m, n),
          _fmtPmRoot(p * m, q * n),
          _fmtPmRoot(rootP + rootQ, rootQ),
          _fmtPmRoot(pp, qq),
          _fmtPmRoot(mm, nn),
          ..._diffSquaresNumericDistractors(
            num: rootP,
            den: rootQ,
            rng: rng,
          ),
        ];
        final aStr = n == 1 ? '$m' : '$m/$n';
        final bStr = q == 1 ? '$p' : '$p/$q';
        explanation =
            '($aStr · x)² − ($bStr)² = 0\n'
            '($aStr x − $bStr)($aStr x + $bStr) = 0\n'
            '→ $aStr x = ±$bStr\n'
            '→ x = ±($bStr)/($aStr) = ±$red\n'
            '→ $correct\n'
            '※ 계수의 제곱근이 유리수($aStr, $bStr)이므로 근도 유리수입니다.';
      } else {
        continue;
      }

      // 정답 문자열·'~만'·'해 없음' 제거 후 수치 보기만
      distractors.removeWhere((d) {
        final t = d.trim();
        return t == correct.trim() ||
            t.contains('만') ||
            t.contains('해 없음') ||
            t.contains('√');
      });
      final options = _distinctQuadMcOptions(correct, distractors, rng);
      final answer = options.indexOf(correct) + 1;
      if (answer < 1 || options.toSet().length != 4) continue;
      // 최종 보기에 비수치 문구가 없는지 확인
      final badOpt = options.any(
        (o) => o.contains('만') || o.contains('해 없음') || o.contains('없음'),
      );
      if (badOpt) continue;

      out.add(_quadMc(
        question: question,
        answer: answer,
        options: options,
        explanation: explanation,
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticSquareRoot(int count) {
    final rng = Random('M-QUAD-07'.hashCode ^ _random.nextInt(9999));
    const perfect = [4, 9, 16, 25, 36, 49, 64, 81, 100, 121, 144];
    const nonPerfect = [
      2, 3, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 18, 20, 24, 27, 32, 45, 48, 50,
      72, 75,
    ];
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap5561 = 0;
    while (out.length < count && cap5561++ < count * 50) {
      final mode = rng.nextInt(5);
      if (mode <= 1) {
        final value = perfect[rng.nextInt(perfect.length)];
        final root = sqrt(value).round();
        final correct = 'x=±$root';
        final w1 = root + 1 + rng.nextInt(2);
        final w2 = (root - 1).clamp(1, 99);
        final options = _distinctQuadMcOptions(
          correct,
          [
            'x=±$w1',
            'x=±$w2',
            'x=±$value',
            'x=±√${value + 5}',
            'x=±√${w1 * w1}',
            'x=$root, ${-w1}',
            'x=±${root * 2}',
            'x=√$value',
          ],
          rng,
        );
        out.add(_quadMc(
          question: 'x²=$value의 해는?',
          answer: options.indexOf(correct) + 1,
          options: options,
          explanation:
              'x²=$value → x=±√$value=±$root\n'
              '(√$value=$root, 양·음 모두)',
        ));
      } else if (mode == 2) {
        final value = perfect[rng.nextInt(perfect.length)];
        final root = sqrt(value).round();
        final correct = 'x=±√$value';
        final options = _distinctQuadMcOptions(
          correct,
          [
            'x=±√${value + 3}',
            'x=±√${value + 12}',
            'x=±${root + 1}',
            'x=±$value',
            'x=√$value',
            'x=±√${(root + 1) * (root + 1)}',
            'x=±${root + 2}',
          ],
          rng,
        );
        out.add(_quadMc(
          question: 'x²=$value의 해는?',
          answer: options.indexOf(correct) + 1,
          options: options,
          explanation:
              '일반형: x=±√$value\n'
              '√$value=$root 이므로 x=±$root 와 같습니다.\n'
              '여기서는 ±√ 꼴을 고릅니다.',
        ));
      } else {
        final value = nonPerfect[rng.nextInt(nonPerfect.length)];
        final correct = 'x=±√$value';
        final other = nonPerfect[rng.nextInt(nonPerfect.length)];
        final options = _distinctQuadMcOptions(
          correct,
          [
            'x=±√$other',
            'x=±$value',
            'x=√$value',
            'x=±√${value + 1}',
            'x=±√${value * 2}',
            'x=±${sqrt(value).floor().clamp(1, 99)}',
            'x=±√${value + 7}',
          ],
          rng,
        );
        out.add(_quadMc(
          question: 'x²=$value의 해는?',
          answer: options.indexOf(correct) + 1,
          options: options,
          explanation:
              'x²=$value (완전제곱수 아님)\n'
              '→ x=±√$value\n'
              '정수로 더 줄일 수 없으면 이 형태가 답입니다.',
        ));
      }
    }
    return out;
  }

  List<MathProblem> _generateQuadraticShiftedSquareRoot(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap5650 = 0;
    while (out.length < count && cap5650++ < count * 50) {
      final a = _random.nextInt(5) + 1;
      final r = _random.nextInt(4) + 2;
      out.add(_quadMc(
        question: '(x+$a)²=${r * r}의 해는?',
        answer: 2,
        options: [
          'x=${a + r}, ${a - r}',
          'x=${-a + r}, ${-a - r}',
          'x=$r만',
          'x=${-a}만',
        ],
        explanation: '(x+$a)² = ${r * r} 이므로\n'
            '양변에 제곱근을 씌우면 x+$a = ±$r\n'
            '→ x = - $a ± $r\n'
            'x = ${-a + r} 또는 x = ${-a - r}\n'
            '이 방법은 인수분해 없이 바로 풀 수 있는 강력한 도구예요!',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticCompleteSquare(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap5675 = 0;
    while (out.length < count && cap5675++ < count * 50) {
      var half = _random.nextInt(21) - 10;
      if (half == 0) half = 1;
      final coefficient = 2 * half;
      final constant = half * half;
      final sign = coefficient > 0 ? '+' : '−';
      final question =
          'x² $sign ${coefficient.abs()}x + □ 를 완전제곱식으로 만들 때 □는?';
      if (!seen.add(question)) continue;
      final correct = '$constant';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [
          correct,
          '${constant + 1}',
          '${constant * 2 + 1}',
          '${coefficient.abs() * coefficient.abs() + 1}',
        ],
        explanation: 'x² ${sign} ${coefficient.abs()}x + □에서 x의 계수의 절반은 '
            '$half야. 그 값을 제곱하면 $half²=$constant이므로 □=$constant야.\n'
            '따라서 x² ${sign} ${coefficient.abs()}x + $constant는 완전제곱식이 돼.',
      ));
    }
    return out;
  }

  /// 완전제곱수 여부 (근의 공식: D가 완전제곱이면 인수분해 가능 → 제외)
  bool _isPerfectSquareInt(int n) {
    if (n < 0) return false;
    var x = 0;
    while (x * x < n) {
      x++;
    }
    return x * x == n;
  }

  /// 근의 공식 (M-QUAD-10)
  ///
  /// 중등 연습용으로 계수를 작게 유지:
  /// · a ∈ {1,2,3}, |b| ≤ 12, |c| ≤ 20, D < 200
  /// · D>0 이고 완전제곱 아님. 정답은 제곱인수와 공약수를 뺀 꼴.
  List<MathProblem> _generateQuadraticFormula(int count) {
    final rng = Random('M-QUAD-10'.hashCode ^ _random.nextInt(9999));
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 120) {
      guard++;
      final a = 1 + rng.nextInt(3);
      final b = rng.nextInt(25) - 12;
      final c = rng.nextInt(41) - 20;
      if (b == 0 || c == 0) continue;
      // 짝수계수·홀수계수 문항이 번갈아 나오게 한다.
      final wantEven = out.length.isEven;
      if (b.isEven != wantEven) continue;
      final reduced = _reduceQuadraticRoot(a, b, c);
      if (reduced == null) continue;

      final eq = _fmtQuadPoly(a, b, c);
      final correct = _fmtReducedQuadRoot(
        mb: reduced.mb,
        coef: reduced.coef,
        rad: reduced.rad,
        den: reduced.den,
      );
      final wrongDen = reduced.den == 1 ? 2 : reduced.den + 1;
      var wrongRad = reduced.rad + 1;
      while (!_isSquareFreeInt(wrongRad)) {
        wrongRad++;
      }
      final distractors = <String>[
        _fmtReducedQuadRoot(
          mb: -reduced.mb,
          coef: reduced.coef,
          rad: reduced.rad,
          den: reduced.den,
        ),
        _fmtReducedQuadRoot(
          mb: reduced.mb,
          coef: reduced.coef,
          rad: reduced.rad,
          den: wrongDen,
        ),
        _fmtReducedQuadRoot(
          mb: reduced.mb,
          coef: reduced.coef,
          rad: wrongRad,
          den: reduced.den,
        ),
        _fmtReducedQuadRoot(
          mb: reduced.mb,
          coef: reduced.coef + 1,
          rad: reduced.rad,
          den: reduced.den,
        ),
        if (reduced.den != 1)
          _fmtReducedQuadRoot(
            mb: reduced.mb,
            coef: reduced.coef,
            rad: reduced.rad,
            den: 1,
          ),
      ];
      final options = _distinctQuadMcOptions(correct, distractors, rng);
      if (options.toSet().length != 4 || options.any((o) => o.contains('∓'))) {
        continue;
      }
      final answer = options.indexOf(correct) + 1;
      if (answer < 1) continue;

      final explanation = b.isEven
          ? _evenQuadFormulaExplanation(a, b, c, reduced, correct)
          : _oddQuadFormulaExplanation(a, b, c, reduced, correct);
      out.add(_quadMc(
        question: '$eq = 0의 해는?',
        answer: answer,
        options: options,
        explanation: explanation,
      ));
    }
    return out;
  }

  bool _isSquareFreeInt(int n) {
    if (n < 2) return false;
    for (var p = 2; p * p <= n; p++) {
      if (n % (p * p) == 0) return false;
    }
    return true;
  }

  /// √n = s√r (s는 가장 큰 제곱인수의 제곱근)
  ({int s, int r}) _splitSquareRoot(int n) {
    var s = 1;
    var r = n;
    for (var p = 2; p * p <= r; p++) {
      while (r % (p * p) == 0) {
        r ~/= p * p;
        s *= p;
      }
    }
    return (s: s, r: r);
  }

  String _radicalText(int s, int r) => s == 1 ? '√$r' : '$s√$r';

  /// 짝수계수: b = 2b′, x = (−b′ ± √(b′² − ac)) / a
  String _evenQuadFormulaExplanation(
    int a,
    int b,
    int c,
    ({int mb, int coef, int rad, int den, int square, int divisor, int discriminant}) reduced,
    String correct,
  ) {
    final k = b ~/ 2;
    final inner = k * k - a * c;
    final split = _splitSquareRoot(inner);
    final rawRoot = _fmtReducedQuadRoot(mb: -k, coef: split.s, rad: split.r, den: a);
    final g = _posGcd(_posGcd(k.abs(), split.s), a);
    final left = [
      '【적용공식】',
      '짝수계수(b = 2b′)면 짝수 근의 공식',
      'x = (−b′ ± √(b′² − ac)) / a',
      '',
      '【풀이 순서】',
      '1. b가 짝수인지 확인 (짝수계수)',
      '2. b′ = b ÷ 2 구하기',
      '3. b′² − ac 계산',
      '4. 근호를 간단히 하고 약분',
    ].join('\n');
    final lines = <String>[
      '① a = $a, b = ${_uNum(b)}, c = ${_uNum(c)}야. b가 짝수니까 짝수계수야.',
      '② b′ = ${_uNum(b)} ÷ 2 = ${_uNum(k)}야.',
      '③ b′² − ac = ${_paren(k)}² − $a×${_paren(c)} = ${k * k} − ${_paren(a * c)} = $inner야.',
      split.s > 1
          ? '④ √$inner = ${_radicalText(split.s, split.r)}야. 제곱인수를 근호 밖으로 꺼냈어.'
          : '④ √$inner는 더 간단히 할 수 없어.',
      '⑤ 짝수 근의 공식에 넣으면 $rawRoot야.',
      if (g > 1) '⑥ 분자와 분모를 $g로 나누면 $correct야.',
      '따라서 $correct야.',
    ];
    final right = [
      '【상세 해설】 단계적으로 해결하기',
      '[적용공식]',
      '짝수 근의 공식: x = (−b′ ± √(b′² − ac)) / a  (b = 2b′)',
      '',
      '【이 문제 풀이】',
      ...lines,
      '',
      '【주의사항&팁】',
      '① b′² − ac는 판별식 D를 4로 나눈 값(D/4)이야.',
      '※ 일반 근의 공식으로 풀어도 결과는 같아. 짝수계수면 계산이 더 짧아.',
    ].join('\n');
    return DualPaneText.encode(left, right);
  }

  /// 홀수계수: 일반 근의 공식 x = (−b ± √(b² − 4ac)) / (2a)
  String _oddQuadFormulaExplanation(
    int a,
    int b,
    int c,
    ({int mb, int coef, int rad, int den, int square, int divisor, int discriminant}) reduced,
    String correct,
  ) {
    final d = reduced.discriminant;
    final rawRoot = _fmtReducedQuadRoot(
      mb: -b,
      coef: reduced.square,
      rad: reduced.rad,
      den: 2 * a,
    );
    final left = [
      '【적용공식】',
      '홀수계수면 근의 공식',
      'x = (−b ± √(b² − 4ac)) / (2a)',
      '',
      '【풀이 순서】',
      '1. b가 홀수인지 확인 (홀수계수)',
      '2. D = b² − 4ac 계산',
      '3. √D를 간단히 하기',
      '4. 분자·분모 약분',
    ].join('\n');
    final lines = <String>[
      '① a = $a, b = ${_uNum(b)}, c = ${_uNum(c)}야. b가 홀수니까 홀수계수야.',
      '② D = b² − 4ac = ${_paren(b)}² − 4×$a×${_paren(c)} = ${b * b} − ${_paren(4 * a * c)} = $d야.',
      reduced.square > 1
          ? '③ √$d = ${_radicalText(reduced.square, reduced.rad)}야. 제곱인수를 근호 밖으로 꺼냈어.'
          : '③ √$d는 더 간단히 할 수 없어.',
      '④ 근의 공식에 넣으면 $rawRoot야.',
      if (reduced.divisor > 1)
        '⑤ 분자와 분모를 ${reduced.divisor}로 나누면 $correct야.',
      '따라서 $correct야.',
    ];
    final right = [
      '【상세 해설】 단계적으로 해결하기',
      '[적용공식]',
      '근의 공식: x = (−b ± √(b² − 4ac)) / (2a)',
      '',
      '【이 문제 풀이】',
      ...lines,
      '',
      '【주의사항&팁】',
      '① b가 짝수일 때만 짝수 근의 공식 x = (−b′ ± √(b′² − ac)) / a를 쓸 수 있어.',
      '※ 홀수계수는 b′가 분수가 되니까 일반 근의 공식이 편해.',
    ].join('\n');
    return DualPaneText.encode(left, right);
  }

  /// D의 제곱인수를 빼고, 분자·분모의 공약수로 나눈 근의 공식.
  ({int mb, int coef, int rad, int den, int square, int divisor, int discriminant})?
      _reduceQuadraticRoot(int a, int b, int c) {
    final discriminant = b * b - 4 * a * c;
    if (discriminant <= 0 ||
        discriminant >= 200 ||
        _isPerfectSquareInt(discriminant)) {
      return null;
    }
    var square = 1;
    var rest = discriminant;
    var p = 2;
    while (p * p <= rest) {
      final sq = p * p;
      while (rest % sq == 0) {
        rest ~/= sq;
        square *= p;
      }
      p = p == 2 ? 3 : p + 2;
    }
    if (rest <= 1) return null;
    var mb = -b;
    var coef = square;
    var den = 2 * a;
    final divisor = _posGcd(_posGcd(mb.abs(), coef), den);
    mb ~/= divisor;
    coef ~/= divisor;
    den ~/= divisor;
    if (_posGcd(_posGcd(mb.abs(), coef), den) != 1) return null;
    return (
      mb: mb,
      coef: coef,
      rad: rest,
      den: den,
      square: square,
      divisor: divisor,
      discriminant: discriminant,
    );
  }

  String _fmtReducedQuadRoot({
    required int mb,
    required int coef,
    required int rad,
    required int den,
  }) {
    final radical = coef == 1 ? '√$rad' : '$coef√$rad';
    final head = mb < 0 ? '−${-mb}' : '$mb';
    final core = '($head ± $radical)';
    if (den == 1) return 'x = $core';
    return 'x = $core / $den';
  }

  List<MathProblem> _generateQuadraticDiscriminant(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    for (var i = 0; out.length < count && i < count * 50; i++) {
      final mode = i % 3;
      late final String equation;
      late final int answer;
      late final String explanation;
      if (mode == 0) {
        final p = 1 + (i % 8);
        final q = p + 1 + (i % 4);
        final sum = p + q;
        final product = p * q;
        equation = 'x² − ${sum}x + $product = 0';
        answer = 1;
        explanation = 'D = (−$sum)² − 4×1×$product = ${(q - p) * (q - p)} > 0이야.\n'
            '판별식이 양수라 서로 다른 두 실근이 있어.';
      } else if (mode == 1) {
        final root = 1 + (i % 9);
        final twice = root * 2;
        final square = root * root;
        equation = 'x² − ${twice}x + $square = 0';
        answer = 2;
        explanation = 'D = (−$twice)² − 4×1×$square = 0이야.\n'
            '판별식이 0이라 중근 하나가 생겨서 실근은 1개야.';
      } else {
        final positive = 2 + (i % 11);
        equation = 'x² + $positive = 0';
        answer = 3;
        explanation = 'D = 0² − 4×1×$positive = −${4 * positive} < 0이야.\n'
            '판별식이 음수라 실근은 0개야.';
      }
      if (!seen.add(equation)) continue;
      out.add(_quadMc(
        question: '$equation의 실근의 개수는?',
        answer: answer,
        options: const ['2개', '1개', '0개', '무수히 많음'],
        explanation: _simpleDual(
          '판별식 D = b² − 4ac (D > 0: 2개, D = 0: 1개, D < 0: 0개)',
          ['a, b, c 읽기', 'D = b² − 4ac 계산', 'D의 부호로 실근 개수 판단'],
          [explanation],
        ),
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticParameterFromRoot(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6025 = 0;
    while (out.length < count && cap6025++ < count * 50) {
      // 근이 0이면 k = 0으로 뻔해지니 뺀다.
      var root = _random.nextInt(6) - 3;
      if (root >= 0) root += 1;
      final b = _random.nextInt(7) - 3;
      final k = -(root * root + b * root);
      final distractors = <String>{
        _uNum(k + 1),
        _uNum(-k),
        _uNum(k - 1),
        _uNum(k + 2),
        _uNum(k - 2),
      }..remove(_uNum(k));
      final wrongs = distractors.toList()..shuffle(_random);
      final options = <String>[_uNum(k), ...wrongs.take(3)]..shuffle(_random);
      final rootText = _paren(root);
      final xTerm = b == 0
          ? ''
          : b == 1
              ? ' + x'
              : b == -1
                  ? ' − x'
                  : b > 0
                      ? ' + ${b}x'
                      : ' − ${-b}x';
      final rootSq = root * root;
      final bTimes = b * root;
      final substituted = b == 0
          ? '$rootText² + k = 0'
          : '$rootText² + ${_paren(b)}×$rootText + k = 0';
      final numeric = b == 0
          ? '$rootSq + k = 0'
          : '$rootSq${_sgnTerm(bTimes)} + k = 0';
      out.add(_quadMc(
        question: 'x = ${_uNum(root)}${_iGa(root)} x²$xTerm + k = 0의 해일 때, k의 값은?',
        answer: options.indexOf(_uNum(k)) + 1,
        options: options.take(4).toList(),
        explanation: _simpleDual(
          'x = α가 해이면 식에 α를 넣었을 때 등식이 성립해 (좌변 = 0).',
          ['해를 x에 대입', '거듭제곱과 곱을 계산', 'k에 대한 일차방정식 풀기'],
          [
            '① x = ${_uNum(root)}${_iGa(root)} 해니까 식에 넣으면 등식이 성립해.',
            '② $substituted',
            '③ $numeric${b == 0 ? '' : '이니까 ${rootSq + bTimes} + k = 0'}이야.',
            '④ 따라서 k = ${_uNum(k)}${_iya(k)}.',
          ],
        ),
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticRootSumProduct(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6080 = 0;
    while (out.length < count && cap6080++ < count * 50) {
      final p = _random.nextInt(9) + 1;
      final q = _random.nextInt(9) + 1;
      if (p == q) continue;
      final sum = p + q;
      final product = p * q;
      final equation = 'x² − ${sum}x + $product = 0';
      if (!seen.add(equation)) continue;
      final correct = '합 $sum, 곱 $product';
      out.add(_quadMc(
        question: '$equation의 두 근의 합과 곱은?',
        answer: 1,
        options: [
          correct,
          '합 −$sum, 곱 $product',
          '합 $product, 곱 $sum',
          '합 −$product, 곱 $sum',
        ],
        explanation: 'x² + bx + c = 0에서 두 근의 합은 −b, 곱은 c야.\n'
            '여기서는 b=−$sum, c=$product이므로 합은 $sum, 곱은 $product야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticAreaApplication(int count) {
    final rng = Random(levelIdSeed('M-QUAD-14-area'));
    final problems = <MathProblem>[];
    final seen = <String>{};

    // 다양한 직사각형/정사각형 넓이 문제
    for (int i = 0; i < count * 3 && problems.length < count; i++) {
      final diff = rng.nextInt(5) + 2;           // 세로보다 긴 변의 차이
      final correct = rng.nextInt(17) + 3;       // 실제로 존재하는 세로 길이
      final area = correct * (correct + diff);
      final options = _generateQuadraticOptionsForArea(correct, rng)
          .map((e) => '${e}cm')
          .toList();

      // x(x + diff) = area 형태
      final p = _quadMc(
        question: '가로가 세로보다 ${diff}cm 긴 직사각형의 넓이가 ${area}cm²입니다. 세로는?',
        answer: options.indexOf('${correct}cm') + 1,
        options: options,
        explanation: _buildAreaExplanation(diff, area),
      );

      if (seen.add(p.question)) problems.add(p);
    }
    return problems;
  }

  String _buildAreaExplanation(int diff, int area) {
    return '''
[문제 해석 → 식 세우기]

가로가 세로보다 ${diff}cm 긴 직사각형의 넓이가 ${area}cm²입니다.

1. 세로의 길이를 x cm 라고 놓아봅시다. (변수 정하기)
2. 그러면 가로는 (x + $diff) cm 가 됩니다.
3. 넓이 공식: 세로 × 가로 = x × (x + $diff) = ${area}

→ x(x + $diff) = $area
→ x² + ${diff}x - $area = 0

이 이차방정식을 풀면 세로 x를 구할 수 있습니다.
(보통 인수분해로 쉽게 풀립니다)

[검토 팁] 구한 x가 양수이고, 가로도 양수인지 확인하세요!
'''.trim();
  }

  List<int> _generateQuadraticOptionsForArea(int correct, Random rng) {
    final options = <int>{
      correct,
      correct - 1,
      correct + 1,
      correct + 2,
    }.toList()
      ..shuffle(rng);
    return options;
  }

  List<MathProblem> _generateQuadraticAreaVariation(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6166 = 0;
    while (out.length < count && cap6166++ < count * 50) {
      final first = _random.nextInt(5) + 1;
      final second = first + _random.nextInt(5) + 1;
      final x = _random.nextInt(10) + 2;
      final area = (x + first) * (x + second);
      final question =
          '어떤 직사각형의 가로는 x+$first, 세로는 x+$second이고 넓이는 $area입니다. x는?';
      if (!seen.add(question)) continue;
      final correct = '$x';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [correct, '${x - 1}', '${x + 1}', '${x + 2}'],
        explanation: '(x+$first)(x+$second)=$area를 전개하면 이차방정식이 돼.\n'
            '양수인 해를 골라야 하므로 x=$x야. 검산하면 '
            '(${x + first})×(${x + second})=$area로 조건과 맞아.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticBorderApplication(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6190 = 0;
    while (out.length < count && cap6190++ < count * 50) {
      final side = _random.nextInt(10) + 8;
      final width = _random.nextInt((side - 2) ~/ 2) + 1;
      final inside = side - 2 * width;
      final question =
          '한 변이 ${side}cm인 정사각형에서 폭 xcm의 테두리를 제외한 안쪽 넓이가 ${inside * inside}cm²일 때 x는?';
      if (!seen.add(question)) continue;
      final correct = '${width}cm';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [correct, '${width + 1}cm', '${width + 2}cm', '${(side ~/ 2) + 1 == width + 2 ? width + 3 : (side ~/ 2) + 1}cm'],
        explanation: '테두리가 양쪽에 있으므로 안쪽 한 변은 ${side}−2x cm야.\n'
            '(${side}−2x)²=${inside * inside}에서 안쪽 길이가 양수인 해를 고르면 x=${width}cm야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticConsecutiveApplication(int count) {
    final rng = Random(levelIdSeed('M-QUAD-17-consec'));
    final problems = <MathProblem>[];
    final seen = <String>{};

    for (int i = 0; i < count * 3 && problems.length < count; i++) {
      final n = rng.nextInt(12) + 5; // 5~16
      final product = n * (n + 1);
      final options = _makeConsecutiveOptions(n, rng);

      final p = _quadMc(
        question: '연속하는 두 자연수의 곱이 ${product}입니다. 두 수는?',
        answer: options.indexOf('$n, ${n + 1}') + 1,
        options: options,
        explanation: '연속하는 두 자연수의 곱이 ${product}입니다.\n\n'
            '【문제 해석】\n'
            '두 수가 "연속한다"는 말은, 하나가 n이면 다른 하나는 반드시 n+1 (또는 n-1)이 된다는 뜻이에요.\n\n'
            '【식 세우기 - 가장 중요한 단계】\n'
            '1. 작은 수를 x라고 놓습니다. (변수 정하기)\n'
            '2. 그러면 큰 수는 (x + 1)이 됩니다.\n'
            '3. 두 수의 곱 = x(x + 1) = ${product}\n\n'
            '【방정식 만들기】\n'
            'x(x + 1) = ${product}\n'
            'x² + x - ${product} = 0\n\n'
            '【풀이】\n'
            '인수분해하거나 근의 공식을 사용해 양수 해 x = ${n} 를 구합니다.\n\n'
            '【검토 & 팁】\n'
            '• 음수 해는 자연수가 아니므로 버립니다.\n'
            '• 구한 두 수 ${n}와 ${n + 1}의 곱이 정말 ${product}인지 꼭 확인하세요!\n'
            '• 이런 문제는 "작은 수를 x, 큰 수를 x+1"로 놓는 습관이 가장 중요해요.',
      );

      if (seen.add(p.question)) problems.add(p);
    }
    return problems;
  }

  List<String> _makeConsecutiveOptions(int correctSmall, Random rng) {
    final opts = <int>[correctSmall];
    var tries = 0;
    while (opts.length < 4 && tries++ < 200) {
      final cand = correctSmall + rng.nextInt(5) - 2;
      if (cand > 0 && !opts.contains(cand)) opts.add(cand);
    }
    // correctSmall이 작아 후보가 모자라면 큰 쪽으로 채운다(무한 반복 방지).
    for (var extra = 3; opts.length < 4; extra++) {
      final cand = correctSmall + extra;
      if (!opts.contains(cand)) opts.add(cand);
    }
    opts.shuffle(rng);
    return opts.map((e) => '$e, ${e + 1}').toList();
  }

  List<MathProblem> _generateQuadraticNumberRelation(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6259 = 0;
    while (out.length < count && cap6259++ < count * 50) {
      final first = _random.nextInt(12) + 2;
      final second = _random.nextInt(12) + 2;
      if (first == second) continue;
      final kind = out.length.isEven ? 0 : 1;
      late final String question;
      late final String correct;
      if (kind == 0) {
        final sum = first + second;
        final product = first * second;
        question = '두 수의 합이 $sum, 곱이 $product일 때 두 수는?';
        correct = '$first, $second';
      } else {
        final small = first < second ? first : second;
        final large = first < second ? second : first;
        final difference = large - small;
        final product = small * large;
        question = '한 수가 다른 수보다 $difference 크고 두 수의 곱이 $product일 때 양수인 두 수는?';
        correct = '$small, $large';
      }
      if (!seen.add(question)) continue;
      final numbers = correct.split(', ').map(int.parse).toList();
      final a = numbers[0];
      final b = numbers[1];
      final distractors = <String>{
        '${a + 1}, ${b + 1}',
        '${a - 1}, ${b + 1}',
        '${a + 2}, ${b - 1}',
      }..remove(correct);
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [correct, ...distractors],
        explanation: '작은 수를 x로 두고 조건을 식으로 옮긴 뒤 이차방정식을 풀면 '
            '$a와 $b를 얻어. 두 수를 다시 더하거나 곱해 조건과 맞는지도 확인하면 돼.',
      ));
    }
    return out;
  }

  // ============================================================
  // M-QUAD-19 속력·시간·거리 확장 (5가지 실생활 유형)
  // ============================================================

  List<MathProblem> _generateQuadraticSpeedApplication(int count) {
    final rng = Random(levelIdSeed('M-QUAD-19-speed') ^ _random.nextInt(9999));
    return [
      for (var i = 0; i < count; i++)
        switch (rng.nextInt(3)) {
          0 => _quadSpeedRightAngle(rng),
          1 => _quadSpeedTimeProduct(rng),
          _ => _quadSpeedDrop(rng),
        },
    ];
  }

  /// 직각 방향. 피타고라스 세 수로 속력을 묻고, 구하는 속력은 문제에 넣지 않는다.
  MathProblem _quadSpeedRightAngle(Random rng) {
    const triples = <(int, int, int)>[
      (6, 8, 10),
      (5, 12, 13),
      (9, 12, 15),
      (8, 15, 17),
    ];
    final (a, b, hyp) = triples[rng.nextInt(triples.length)];
    final d = b - a;
    final correct = '시속 ${a}km';
    final options = _distinctQuadMcOptions(correct, [
      '시속 ${b}km',
      '시속 ${hyp}km',
      '시속 ${d}km',
      '시속 ${a + b}km',
    ], rng);
    return _quadMc(
      question:
          '같은 곳에서 동시에 A는 동쪽, B는 북쪽으로 출발했어. B가 A보다 시속 ${d}km 빨라. 1시간 뒤 둘 사이 거리가 ${hyp}km일 때 A의 속력은?',
      answer: options.indexOf(correct) + 1,
      options: options,
      explanation: '① A의 속력을 x라 하면 B는 시속 (x+$d)km야. '
          '1시간 뒤 x²+(x+$d)²=$hyp²야.\n'
          '② 전개해서 정리하면 x=$a 또는 x=−${a + d}야.\n'
          '③ 속력은 양수니까 x=$a야.\n'
          '따라서 시속 ${a}km야. 검산: $a²+$b²=$hyp².',
    );
  }

  /// 속력 × 시간. 분수식 없이 x(x−d)=거리.
  MathProblem _quadSpeedTimeProduct(Random rng) {
    final x = 8 + rng.nextInt(8);
    final d = 2 + rng.nextInt(4);
    final dist = x * (x - d);
    final correct = '$x';
    final options = _distinctQuadMcOptions(correct, [
      '${x - d}',
      '${x + d}',
      '${x + 2}',
      '$d',
      '${x - 1}',
    ], rng);
    return _quadMc(
      question: '시속 xkm로 (x−$d)시간 달려 ${dist}km를 갔어. x는?',
      answer: options.indexOf(correct) + 1,
      options: options,
      explanation: '① 거리 = 속력 × 시간이니까 x(x−$d)=$dist야.\n'
          '② x²−${d}x−$dist=0이고 (x−$x)(x+${x - d})=0이야.\n'
          '③ x−$d는 시간이니까 양수여야 해. x=−${x - d}는 버려.\n'
          '따라서 x=$x야.',
    );
  }

  /// 낙하. 높이 5n²에서 5t²를 빼 땅에 닿는 시각.
  MathProblem _quadSpeedDrop(Random rng) {
    final n = 2 + rng.nextInt(5);
    final h = 5 * n * n;
    final correct = '$n초';
    final options = _distinctQuadMcOptions(correct, [
      '${n * n}초',
      '${n + 1}초',
      '${2 * n + 1}초',
      '1초',
    ], rng);
    return _quadMc(
      question:
          '높이 ${h}m에서 떨어뜨린 공의 t초 뒤 높이가 $h−5t²m일 때 땅에 닿는 시각은?',
      answer: options.indexOf(correct) + 1,
      options: options,
      explanation: _simpleDual(
        '땅에 닿는 순간 높이 h = 0 → t² = k이면 t = √k (t > 0)',
        ['h = 0으로 식 세우기', 't² = k 꼴로 정리', '양수 제곱근 고르기'],
        [
          '① 땅에 닿으면 높이가 0이니까 $h − 5t² = 0이야.',
          '② 5t² = $h → t² = ${n * n}이야.',
          '③ 시각은 0보다 크니까 t = $n이야.',
          '따라서 $n초야.',
        ],
      ),
    );
  }


  List<MathProblem> _generateQuadraticMotionGround(int count) {
    const coefs = [5, 4, 2, 1];
    final times = [for (var n = 2; n <= 9; n++) n]..shuffle(_random);
    return [
      for (var i = 0; i < count; i++)
        _quadGroundTime(
          times[i % times.length],
          coefs[(i + i ~/ times.length) % coefs.length],
        ),
    ];
  }

  MathProblem _quadGroundTime(int n, int coef) {
    final speed = coef * n;
    final quad = coef == 1 ? '−t²' : '−${coef}t²';
    final inside = coef == 1 ? '−t' : '−${coef}t';
    final correct = '$n초';
    // 오답을 정답 양쪽에 고르게 둬서 정답이 늘 가장 작은 보기가 되지 않게 한다.
    final pool = <int>{n - 2, n - 1, n + 1, n + 2, n + 3, 2 * n}
      ..removeWhere((v) => v < 1 || v == n);
    final picked = pool.toList()..shuffle(_random);
    final options = _distinctQuadMcOptions(
      correct,
      [for (final v in picked.take(3)) '$v초'],
      _random,
    );
    return _quadMc(
      question: '높이 h = $quad + ${speed}t (m)인 물체가 땅에 닿는 시각은? (t > 0)',
      answer: options.indexOf(correct) + 1,
      options: options,
      explanation: _simpleDual(
        '땅에 닿는 순간 높이 h = 0 → AB = 0이면 A = 0 또는 B = 0',
        ['h = 0으로 식 세우기', '공통인수 t로 묶기', 't > 0인 근 고르기'],
        [
          '① 땅에 닿으면 높이가 0이니까 $quad + ${speed}t = 0이야.',
          '② t로 묶으면 t($inside + $speed) = 0이야.',
          '③ t = 0 또는 $inside + $speed = 0이니까 t = 0 또는 t = $n이야.',
          '④ t = 0은 던진 순간이니까 버려. 따라서 $n초야.',
        ],
      ),
    );
  }

  List<MathProblem> _generateQuadraticMotionMaxHeight(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6445 = 0;
    while (out.length < count && cap6445++ < count * 50) {
      final coefficient = _random.nextInt(8) + 1;
      final time = _random.nextInt(8) + 2;
      final linear = 2 * coefficient * time;
      final equation = 'h=−${coefficient == 1 ? '' : coefficient}t²+${linear}t';
      if (!seen.add(equation)) continue;
      final correct = '$time초';
      out.add(_quadMc(
        question: '$equation인 물체가 최고점에 도달하는 시간은?',
        answer: 1,
        options: [correct, '${time - 1}초', '${time + 1}초', '${time + 2}초'],
        explanation: '꼭짓점의 시간은 −b/(2a)야. 여기서는 '
            '−$linear/(2×−$coefficient)=$time이므로 최고점에 도달하는 시간은 $time초야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticMotionGivenHeight(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6466 = 0;
    while (out.length < count && cap6466++ < count * 50) {
      final first = _random.nextInt(6) + 1;
      final second = first + _random.nextInt(7) + 1;
      final sum = first + second;
      final target = first * second;
      final equation = 'h=−t²+${sum}t';
      final question = '$equation일 때 높이가 $target이 되는 시간은?';
      if (!seen.add(question)) continue;
      final correct = '$first초, $second초';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [correct, '${first + 1}초, ${second + 1}초', '${first}초, ${sum}초', '${second}초'],
        explanation: '−t²+${sum}t=$target로 놓으면 '
            't²−${sum}t+$target=0이야. (t−$first)(t−$second)=0이므로 '
            't=$first 또는 t=$second야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticGraphApplication(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6490 = 0;
    while (out.length < count && cap6490++ < count * 50) {
      final first = _random.nextInt(8) + 1;
      final second = first + _random.nextInt(7) + 1;
      final sum = first + second;
      final product = first * second;
      final equation = 'y=x²−${sum}x+$product';
      if (!seen.add(equation)) continue;
      final correct = '$first, $second';
      out.add(_quadMc(
        question: '$equation의 x절편은?',
        answer: 1,
        options: [correct, '−$first, −$second', '0, $second', '$first, −$second'],
        explanation: 'x절편에서는 y=0으로 놓아. 그러면 '
            'x²−${sum}x+$product=0=(x−$first)(x−$second)이므로 x=$first, $second야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticMaxMinApplication(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6512 = 0;
    while (out.length < count && cap6512++ < count * 50) {
      final sum = (_random.nextInt(20) + 3) * 2;
      final half = sum ~/ 2;
      final question = '합이 $sum인 두 양수의 곱이 최대가 될 때 두 수는?';
      if (!seen.add(question)) continue;
      final correct = '$half, $half';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [correct, '${half - 1}, ${half + 1}', '${half - 2}, ${half + 2}', '${half - 3}, ${half + 3}'],
        explanation: '한 수를 x, 다른 수를 ${sum}−x라고 두면 곱은 '
            'x(${sum}−x)야. 아래로 열린 이차함수의 꼭짓점은 x=$half라서 '
            '두 수가 각각 $half일 때 곱이 최대야.',
      ));
    }
    return out;
  }

  List<MathProblem> _generateQuadraticContextRoot(int count) {
    final out = <MathProblem>[];
    final seen = <String>{};
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap6533 = 0;
    while (out.length < count && cap6533++ < count * 50) {
      final positive = _random.nextInt(12) + 2;
      final negativeMagnitude = _random.nextInt(8) + 1;
      final coefficient = negativeMagnitude - positive;
      if (coefficient == 0) continue;
      final constant = -positive * negativeMagnitude;
      final equation = 'x²${_sgnTerm(coefficient)}x${_sgnTerm(constant)}=0';
      final question = '어떤 길이 x가 $equation을 만족해. 길이로 가능한 값은?';
      if (!seen.add(question)) continue;
      final correct = '$positive';
      out.add(_quadMc(
        question: question,
        answer: 1,
        options: [correct, '−$negativeMagnitude', '${positive + 1}', '$negativeMagnitude'],
        explanation: '이 식의 두 근은 x=$positive와 x=−$negativeMagnitude야.\n'
            '길이는 양수여야 하므로 x=$positive만 선택해.',
      ));
    }
    return out;
  }

  /// M-QUAD-28 이차방정식 종합 — 적용 순서 판정 + 풀이
  ///
  /// 해설 요점은 항상 `공통인수O/X 인수분해O/X` 로 시작하고,
  /// 그다음 번호 절차(또는 짝수 근의 공식)를 적습니다.
  List<MathProblem> _generateQuadraticToolboxFlow(int count) => _cycleQuad(
        count,
        'M-QUAD-28',
        [
          _quadMc(
            question: 'x² − 5x = 0의 해는?',
            answer: 1,
            options: const ['x=0, 5', 'x=5만', 'x=0, −5', 'x=−5만'],
            explanation: DualPaneText.encode(
              '공통인수O 인수분해(추가)X\n'
              '1. 공통인수를 묶는다.\n'
              '2. 각 인자=0.',
              '모든 항에 x가 있습니다. 양변을 x로 나누면 근 0이 사라지므로 묶습니다.\n'
              'x(x−5)=0 → x=0 또는 x=5.\n'
              '남은 괄호는 일차라 인수분해를 한 번 더 할 필요가 없습니다.',
            ),
          ),
          _quadMc(
            question: '2x² + 8x + 6 = 0의 해는?',
            answer: 2,
            options: const ['x=−1, −2', 'x=−1, −3', 'x=1, 3', 'x=0, −3'],
            explanation: DualPaneText.encode(
              '공통인수O 인수분해가능O\n'
              '1. 공통인수를 묶는다.\n'
              '2. 인수분해를 한다.',
              '숫자 2가 모든 항의 공통인수입니다. 2(x²+4x+3)=0.\n'
              '남은 이차는 더해서 4, 곱해서 3인 1과 3.\n'
              '(x+1)(x+3)=0 → x=−1 또는 x=−3.\n'
              '공통을 빼지 않고 합·곱을 하면 숫자가 커집니다. 묶고 나서 쪼갭니다.',
            ),
          ),
          _quadMc(
            question: 'x² − 5x + 6 = 0의 해는?',
            answer: 3,
            options: const ['x=1, 6', 'x=−2, −3', 'x=2, 3', 'x=0, 6'],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해가능O\n'
              '1. 합·곱으로 인수분해한다.\n'
              '2. 각 인자=0.',
              '세 항에 공통인 문자·숫자가 없습니다. 더해서 −5, 곱해서 6인 쌍은 −2, −3.\n'
              '(x−2)(x−3)=0 → x=2 또는 x=3.\n'
              '정수 쌍이 보이면 근의 공식까지 가지 않습니다.',
            ),
          ),
          _quadMc(
            question: 'x² + 4x − 1 = 0의 해는?',
            answer: 1,
            options: const [
              'x=−2±√5',
              'x=2±√5',
              'x=(−4±√20)/4',
              'x=−4±√5',
            ],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '짝수계수이므로 짝수 근의 공식에 적용한다.\n'
              '1. k=b/2=2\n'
              '2. x = (−k ± √(k²−ac)) / a',
              '더해서 4, 곱해서 −1인 정수 쌍이 없습니다. b=4는 짝수이므로 짝수 근의 공식을 씁니다.\n'
              'k=2, k²−ac=4−(1)(−1)=5, a=1.\n'
              'x = (−2 ± √5) / 1 = −2±√5.\n'
              '일반 공식 (−4±√20)/2 를 약분해도 −2±√5 로 같습니다. '
              '짝수식이든 홀수식이든 결과는 같고, 짝수식은 숫자가 작아 속도를 위해 익혀 둡니다.',
            ),
          ),
          _quadMc(
            question: 'x² + 3x − 1 = 0의 해는?',
            answer: 2,
            options: const [
              'x=(−3±√7)/2',
              'x=(−3±√13)/2',
              'x=−3±√13',
              'x=(3±√13)/2',
            ],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '홀수계수이므로 근의 공식에 적용한다.\n'
              '1. D=b²−4ac 를 구한다.\n'
              '2. x = (−b ± √D) / (2a)',
              '공통인수도 정수 인수분해도 없습니다. b=3은 홀수이므로 반으로 나누지 않고 일반 근의 공식을 씁니다.\n'
              'D=9−4(1)(−1)=13.\n'
              'x = (−3 ± √13) / 2.\n'
              '짝수 공식은 b가 짝수일 때의 빠른 꼴입니다. 결과는 일반 공식과 같고, 홀수 계수에는 쓰지 않습니다.',
            ),
          ),
          _quadMc(
            question: 'x² + 4x − 1 = 0의 두 근의 합은?',
            answer: 4,
            options: const ['4', '1', '−1', '−4'],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '근이 더러우나 합만 필요 → 근과 계수\n'
              '1. 근의 공식을 끝까지 쓰지 않는다.\n'
              '2. 합=−b/a 를 읽는다.',
              '근은 −2±√5 로 지저분합니다. 합만 물으면 α+β=−b/a=−4 입니다.\n'
              '공식을 써서 두 근을 구한 뒤 더해도 √5 가 지워져 −4 가 되지만, 처음부터 계수를 읽는 편이 짧습니다.',
            ),
          ),
          _quadMc(
            question: 'x² + 3x − 1 = 0의 두 근을 α, β라 할 때 α²+β²의 값은?',
            answer: 3,
            options: const ['7', '8', '11', '9'],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '근이 더러우나 제곱의 합만 필요 → 근과 계수\n'
              '1. 합=−b/a, 곱=c/a\n'
              '2. α²+β²=(합)²−2(곱)',
              'α+β=−3, αβ=−1.\n'
              'α²+β²=(−3)²−2(−1)=9+2=11.\n'
              '근 (−3±√13)/2 를 제곱해 더하지 않습니다. 공식이 더러워도 합·곱은 계수로 깔끔합니다.',
            ),
          ),
          _quadMc(
            question: 'x² + 3x + 1 = 0의 한 근을 α라 할 때 α² + 1/α² 의 값은?',
            answer: 1,
            options: const ['7', '9', '5', '11'],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '근과 계수로도 지저분 → 근을 원식에 대입해 요약한다.\n'
              '1. α²+3α+1=0 → α+1/α=−3\n'
              '2. 양변을 제곱한다.',
              'α는 근이므로 α²+3α+1=0, 곧 α²+1=−3α 입니다. α≠0 이므로 양변을 α로 나누면 α+1/α=−3.\n'
              '제곱: α²+2+1/α²=9 → α²+1/α²=7.\n'
              '근을 공식으로 구한 뒤 제곱·역수를 계산하지 않습니다. 원식에 대입해 항을 줄입니다.',
            ),
          ),
          _quadMc(
            question:
                'x² + 3x + 1 = 0의 두 근을 a, b라 할 때 a²+5a+b²+5b 의 값은?',
            answer: 4,
            options: const ['−2', '−5', '2', '−8'],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '근과 계수로도 지저분 → 근을 원식에 대입해 요약한다.\n'
              '1. a²+3a=−1 이므로 a²+5a=−1+2a\n'
              '2. 두 근을 더한다.',
              'a가 근이므로 a²+3a+1=0, a²+3a=−1. 따라서 a²+5a=(a²+3a)+2a=−1+2a.\n'
              '마찬가지로 b²+5b=−1+2b.\n'
              '합: −2+2(a+b). a+b=−3 이므로 −2+2(−3)=−8.\n'
              '근을 구하지 않고, “원식을 만족한다”는 뜻만으로 항을 바꿉니다.',
            ),
          ),
          _quadMc(
            question: 'x² + 6x + 7 = 0의 해는?',
            answer: 2,
            options: const ['x=−3±√7', 'x=−3±√2', 'x=3±√2', 'x=−6±√2'],
            explanation: DualPaneText.encode(
              '공통인수X 인수분해X\n'
              '완전제곱 만들기가 짧음\n'
              '1. (b/2)²를 더하고 뺀다.\n'
              '2. 제곱근을 뽑는다.',
              '더해서 6, 곱해서 7인 정수 쌍이 없습니다. 가운데 6의 절반이 3이라 완전제곱 만들기가 짧습니다.\n'
              '(x+3)²=9−7=2 → x+3=±√2 → x=−3±√2.\n'
              '짝수 근의 공식 k=3, k²−ac=9−7=2 와 같은 계산입니다. 결과는 일반 공식과 같습니다.',
            ),
          ),
        ],
      );

  List<MathProblem> _generateNoCoefficient(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 30) {
      attempts++;
      final isSubtraction = _random.nextBool();
      final a = _random.nextInt(19) + 1;
      final x = _random.nextInt(21) - 10;
      late final String question;
      late final String explanation;
      if (isSubtraction) {
        final b = x - a;
        question = 'x − $a = $b';
        explanation = 'x = $b + $a → x = $x';
      } else {
        final b = x + a;
        question = 'x + $a = $b';
        explanation = 'x = $b − $a → x = $x';
      }
      if (!used.add(question)) continue;

      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation: explanation,
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// ax ± b = c  →  x = (c ∓ b) / a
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
      final bTerm = b == 0
          ? ''
          : b > 0
              ? ' + $b'
              : ' − ${-b}';
      final question = '${a}x$bTerm = $c';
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

  /// a(x ± b) = c
  List<MathProblem> _generateDistributiveEquation(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;

    while (problems.length < count && attempts < count * 40) {
      attempts++;
      final a = _random.nextInt(4) + 2;
      final b = _random.nextInt(9) - 4;
      final x = _random.nextInt(11) - 5;
      if (x == 0) continue;
      final c = a * (x + b);
      final inner = b == 0
          ? 'x'
          : b > 0
              ? 'x + $b'
              : 'x − ${-b}';
      final question = '$a($inner) = $c';
      if (!used.add(question)) continue;

      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation:
              '$a($inner) = ${a}x ${a * b >= 0 ? '+' : '−'} ${(a * b).abs()} = $c → x = $x',
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// −k(x ± m) = c, −(ax + b) = c
  List<MathProblem> _generateNegativeParenEquation(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-11');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 97 + attempts);
      final variant = rng.nextInt(4);
      late final String question;
      late final int x;
      late final String explanation;

      if (variant == 0) {
        final k = 2 + rng.nextInt(4);
        final m = 1 + rng.nextInt(5);
        x = rng.nextInt(11) - 5;
        if (x == 0) continue;
        final c = -k * (x + m);
        question = '-$k(x + $m) = $c';
        explanation =
            '-$k(x + $m) = ${-k}x − ${k * m} = $c → ${-k}x = ${c + k * m} → x = $x';
      } else if (variant == 1) {
        final k = 2 + rng.nextInt(4);
        final m = 1 + rng.nextInt(5);
        x = rng.nextInt(11) - 5;
        if (x == 0) continue;
        final c = -k * (x - m);
        question = '-$k(x − $m) = $c';
        explanation =
            '-$k(x − $m) = ${-k}x + ${k * m} = $c → ${-k}x = ${c - k * m} → x = $x';
      } else if (variant == 2) {
        final m = 1 + rng.nextInt(5);
        x = rng.nextInt(11) - 5;
        if (x == 0) continue;
        final c = -(x + m);
        question = '-(x + $m) = $c';
        explanation = '-(x + $m) = −x − $m = $c → x = $x';
      } else {
        final k = 2 + rng.nextInt(3);
        final coef = 2 + rng.nextInt(3);
        final b = 1 + rng.nextInt(4);
        x = rng.nextInt(9) - 4;
        if (x == 0) continue;
        final c = -k * (coef * x + b);
        question = '-$k(${coef}x + $b) = $c';
        explanation =
            '-$k(${coef}x + $b) = ${-k * coef}x − ${k * b} = $c → x = $x';
      }

      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation: explanation,
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-12 해 검산 — 대입 결과 / 참·거짓 / 올바른 해 고르기
  List<MathProblem> _generateSolutionCheck(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final rng = Random(levelIdSeed('M-EQ-12') ^ _random.nextInt(1 << 30));
    final modeOffset = rng.nextInt(4);
    var trueFalseCount = 0;

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final a = 2 + rng.nextInt(6);
      final b = rng.nextInt(11) - 5;
      final xTrue = rng.nextInt(11) - 5;
      final c = a * xTrue + b;
      final bTerm = b == 0
          ? ''
          : b > 0
              ? ' + $b'
              : ' − ${-b}';
      final equation = '${a}x$bTerm = $c';
      // 네 문항만 풀어도 좌변 계산·참거짓·해 고르기가 모두 섞이도록 해.
      // 생성기 인스턴스의 난수는 유형의 시작 위치만 바꾸고, 참·거짓은
      // 두 번 나올 때 참과 거짓이 한 번씩 나오도록 고정해 편향을 막아.
      const modePattern = [0, 1, 2, 1];
      final mode = modePattern[(problems.length + modeOffset) % modePattern.length];

      late final String question;
      late final String answer;
      late final String explanation;

      if (mode == 0) {
        // 좌변 값 구하기
        question = '방정식 $equation의 해 x = $xTrue를 검산할 때, 좌변의 값은?';
        answer = '$c';
        explanation =
            '${a}×${xTrue < 0 ? '($xTrue)' : '$xTrue'} ${b >= 0 ? '+' : '−'} ${b.abs()} = $c.\n'
            '우변 $c와 같으므로 해가 맞아.';
      } else if (mode == 1) {
        // 참/거짓: 올바른 해 또는 오답 후보
        final wrong = xTrue + (rng.nextBool() ? 1 : -1);
        final claim = trueFalseCount.isEven ? xTrue : wrong;
        trueFalseCount++;
        final left = a * claim + b;
        final ok = left == c;
        question =
            '「x = $claim은 방정식 $equation의 해야.」 이 말은 참일까, 거짓일까?\n'
            '(답: 참 또는 거짓)';
        answer = ok ? '참' : '거짓';
        explanation =
            '대입: 좌변 = ${a}×${claim < 0 ? '($claim)' : '$claim'} ${b >= 0 ? '+' : '−'} ${b.abs()} = $left,\n'
            '우변 = $c → ${ok ? '같으므로 참' : '다르므로 거짓'}.';
      } else {
        // 네 후보 중 올바른 해
        final w1 = xTrue + 1;
        final w2 = xTrue - 1;
        final w3 = xTrue + 2;
        final options = ['$xTrue', '$w1', '$w2', '$w3']..shuffle(rng);
        final ansIdx = options.indexOf('$xTrue') + 1;
        final stem = StringBuffer()
          ..writeln('방정식 $equation의 해로 알맞은 것은?')
          ..writeln('(답: 번호 1~4)');
        for (var i = 0; i < options.length; i++) {
          stem.writeln('${i + 1}. x = ${options[i]}');
        }
        question = stem.toString().trim();
        answer = '$ansIdx';
        explanation =
            '대입 검산: x=$xTrue일 때 좌변=$c=우변.\n'
            '다른 값을 넣으면 좌≠우.';
      }

      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: answer,
          explanation: explanation,
        ),
      );
    }
    return problems;
  }

  /// M-EQ-14 일차방정식+특수해: 유일해·해가 없음·해가 무수히 많음을 섞은 4지선다.
  List<MathProblem> _generateSpecialSolutionEquation(int count) {
    const noSol = '해가 없다';
    const infSol = '해가 무수히 많다';
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-14');

    int anotherInt(Random rng, Set<int> usedVals, List<int> preferred) {
      for (final v in preferred) {
        if (!usedVals.contains(v)) return v;
      }
      const fallbacks = <int>[
        0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8, 9, 10,
      ];
      for (final v in fallbacks) {
        if (!usedVals.contains(v)) return v;
      }
      var v = 11;
      while (usedVals.contains(v)) {
        v++;
      }
      return v;
    }

    List<int> twoXs(Random rng, List<int> preferred) {
      final first = anotherInt(rng, <int>{}, preferred);
      final second = anotherInt(rng, {first}, preferred);
      return [first, second];
    }

    String xEq(int value) => 'x = ${_uNum(value)}';

    while (problems.length < count && attempts < count * 80) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 71 + attempts);
      final a = 2 + rng.nextInt(6);
      var b = rng.nextInt(9) - 4;
      if (b == 0) b = 3;
      // 0–3 유일해(40%), 4–6 해 없음(30%), 7–9 무수히 많음(30%)
      final roll = rng.nextInt(10);
      late final String question;
      late final String correct;
      late final List<String> options;
      late final String summary;
      late final String detail;

      if (roll < 4) {
        final sol = rng.nextInt(9) - 4;
        if (sol == 0) continue;
        if (rng.nextBool()) {
          var c = 1 + rng.nextInt(6);
          if (c == a) c = a + 1;
          final d = (a - c) * sol + b;
          question = '${a}x${_sgnTerm(b)} = ${c}x${_sgnTerm(d)} 의 해는?';
          final coeff = a - c;
          final rhs = d - b;
          final preferred = <int>[-sol];
          if (a != 0 && rhs % a == 0) preferred.add(rhs ~/ a);
          if (coeff != 0 && (d + b) % coeff == 0) {
            preferred.add((d + b) ~/ coeff);
          }
          final sumAc = a + c;
          if (sumAc != 0 && rhs % sumAc == 0) preferred.add(rhs ~/ sumAc);
          preferred.addAll([b, d, rhs]);
          final wrong = anotherInt(rng, {sol}, preferred);
          correct = xEq(sol);
          options = [correct, xEq(wrong), noSol, infSol];
          summary = '정리했더니 ${_uNum(coeff)}x = ${_uNum(rhs)}\n'
              '→ x = ${_uNum(sol)}';
          detail = '양변에서 ${c}x${_sgnTerm(b)}를 정리하면 '
              '${_uNum(coeff)}x = ${_uNum(rhs)}야.\n'
              '따라서 x = ${_uNum(sol)}이야.';
        } else {
          final k = 2 + rng.nextInt(4);
          var m = 1 + rng.nextInt(5);
          if (m == k) m = k + 1;
          final n = (k - m) * sol + k * b;
          question = '$k(x${_sgnTerm(b)}) = ${m}x${_sgnTerm(n)} 의 해는?';
          final coeff = k - m;
          final rhs = n - k * b;
          final preferred = <int>[-sol, b, n];
          if (k != 0 && rhs % k == 0) preferred.add(rhs ~/ k);
          final wrong = anotherInt(rng, {sol}, preferred);
          correct = xEq(sol);
          options = [correct, xEq(wrong), noSol, infSol];
          summary = '전개·이항하면 ${_uNum(coeff)}x = ${_uNum(rhs)}\n'
              '→ x = ${_uNum(sol)}';
          detail = '좌변을 전개하면 ${k}x${_sgnTerm(k * b)}야.\n'
              '${m}x를 이항해서 정리하면 ${_uNum(coeff)}x = ${_uNum(rhs)}이므로 '
              'x = ${_uNum(sol)}이야.';
        }
      } else if (roll < 7) {
        var c = b + (rng.nextBool() ? 1 : -1) * (1 + rng.nextInt(5));
        if (c == b) c = b + 2;
        final mode = rng.nextInt(2);
        if (mode == 0) {
          question = '${a}x${_sgnTerm(b)} = ${a}x${_sgnTerm(c)} 의 해는?';
          final gap = c - b;
          detail = '양변에서 ${a}x를 빼면 ${_uNum(b)} = ${_uNum(c)}야.\n'
              '이항해서 정리하면 0·x = ${_uNum(gap)}야.\n'
              'x에 어떤 수를 넣어도 0 = ${_uNum(gap)}${_iGa(gap)} 될 수 없으니까 해가 없어.';
        } else {
          final k = 2 + rng.nextInt(3);
          final rightConst = k * b + (c - b);
          question = '$k(x${_sgnTerm(b)}) = ${k}x${_sgnTerm(rightConst)} 의 해는?';
          final gap = rightConst - k * b;
          detail = '좌변을 전개하면 ${k}x${_sgnTerm(k * b)}야.\n'
              '${k}x를 이항해서 정리하면 0·x = ${_uNum(gap)}야.\n'
              'x에 어떤 수를 넣어도 0 = ${_uNum(gap)}${_iGa(gap)} 될 수 없으니까 해가 없어.';
        }
        correct = noSol;
        final xs = twoXs(rng, [0, b, c, c - b, b - c, a, -b]);
        options = [correct, xEq(xs[0]), xEq(xs[1]), infSol];
        summary = '정리했더니 0·x = k (k ≠ 0)\n→ 항상 거짓\n해: 없음';
      } else {
        final mode = rng.nextInt(3);
        if (mode == 0) {
          final bTerm = _sgnTerm(b);
          question = '${a}x$bTerm = ${a}x$bTerm 의 해는?';
          detail = '양변이 똑같은 식이야. ${a}x를 이항하면 0·x = 0이야.\n'
              'x에 어떤 수를 넣어도 성립하니까 해는 모든 수야.';
        } else if (mode == 1) {
          final k = 2 + rng.nextInt(4);
          question = '$k(x${_sgnTerm(b)}) = ${k}x${_sgnTerm(k * b)} 의 해는?';
          detail = '좌변을 전개하면 ${k}x${_sgnTerm(k * b)}야. 우변과 똑같아.\n'
              '이항하면 0·x = 0이니까 해는 모든 수야.';
        } else {
          final minus = _uNum(-1)[0];
          question =
              '${a}x${_sgnTerm(b)} $minus ${a}x = ${_uNum(b)} 의 해는?';
          detail = '좌변에서 ${a}x $minus ${a}x = 0이니까 좌변은 ${_uNum(b)}야.\n'
              '${_uNum(b)} = ${_uNum(b)}는 x에 상관없이 늘 참이니까 해는 모든 수야.';
        }
        correct = infSol;
        final xs = twoXs(rng, [0, b, -b, a, -a]);
        options = [correct, xEq(xs[0]), xEq(xs[1]), noSol];
        summary = '정리했더니 0·x = 0\n→ 항상 참\n해: 모든 수';
      }

      if (!used.add(question)) continue;
      problems.add(
        _ineqMc(
          question: question,
          answer: 1,
          options: options,
          explanation: DualPaneText.encode(summary, detail),
        ),
      );
    }
    return problems;
  }

  /// M-EQ-15 비례식 방정식 a:b = c:x 등 (외항의 곱 = 내항의 곱)
  List<MathProblem> _generateProportionEquation(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-15');

    while (problems.length < count && attempts < count * 60) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 89 + attempts);
      final type = rng.nextInt(4);
      late final String question;
      late final String answer;
      late final String summary;
      late final String detail;

      if (type == 0) {
        // a:b = c:x  → x = b*c/a
        final a = 2 + rng.nextInt(8);
        final b = 1 + rng.nextInt(12);
        final c = 1 + rng.nextInt(12);
        if (a == b) continue; // a:b=1:1인 자명한 비는 피한다.
        if (a == 0) continue;
        final num = b * c;
        if (num % a != 0) continue; // 정수해
        final x = num ~/ a;
        question = '비례식 $a : $b = $c : x 에서 x의 값은?';
        answer = '$x';
        summary = '외항의 곱 = 내항의 곱\n'
            'a·x = b·c\n'
            '$a·x = $b·$c';
        detail =
            '비례식 a:b = c:x 에서\n'
            '외항 a,x 의 곱 = 내항 b,c 의 곱\n'
            '→ $a x = ${b * c}\n'
            '→ x = ${b * c}/$a = $x\n\n'
            '(일차방정식 ax=k 와 같은 마무리, Lv2)';
      } else if (type == 1) {
        // a:x = b:c  → x = a*c/b
        final a = 1 + rng.nextInt(10);
        final b = 2 + rng.nextInt(8);
        final c = 1 + rng.nextInt(12);
        if (b == c) continue; // b:c=1:1인 자명한 비는 피한다.
        final num = a * c;
        if (num % b != 0) continue;
        final x = num ~/ b;
        question = '비례식 $a : x = $b : $c 에서 x의 값은?';
        answer = '$x';
        summary = 'a·c = x·b\n'
            '$a·$c = x·$b\n'
            'x = ${a * c}/$b';
        detail =
            '외항 a,c / 내항 x,b\n'
            '→ $a · $c = x · $b\n'
            '→ ${a * c} = ${b}x\n'
            '→ x = $x';
      } else if (type == 2) {
        // x:a = b:c
        final a = 2 + rng.nextInt(8);
        final b = 1 + rng.nextInt(10);
        final c = 1 + rng.nextInt(10);
        if (b == c) continue; // b:c=1:1인 자명한 비는 피한다.
        final num = a * b;
        if (num % c != 0) continue;
        final x = num ~/ c;
        question = '비례식 x : $a = $b : $c 에서 x의 값은?';
        answer = '$x';
        summary = 'x·c = a·b\n'
            'x = $a·$b / $c';
        detail =
            'x·$c = $a·$b\n'
            '→ ${c}x = ${a * b}\n'
            '→ x = $x';
      } else {
        // 분수 형태 a/b = c/x
        final a = 1 + rng.nextInt(9);
        final b = 2 + rng.nextInt(8);
        final c = 1 + rng.nextInt(9);
        if (a == b) continue; // a:b=1:1인 자명한 비는 피한다.
        final num = b * c;
        if (num % a != 0) continue;
        final x = num ~/ a;
        question = '등식 $a/$b = $c/x 에서 x의 값은? (x≠0)';
        answer = '$x';
        summary = '교차곱\n'
            'a·x = b·c\n'
            '$a x = $b·$c';
        detail =
            '분수 등식 a/b = c/x 는\n'
            '비례식 a:b = c:x 와 같습니다.\n'
            '→ $a x = ${b * c}\n'
            '→ x = $x\n'
            '조건 x≠0 (분모).';
      }

      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: answer,
          explanation: DualPaneText.encode(summary, detail),
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-16 가감법 집중 — 계수 맞춤이 자연스러운 연립
  List<MathProblem> _generateLinearSystemElimination(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-16');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 97 + attempts);
      final x = rng.nextInt(9) - 4;
      final y = rng.nextInt(9) - 4;
      if (x == 0 && y == 0) continue;

      final mode = rng.nextInt(3);
      late final String eq1;
      late final String eq2;
      late final String summary;
      late final String detail;

      if (mode == 0) {
        // x+y / x−y 형태 → 더하면 2x
        final s = x + y;
        final d = x - y;
        eq1 = 'x + y = $s';
        eq2 = 'x − y = $d';
        summary = '가감법\n①+② → 2x\n①−② → 2y';
        detail =
            '①+②: 2x = ${2 * x} → x = $x\n'
            '①−②: 2y = ${2 * y} → y = $y\n'
            '검산: $eq1, $eq2';
      } else if (mode == 1) {
        // 같은 x계수
        final a = 2 + rng.nextInt(3);
        final b1 = 1 + rng.nextInt(4);
        var b2 = 1 + rng.nextInt(4);
        if (b1 == b2) b2 += 1;
        final c1 = a * x + b1 * y;
        final c2 = a * x + b2 * y;
        eq1 = _formatLinearEq(a, b1, c1);
        eq2 = _formatLinearEq(a, b2, c2);
        summary = 'x계수 같음 → ①−②로 x 소거';
        detail =
            '①−②: (${b1 - b2})y = ${c1 - c2}\n'
            '→ y = $y, 대입 → x = $x\n'
            '(가감법: 같은 계수 빼기)';
      } else {
        // y계수 반대 부호 → 더하기
        final a1 = 1 + rng.nextInt(3);
        final a2 = 1 + rng.nextInt(3);
        final b = 1 + rng.nextInt(3);
        final c1 = a1 * x + b * y;
        final c2 = a2 * x - b * y;
        eq1 = _formatLinearEq(a1, b, c1);
        eq2 = _formatLinearEq(a2, -b, c2);
        summary = 'y계수 반대 → ①+②로 y 소거';
        detail =
            '①+②: (${a1 + a2})x = ${c1 + c2}\n'
            '→ x = $x, 대입 → y = $y';
      }

      final question =
          '【가감법】다음 연립방정식의 해 (x, y)를 구하시오.\n$eq1\n$eq2';
      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: formatXYPairAnswer(x: '$x', y: '$y'),
          explanation: DualPaneText.encode(summary, detail),
          symbols: const ['x', 'y'],
          answerPrefix: '',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-17 대입법 집중 — 한 식이 x=… 또는 y=… 꼴
  List<MathProblem> _generateLinearSystemSubstitution(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-17');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 101 + attempts);
      final x = rng.nextInt(9) - 4;
      final y = rng.nextInt(9) - 4;
      if (x == 0 && y == 0) continue;

      final mode = rng.nextInt(3);
      late final String eq1;
      late final String eq2;
      late final String summary;
      late final String detail;

      if (mode == 0) {
        // y = mx + k
        final m = rng.nextInt(5) - 2;
        final k = y - m * x;
        final a = 1 + rng.nextInt(3);
        final b = 1 + rng.nextInt(3);
        final c = a * x + b * y;
        final kTerm = k == 0
            ? ''
            : k > 0
                ? ' + $k'
                : ' − ${-k}';
        final mPart = m == 0
            ? ''
            : m == 1
                ? 'x'
                : m == -1
                    ? '−x'
                    : '${m}x';
        final rhs = m == 0 ? '$k' : '$mPart$kTerm';
        eq1 = 'y = $rhs';
        eq2 = _formatLinearEq(a, b, c);
        summary = '대입법\n①에서 y를 ②에 대입';
        detail =
            '① y = $rhs 식을 ②에 넣으면\n'
            'x에 대한 일차방정식 → x = $x\n'
            '다시 ① → y = $y';
      } else if (mode == 1) {
        // x = my + k
        final m = rng.nextInt(5) - 2;
        final k = x - m * y;
        final a = 1 + rng.nextInt(3);
        final b = 1 + rng.nextInt(3);
        final c = a * x + b * y;
        final kTerm = k == 0
            ? ''
            : k > 0
                ? ' + $k'
                : ' − ${-k}';
        final mPart = m == 0
            ? ''
            : m == 1
                ? 'y'
                : m == -1
                    ? '−y'
                    : '${m}y';
        final rhs = m == 0 ? '$k' : '$mPart$kTerm';
        eq1 = 'x = $rhs';
        eq2 = _formatLinearEq(a, b, c);
        summary = '대입법\n①의 x를 ②에 대입';
        detail =
            'x = $rhs 식을 ②에 대입\n'
            '→ y = $y → x = $x';
      } else {
        // x + y = s, 2x − y = d  (solve x from first: x=s−y)
        final s = x + y;
        final a = 2 + rng.nextInt(2);
        final c = a * x - y;
        eq1 = 'x + y = $s';
        eq2 = _formatLinearEq(a, -1, c);
        final xOfY = s == 0 ? '−y' : '$s − y';
        summary = '① → x = $xOfY\n②에 대입';
        detail =
            'x = $xOfY 식을 ②에 넣으면\n'
            'y = $y, x = $x\n'
            '(한 문자를 다른 문자로 나타낸 뒤 대입)';
      }

      final question =
          '【대입법】다음 연립방정식의 해 (x, y)를 구하시오.\n$eq1\n$eq2';
      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: formatXYPairAnswer(x: '$x', y: '$y'),
          explanation: DualPaneText.encode(summary, detail),
          symbols: const ['x', 'y'],
          answerPrefix: '',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-18 절댓값 일차방정식 |ax+b|=c
  List<MathProblem> _generateAbsoluteLinearEquation(int count) {
    final out = <MathProblem>[];
    var guard = 0;
    String inner(int a) => a == 0 ? 'x' : a > 0 ? 'x − $a' : 'x + ${-a}';
    String one(int v) => 'x = ${_uNum(v)}';
    String two(int p, int q) {
      final lo = p < q ? p : q;
      final hi = p < q ? q : p;
      return 'x = ${_uNum(lo)} 또는 x = ${_uNum(hi)}';
    }

    while (out.length < count && guard < count * 40) {
      guard++;
      final kind = _random.nextInt(5);
      late final String question;
      late final String correct;
      late final List<String> distractors;
      late final String summary;
      late final String detail;

      if (kind == 0) {
        // |x − a| = b, b > 0
        final a = _random.nextInt(7) - 3;
        final b = 1 + _random.nextInt(6);
        final r1 = a + b;
        final r2 = a - b;
        question = '|${inner(a)}| = $b 의 해는?';
        correct = two(r1, r2);
        distractors = [
          one(r1),
          one(r2),
          '해 없음',
          two(-r1, -r2),
          if (a != 0) two(b, -b),
        ];
        summary = '|x − a| = b (b > 0)\n'
            'x − a = b 또는 x − a = −b';
        detail = a == 0
            ? '① 절댓값이 $b니까 x는 $b 또는 −$b야.\n'
                '따라서 $correct야.'
            : '① 절댓값이 $b니까 절댓값 안은 $b 또는 −$b야.\n'
                '② ${inner(a)} = $b 또는 ${inner(a)} = −$b야.\n'
                '③ x = ${_uNum(r1)} 또는 x = ${_uNum(r2)}야.\n'
                '따라서 $correct야.';
      } else if (kind == 1) {
        // |x − a| = 0
        var a = _random.nextInt(9) - 4;
        if (a == 0) a = 2;
        question = '|${inner(a)}| = 0 의 해는?';
        correct = one(a);
        distractors = [
          '해 없음',
          one(0),
          two(a, -a),
          '모든 수',
          one(-a),
        ];
        summary = '|A| = 0이면 A = 0\n해는 하나';
        detail = '① 절댓값이 0이 되는 건 절댓값 안이 0일 때뿐이야.\n'
            '② ${inner(a)} = 0이니까 x = ${_uNum(a)}야.\n'
            '따라서 $correct야.';
      } else if (kind == 2) {
        // |x − a| = b, b < 0 → 해 없음
        var a = _random.nextInt(7) - 3;
        if (a == 0) a = -2;
        final b = -(1 + _random.nextInt(5));
        question = '|${inner(a)}| = ${_uNum(b)} 의 해는?';
        correct = '해 없음';
        distractors = [
          one(a),
          two(a + b, a - b),
          one(a + b),
          '모든 수',
          one(-a),
        ];
        summary = '|A| ≥ 0 (항상)\n우변이 음수면 해 없음';
        detail = '① 절댓값은 항상 0 이상이야.\n'
            '② 그런데 우변이 ${_uNum(b)}로 음수야.\n'
            '③ 0 이상인 값이 음수와 같을 수는 없으니까 해가 없어.';
      } else if (kind == 3) {
        // |ax + b| = c, a > 0, c > 0
        final a = 2 + _random.nextInt(3);
        var p = _random.nextInt(5) - 2;
        if (p == 0) p = 1;
        final b = -a * p;
        final c = a * (1 + _random.nextInt(4));
        if ((c - b) % a != 0 || (-c - b) % a != 0) continue;
        final x1 = (c - b) ~/ a;
        final x2 = (-c - b) ~/ a;
        final bTerm = _sgnTerm(b);
        question = '|${a}x$bTerm| = $c 의 해는?';
        correct = two(x1, x2);
        distractors = [
          one(x1),
          one(x2),
          '해 없음',
          two(-x1, -x2),
          one(p),
        ];
        summary = '|ax + b| = c (c > 0)\n'
            'ax + b = c 또는 ax + b = −c';
        detail = '① ${a}x$bTerm = $c 또는 ${a}x$bTerm = −$c야.\n'
            '② ${a}x = ${_uNum(c - b)}이면 x = ${_uNum(x1)}, '
            '${a}x = ${_uNum(-c - b)}이면 x = ${_uNum(x2)}야.\n'
            '따라서 $correct야.';
      } else {
        // |x − a| = |x − b|
        final a = _random.nextInt(7) - 3;
        var b = _random.nextInt(7) - 3;
        if (a == b) b = a + 2;
        final sum = a + b;
        final mid = sum.isEven
            ? _uNum(sum ~/ 2)
            : sum < 0
                ? '−${-sum}/2'
                : '$sum/2';
        question = '|${inner(a)}| = |${inner(b)}| 의 해는?';
        correct = 'x = $mid';
        distractors = [
          one(a),
          one(b),
          two(a, b),
          '해 없음',
          '모든 수',
          if (sum != 0) one(0),
        ];
        summary = '|x − a| = |x − b| (a ≠ b)\n'
            'x = (a + b) / 2 (두 점의 한가운데)';
        detail = '① |x − a|는 수직선에서 x와 a 사이의 거리야.\n'
            '② ${_uNum(a)}와 ${_uNum(b)}에서 거리가 같은 점은 두 점의 한가운데야.\n'
            '③ x = (${_uNum(a)} + ${_paren(b)}) / 2 = $mid야.\n'
            '따라서 $correct야.';
      }

      final opts = _distinctQuadMcOptions(correct, distractors, _random);
      if (opts.toSet().length != 4 || opts.where((o) => o == correct).length != 1) {
        continue;
      }
      final ansIdx = opts.indexOf(correct) + 1;
      final stem = StringBuffer()..writeln(question);
      for (var i = 0; i < opts.length; i++) {
        stem.writeln('${i + 1}. ${opts[i]}');
      }
      out.add(
        MathProblem(
          question: stem.toString().trim(),
          answer: '$ansIdx',
          explanation: DualPaneText.encode(summary, detail),
        ),
      );
    }
    return out;
  }

  /// M-INEQ-18 절댓값 부등식 |x−a|<b, |x−a|>b 등
  List<MathProblem> _generateAbsoluteInequality(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap7494 = 0;
    while (out.length < count && cap7494++ < count * 50) {
      final kind = _random.nextInt(4);
      final a = _random.nextInt(7) - 3;
      final b = 2 + _random.nextInt(5);

      if (kind == 0) {
        // |x-a| < b → a-b < x < a+b
        final lo = a - b;
        final hi = a + b;
        out.add(_ineqMc(
          question: '|x ${a >= 0 ? '−' : '+'} ${a.abs()}| < $b 의 해는?',
          answer: 1,
          options: [
            '$lo < x < $hi',
            'x < $lo 또는 x > $hi',
            'x ≤ $lo 또는 x ≥ $hi',
            '$lo ≤ x ≤ $hi',
          ],
          explanation: DualPaneText.encode(
            '|x−a|<b (b>0)\n'
            '→ −b < x−a < b\n'
            '→ a−b < x < a+b',
            '안쪽 거리가 b보다 작다 → a를 중심으로 열린 구간.\n'
            '−$b < x−($a) < $b\n'
            '→ $lo < x < $hi\n'
            '끝점 미포함 (<).',
          ),
        ));
      } else if (kind == 1) {
        // |x-a| ≤ b
        final lo = a - b;
        final hi = a + b;
        out.add(_ineqMc(
          question: '|x ${a >= 0 ? '−' : '+'} ${a.abs()}| ≤ $b 의 해는?',
          answer: 1,
          options: [
            '$lo ≤ x ≤ $hi',
            '$lo < x < $hi',
            'x < $lo 또는 x > $hi',
            'x ≤ $lo 또는 x ≥ $hi',
          ],
          explanation: DualPaneText.encode(
            '|x−a|≤b\n'
            '→ a−b ≤ x ≤ a+b',
            '≤ 이므로 끝점 포함.\n'
            '→ $lo ≤ x ≤ $hi',
          ),
        ));
      } else if (kind == 2) {
        // |x-a| > b
        final lo = a - b;
        final hi = a + b;
        out.add(_ineqMc(
          question: '|x ${a >= 0 ? '−' : '+'} ${a.abs()}| > $b 의 해는?',
          answer: 1,
          options: [
            'x < $lo 또는 x > $hi',
            '$lo < x < $hi',
            'x ≤ $lo 또는 x ≥ $hi',
            '$lo ≤ x ≤ $hi',
          ],
          explanation: DualPaneText.encode(
            '|x−a|>b\n'
            '→ x−a < −b 또는 x−a > b',
            '중심에서 b보다 멀리 → 바깥 두 반직선.\n'
            'x < $lo 또는 x > $hi\n'
            '(끝점 미포함)',
          ),
        ));
      } else {
        // |x-a| ≥ b
        final lo = a - b;
        final hi = a + b;
        out.add(_ineqMc(
          question: '|x ${a >= 0 ? '−' : '+'} ${a.abs()}| ≥ $b 의 해는?',
          answer: 1,
          options: [
            'x ≤ $lo 또는 x ≥ $hi',
            'x < $lo 또는 x > $hi',
            '$lo ≤ x ≤ $hi',
            '$lo < x < $hi',
          ],
          explanation: DualPaneText.encode(
            '|x−a|≥b\n'
            '→ x≤a−b 또는 x≥a+b',
            '≥ 이므로 끝점 포함.\n'
            'x ≤ $lo 또는 x ≥ $hi',
          ),
        ));
      }
    }
    return out;
  }

  /// M-INEQ-19 연립·복합 부등식 a<x<b, 교·합
  List<MathProblem> _generateCompoundInequality(int count) {
    final out = <MathProblem>[];
    // 중복 제거로 만들 수 있는 문제 수가 모자라도 무한 반복하지 않도록 시도 횟수를 제한한다.
    var cap7591 = 0;
    while (out.length < count && cap7591++ < count * 50) {
      final kind = _random.nextInt(4);

      if (kind == 0) {
        // a < x < b 직접
        var lo = _random.nextInt(5) - 2;
        var hi = lo + 2 + _random.nextInt(4);
        out.add(_ineqMc(
          question: '$lo < x < $hi 와 같은 뜻인 연립부등식은?',
          answer: 1,
          options: [
            'x > $lo 그리고 x < $hi',
            'x < $lo 그리고 x > $hi',
            'x > $lo 또는 x < $hi',
            'x ≤ $lo 또는 x ≥ $hi',
          ],
          explanation: DualPaneText.encode(
            'a < x < b\n'
            '= (x>a) ∩ (x<b)',
            '동시에 성립 → 「그리고」(교집합).\n'
            '「또는」은 합집합이라 범위가 달라집니다.',
          ),
        ));
      } else if (kind == 1) {
        // solve system: x>a and x≤b
        final a = _random.nextInt(5) - 2;
        final b = a + 2 + _random.nextInt(4);
        out.add(_ineqMc(
          question: '연립부등식 x > $a,  x ≤ $b 의 해는?',
          answer: 1,
          options: [
            '$a < x ≤ $b',
            '$a ≤ x < $b',
            'x ≤ $a 또는 x > $b',
            'x ≥ $b',
          ],
          explanation: DualPaneText.encode(
            '교집합\n'
            'x>a 이고 x≤b',
            '수직선에서 겹치는 부분만.\n'
            '→ $a < x ≤ $b\n'
            '(왼쪽 미포함, 오른쪽 포함)',
          ),
        ));
      } else if (kind == 2) {
        final lo = _random.nextInt(5);
        final hi = lo + 3 + _random.nextInt(4);
        final shift = lo + hi;
        final gap = hi - lo;
        final loText = _uNum(lo);
        final hiText = _uNum(hi);
        out.add(_ineqMc(
          question: '|2x − $shift| ≥ $gap의 해는?',
          answer: 1,
          options: [
            'x ≤ $loText 또는 x ≥ $hiText',
            '$loText ≤ x ≤ $hiText',
            '$loText < x < $hiText',
            'x ≥ $loText 그리고 x ≤ $hiText',
          ],
          explanation:
              '|2x − $shift| ≥ $gap야.\n'
              '2x − $shift ≤ −$gap 또는 2x − $shift ≥ $gap야.\n'
              '2x ≤ ${2 * lo} 또는 2x ≥ ${2 * hi}야.\n'
              '따라서 x ≤ $loText 또는 x ≥ $hiText야.',
        ));
      } else {
        // two inequalities to solve then intersect: x+1>3 and 2x≤10
        final xLo = 2 + _random.nextInt(3); // from x+1 > xLo+1 → x > xLo
        final xHi = xLo + 2 + _random.nextInt(3);
        out.add(_ineqMc(
          question:
              '연립부등식\nx + 1 > ${xLo + 1}\n2x ≤ ${2 * xHi}\n의 해는?',
          answer: 1,
          options: [
            '$xLo < x ≤ $xHi',
            'x ≤ $xLo',
            'x > $xHi',
            '$xLo ≤ x < $xHi',
          ],
          explanation: DualPaneText.encode(
            '① x > $xLo\n'
            '② x ≤ $xHi\n'
            '→ 교집합',
            '① 이항: x > $xLo\n'
            '② ÷2: x ≤ $xHi\n'
            '동시에: $xLo < x ≤ $xHi',
          ),
        ));
      }
    }
    return out;
  }

  /// M-QUAD-27 합·곱 인수분해: x²+(p+q)x+pq → (x+p)(x+q)
  List<MathProblem> _generateQuadraticSumProductFactor(int count) {
    final out = <MathProblem>[];
    var guard = 0;
    while (out.length < count && guard < count * 40) {
      guard++;
      // roots p, q (as factors (x-p)(x-q) → sum p+q, prod pq with signs)
      // Use (x+r)(x+s) = x²+(r+s)x+rs with r,s nonzero int
      var r = _random.nextInt(9) - 4;
      var s = _random.nextInt(9) - 4;
      if (r == 0) r = 1;
      if (s == 0) s = -2;
      if (r == s) s = r == 4 ? r - 1 : r + 1;
      if (s == 0) s = 2;

      final sum = r + s;
      final prod = r * s;
      final sumTerm = sum == 0
          ? ''
          : sum > 0
              ? '+${sum}x'
              : '${sum}x';
      final prodTerm = prod == 0
          ? ''
          : prod > 0
              ? '+$prod'
              : '$prod';
      final polyQ = 'x²$sumTerm$prodTerm=0';

      final kind = _random.nextInt(3);
      if (kind == 0) {
        // ask factorization
        final correct = '(x${_signedConst(r)})(x${_signedConst(s)})';
        final alt = '(x${_signedConst(s)})(x${_signedConst(r)})';
        final wrongs = <String>{
          '(x${_signedConst(-r)})(x${_signedConst(-s)})',
          '(x${_signedConst(r)})(x${_signedConst(-s)})',
          '(x${_signedConst(sum)})(x${_signedConst(prod)})',
          '(x${_signedConst(r + 1)})(x${_signedConst(s)})',
          'x(x${_signedConst(sum)})',
        }
          ..remove(correct)
          ..remove(alt);
        final opts = _distinctQuadMcOptions(correct, wrongs.toList(), _random);
        final ansIdx = opts.indexOf(correct) + 1;
        if (ansIdx <= 0 || opts.toSet().length != 4) continue;
        final stem = StringBuffer()
          ..writeln('$polyQ 을 인수분해하면?')
          ..writeln('(순서는 상관없음)');
        for (var i = 0; i < opts.length; i++) {
          stem.writeln('${i + 1}. ${opts[i]}');
        }
        out.add(
          MathProblem(
            question: stem.toString().trim(),
            answer: '$ansIdx',
            explanation: DualPaneText.encode(
              '합 = $sum, 곱 = $prod\n'
              '두 수: $r, $s',
              'x²+(합)x+(곱) 에서\n'
              '「더해서 $sum, 곱해서 $prod」인 두 수 $r, $s\n'
              '→ (x${_signedConst(r)})(x${_signedConst(s)})\n'
              '검산: 전개하면 $polyQ',
            ),
          ),
        );
      } else if (kind == 1) {
        // ask roots of (x+r)(x+s)=0 → x=-r, -s
        final rootLo = -r < -s ? -r : -s;
        final rootHi = -r < -s ? -s : -r;
        final correct = 'x=$rootLo, $rootHi';
        final wrongs = <String>[
          'x=$r, $s',
          'x=$rootLo만',
          'x=$rootHi만',
          'x=${-rootLo}, ${-rootHi}',
          '해 없음',
          'x=0, $rootLo',
        ]..remove(correct);
        final opts = _distinctQuadMcOptions(correct, wrongs, _random);
        final ansIdx = opts.indexOf(correct) + 1;
        if (ansIdx <= 0 || opts.toSet().length != 4) continue;
        final stem = StringBuffer()..writeln('$polyQ 의 해는?');
        for (var i = 0; i < opts.length; i++) {
          stem.writeln('${i + 1}. ${opts[i]}');
        }
        out.add(
          MathProblem(
            question: stem.toString().trim(),
            answer: '$ansIdx',
            explanation: DualPaneText.encode(
              '합·곱으로 인수분해\n'
              '(x${_signedConst(r)})(x${_signedConst(s)})=0',
              'x=${-r} 또는 x=${-s}\n'
              '→ $correct\n'
              '(인수가 0이 되는 값)',
            ),
          ),
        );
      } else {
        // ask sum/product of the two numbers in (x+□)(x+△)
        final correct = '합 $sum, 곱 $prod';
        final wrongs = <String>[
          '합 $prod, 곱 $sum',
          '합 ${sum + 1}, 곱 $prod',
          '합 $sum, 곱 ${prod + 1}',
          '합 ${-sum}, 곱 $prod',
          '합 $r, 곱 $s',
        ];
        final opts = _distinctQuadMcOptions(correct, wrongs, _random);
        final ansIdx = opts.indexOf(correct) + 1;
        if (ansIdx <= 0 || opts.toSet().length != 4) continue;
        final stem = StringBuffer()
          ..writeln(
            '$polyQ 을 (x+□)(x+△)로 인수분해할 때\n□, △의 합과 곱으로 알맞은 것은?',
          );
        for (var i = 0; i < opts.length; i++) {
          stem.writeln('${i + 1}. ${opts[i]}');
        }
        out.add(
          MathProblem(
            question: stem.toString().trim(),
            answer: '$ansIdx',
            explanation: DualPaneText.encode(
              'x² + (합)x + (곱)\n'
              '합=$sum, 곱=$prod',
              '계수 읽기:\n'
              'x 계수 = 두 수의 합 = $sum\n'
              '상수항 = 두 수의 곱 = $prod\n'
              '→ 합 $sum, 곱 $prod 인 정수 쌍을 찾습니다.',
            ),
          ),
        );
      }
    }
    return out;
  }

  String _signedConst(int v) {
    if (v == 0) return '';
    if (v > 0) return '+$v';
    return '$v';
  }

  /// M-EQ-13 일차방정식 문장제 (빈출 번역 패턴)
  List<MathProblem> _generateEquationWordProblem(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-13');

    while (problems.length < count && attempts < count * 60) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 97 + attempts);
      final variant = rng.nextInt(11);
      late final String question;
      late final int x;
      late final String explanation;

      if (variant == 0) {
        final a = 2 + rng.nextInt(4);
        final b = 1 + rng.nextInt(8);
        x = 1 + rng.nextInt(10);
        final result = a * x + b;
        question = '어떤 수의 $a배에 $b를 더하면 $result이다. 이 수는?';
        explanation = '식: ${a}x + $b = $result → x = $x';
      } else if (variant == 1) {
        final a = 2 + rng.nextInt(4);
        final b = 1 + rng.nextInt(8);
        x = 2 + rng.nextInt(10);
        final result = a * x - b;
        if (result <= 0) continue;
        question = '어떤 수의 $a배에서 $b를 빼면 $result이다. 이 수는?';
        explanation = '식: ${a}x − $b = $result → x = $x';
      } else if (variant == 2) {
        final a = 1 + rng.nextInt(5);
        x = 1 + rng.nextInt(12);
        final result = x + a;
        question = '어떤 수에 $a를 더하면 $result이다. 이 수는?';
        explanation = '식: x + $a = $result → x = $x';
      } else if (variant == 3) {
        final a = 2 + rng.nextInt(3);
        final b = 1 + rng.nextInt(5);
        x = 1 + rng.nextInt(10);
        final result = a * (x + b);
        question = '어떤 수에 $b를 더한 값의 $a배는 $result이다. 이 수는?';
        explanation = '식: $a(x + $b) = $result → x = $x';
      } else if (variant == 4) {
        // 연속 정수: n+(n+1)=s
        x = 3 + rng.nextInt(12);
        final s = x + (x + 1);
        question = '연속하는 두 자연수의 합이 $s이다. 작은 수는?';
        explanation =
            '작은 수 x, 큰 수 x+1\n'
            'x+(x+1)=$s → 2x+1=$s → x=$x';
      } else if (variant == 5) {
        // 합·차 (사실상 연립 감각, 답은 한 수)
        final older = 10 + rng.nextInt(15);
        final younger = 5 + rng.nextInt(older - 4);
        final sum = older + younger;
        final diff = older - younger;
        question =
            '두 수의 합이 $sum, 차가 $diff이다. 큰 수는?';
        x = older;
        explanation =
            '큰 수 x, 작은 수 y\n'
            'x+y=$sum, x−y=$diff\n'
            '더하면 2x=${2 * older} → x=$older';
      } else if (variant == 6) {
        // 가격: 개수
        final price = 100 * (2 + rng.nextInt(5));
        final n = 2 + rng.nextInt(6);
        final total = price * n;
        x = n;
        question =
            '한 개에 ${price}원인 물건을 샀더니 값이 ${total}원이야. 몇 개를 샀을까?';
        explanation =
            '한 개의 값이 ${price}원이니까 개수를 x라 하면 ${price}x = $total이야.\n'
            '따라서 x = $n야.';
      } else if (variant == 7) {
        // 거리·속력: 거리 = 속력 × 시간
        final speed = 2 + rng.nextInt(5);
        x = 2 + rng.nextInt(6);
        final distance = speed * x;
        question = '시속 ${speed}km로 ${distance}km를 가는 데 걸리는 시간은?';
        explanation =
            '시간을 x시간으로 두면 ${speed}x = $distance야.\n'
            '양변을 $speed로 나누면 x = $x시간이야.';
      } else if (variant == 8) {
        // 농도: 10% 소금물에 물을 넣어 5%로 희석
        final base = 100 * (1 + rng.nextInt(4));
        x = base;
        question = '10% 소금물 ${base}g에 물을 xg 넣어 5% 소금물이 됐어. x는?';
        explanation =
            '소금의 양은 ${base}×0.1g이야.\n'
            '${base}×0.1 = (${base}+x)×0.05를 풀면 x = ${x}g야.';
      } else if (variant == 9) {
        // 일: 두 사람이 함께 한 일의 양
        final firstRate = 2 + rng.nextInt(4);
        final secondRate = 1 + rng.nextInt(3);
        x = 2 + rng.nextInt(5);
        final total = (firstRate + secondRate) * x;
        question =
            'A는 하루에 $firstRate개, B는 하루에 $secondRate개를 해. '
            '둘이 함께 $total개를 하려면 며칠이 걸릴까?';
        explanation =
            '하루 작업량은 ${firstRate + secondRate}개야.\n'
            '${firstRate + secondRate}x = $total이므로 x = $x일이야.';
      } else {
        // 나이: 두 사람의 나이 합과 차
        final gap = 3 + rng.nextInt(5);
        final younger = 8 + rng.nextInt(8);
        final total = younger + (younger + gap);
        x = younger;
        question =
            '누나가 동생보다 $gap살 많고 두 사람의 나이 합이 $total살이야. '
            '동생의 나이는?';
        explanation =
            '동생 나이를 x살로 두면 누나는 x+$gap살이야.\n'
            'x+(x+$gap)=$total → 2x=${2 * younger} → x=$x살이야.';
      }

      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation: explanation,
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// ax + b = cx + d  →  x = (d - b) / (a - c)
  /// a=c 이면 항등식(0=0) 또는 모순(0=k) → 일반 일차방정식 레벨에서는 배제
  /// (특수해는 M-EQ-14에서 별도 학습).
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
      // 방어: 계수 차이 0 또는 해 검증 실패 시 스킵
      if (a == c) continue;
      if ((a - c) * x != (d - b)) continue;
      final bTerm = b == 0
          ? ''
          : b > 0
              ? ' + $b'
              : ' − ${-b}';
      final dTerm = d == 0
          ? ''
          : d > 0
              ? ' + $d'
              : ' − ${-d}';
      final left = '${a}x$bTerm';
      final right = '${c}x$dTerm';
      if (left == right) continue; // 동일 식 항등 배제
      final question = '$left = $right';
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

  // ══════════════════════════════════════════════════════════
  // P0: M-EQ-05~10 (분수·소수 / 분자·분모 다항 / 연립)
  // ══════════════════════════════════════════════════════════

  /// M-EQ-05 분수·소수 계수 일차방정식 (빈출: ×LCD / 소수→정수)
  List<MathProblem> _generateFractionDecimalEquation(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-05');

    while (problems.length < count && attempts < count * 60) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 131 + attempts);
      final mode = rng.nextInt(4);
      late final String question;
      late final String answer;
      late final String explanation;

      if (mode == 0) {
        // x/a ± b = c  (x는 a의 배수)
        final a = 2 + rng.nextInt(5);
        final quot = rng.nextInt(7) - 3;
        if (quot == 0) continue;
        final x = a * quot;
        final b = rng.nextInt(9) - 4;
        final c = quot + b;
        final bStr = b == 0
            ? ''
            : b > 0
                ? ' + $b'
                : ' − ${-b}';
        question = 'x/$a$bStr = $c';
        answer = '$x';
        explanation =
            'x/$a = ${c - b}\n'
            '→ x = $a × ${c - b} = $x\n'
            '(양변에 $a를 곱해도 같음)';
      } else if (mode == 1) {
        // (ax)/b = c  (정수 해)
        final b = 2 + rng.nextInt(5);
        final a = 2 + rng.nextInt(4);
        final x = rng.nextInt(9) - 4;
        if (x == 0) continue;
        final num = a * x;
        if (num % b != 0) continue;
        final c = num ~/ b;
        question = '${a}x/$b = $c';
        answer = '$x';
        explanation =
            '양변×$b: ${a}x = ${a * x}\n'
            '→ x = $x';
      } else if (mode == 2) {
        // 소수 계수 0.5x 또는 0.2x
        final b = 1 + rng.nextInt(8);
        if (rng.nextBool()) {
          final x = 2 * (1 + rng.nextInt(6));
          final c = x ~/ 2 + b;
          question = '0.5x + $b = $c';
          answer = '$x';
          explanation =
              '0.5x = x/2. 양변×2:\n'
              'x + ${2 * b} = ${2 * c} → x = $x';
        } else {
          final x = 5 * (1 + rng.nextInt(5));
          final c = x ~/ 5 + b;
          question = '0.2x + $b = $c';
          answer = '$x';
          explanation =
              '양변×5: x + ${5 * b} = ${5 * c} → x = $x';
        }
      } else {
        // x/a + x/b = c
        final a = 2 + rng.nextInt(3);
        final b = a + 1 + rng.nextInt(3);
        final L = lcm(a, b);
        final k = 1 + rng.nextInt(4);
        final x = L * k;
        final right = x ~/ a + x ~/ b;
        question = 'x/$a + x/$b = $right';
        answer = '$x';
        explanation =
            '양변×$L: ${L ~/ a}x + ${L ~/ b}x = ${right * L}\n'
            '→ ${L ~/ a + L ~/ b}x = ${right * L}\n'
            '→ x = $x';
      }

      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: answer,
          explanation: explanation,
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-06 분자 다항: (ax±b)/c = d
  List<MathProblem> _generateNumeratorPolynomialEquation(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-06');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 97 + attempts);
      final c = 2 + rng.nextInt(5);
      final a = 1 + rng.nextInt(4);
      final b = rng.nextInt(9) - 4;
      final x = rng.nextInt(11) - 5;
      if (x == 0 && a == 0) continue;
      final num = a * x + b;
      // prefer integer right side
      if (num % c != 0) continue;
      final d = num ~/ c;
      final inner = b == 0
          ? (a == 1 ? 'x' : a == -1 ? '−x' : '${a}x')
          : '${a == 1 ? 'x' : a == -1 ? '−x' : '${a}x'}${b > 0 ? ' + $b' : ' − ${-b}'}';
      final question = '($inner)/$c = $d';
      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation:
              '양변×$c: $inner = ${d * c}\n'
              '→ ${a == 1 ? 'x' : '${a}x'} = ${d * c - b}\n'
              '→ x = $x',
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-07 분모에 x: k/(x±m)=n 또는 (x±a)/(x±b)=c  (정수 해, 정의역 주의)
  List<MathProblem> _generateDenominatorPolynomialEquation(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-07');

    while (problems.length < count && attempts < count * 60) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 101 + attempts);
      final mode = rng.nextInt(3);
      late final String question;
      late final int x;
      late final String explanation;

      if (mode == 0) {
        // k/(x-m) = n  →  k = n(x-m)
        final m = 1 + rng.nextInt(4);
        final n = 1 + rng.nextInt(4);
        x = m + (1 + rng.nextInt(5)); // x ≠ m
        final k = n * (x - m);
        if (k == 0) continue;
        question = '$k/(x − $m) = $n';
        explanation =
            '분모는 0이 아니니까 x ≠ $m이야.\n'
            '양변에 (x−$m)${_eulReul(m)} 곱하면 $k = $n(x−$m)이야.\n'
            '$k = ${_coefX(n)} − ${n * m}야.\n'
            '${_coefX(n)} = ${k + n * m}${_inikka(k + n * m)} x = $x야.\n'
            '따라서 x=$x야.';
      } else if (mode == 1) {
        // k/(x+m) = n
        final m = 1 + rng.nextInt(4);
        final n = 1 + rng.nextInt(4);
        x = rng.nextInt(9) - 4;
        if (x == -m || x == 0) continue;
        final k = n * (x + m);
        if (k == 0) continue;
        question = '$k/(x + $m) = $n';
        explanation =
            '분모는 0이 아니니까 x ≠ ${_uNum(-m)}이야.\n'
            '양변에 (x+$m)${_eulReul(m)} 곱하면 $k = $n(x+$m)이야.\n'
            '$k = ${_coefX(n)} + ${n * m}야.\n'
            '${_coefX(n)} = ${_uNum(k - n * m)}${_inikka(k - n * m)} x = ${_uNum(x)}야.\n'
            '따라서 x=${_uNum(x)}야.';
      } else {
        // (x+a)/(x+b) = c  → x+a = c(x+b)
        final b = rng.nextInt(5) - 2;
        final c = 2 + rng.nextInt(3);
        x = rng.nextInt(9) - 4;
        if (x + b == 0) continue;
        final a = c * (x + b) - x;
        // a can be anything
        final aStr = a >= 0 ? '+ $a' : '− ${-a}';
        final bStr = b == 0
            ? 'x'
            : b > 0
                ? 'x + $b'
                : 'x − ${-b}';
        final numStr = a == 0
            ? 'x'
            : 'x $aStr';
        question = '($numStr)/($bStr) = $c';
        final rightConst = c * b;
        final rightShown = rightConst == 0
            ? _coefX(c)
            : rightConst > 0
                ? '${_coefX(c)} + $rightConst'
                : '${_coefX(c)} − ${-rightConst}';
        explanation =
            '분모는 0이 아니니까 $bStr ≠ 0이야.\n'
            '양변에 ($bStr)을 곱하면 $numStr = $c($bStr)야.\n'
            '우변을 풀면 $rightShown야.\n'
            'x항을 한쪽으로 모으면 x = $x야.\n'
            '따라서 x=$x야.';
      }

      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: '$x',
          explanation: explanation,
          symbols: const ['x'],
          answerPrefix: 'x=',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-08 연립 기초: ax+by=c, dx+ey=f (가감법, 정수 해)
  List<MathProblem> _generateLinearSystemBasic(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-08');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 89 + attempts);
      final x = rng.nextInt(9) - 4;
      final y = rng.nextInt(9) - 4;
      if (x == 0 && y == 0) continue;

      // two equations with integer coeffs
      final a1 = 1 + rng.nextInt(4);
      final b1 = 1 + rng.nextInt(4);
      final a2 = 1 + rng.nextInt(4);
      var b2 = 1 + rng.nextInt(4);
      // avoid proportional systems (infinite/no unique) when possible
      if (a1 * b2 == a2 * b1) b2 += 1;

      final c1 = a1 * x + b1 * y;
      final c2 = a2 * x + b2 * y;

      if (a1 * b2 == a2 * b1) continue;
      final eq1 = _formatLinearEq(a1, b1, c1);
      final eq2 = _formatLinearEq(a2, b2, c2);
      final xCoef = a1 * b2 - a2 * b1;
      final xRhs = c1 * b2 - c2 * b1;
      if (xCoef == 0 || xRhs != xCoef * x) continue;
      final yRhs = c1 - a1 * x;
      final question = '다음 연립방정식의 해 (x, y)는?\n$eq1\n$eq2';
      if (!used.add(question)) continue;

      final ansX = '$x';
      final ansY = '$y';
      // y 계수가 같으면 곱할 필요 없이 바로 뺀다.
      final sameY = b1 == b2;
      final shownCoef = sameY ? a1 - a2 : xCoef;
      final shownRhs = sameY ? c1 - c2 : xRhs;
      final elimLine = sameY
          ? '①에서 ②를 빼면 y가 사라져.'
          : b2 == 1
              ? '②에 ${_paren(b1)}${_eulReul(b1)} 곱한 뒤 ①에서 빼면 y가 사라져.'
              : b1 == 1
                  ? '①에 ${_paren(b2)}${_eulReul(b2)} 곱한 뒤 ②를 빼면 y가 사라져.'
                  : '①에 ${_paren(b2)}${_eulReul(b2)} 곱하고 ②에 ${_paren(b1)}${_eulReul(b1)} 곱한 뒤 빼면 y가 사라져.';
      final xCoefText = shownCoef == 1
          ? 'x'
          : shownCoef == -1
              ? '−x'
              : '${_uNum(shownCoef)}x';
      final yCoefText = b1 == 1
          ? 'y'
          : b1 == -1
              ? '−y'
              : '${_uNum(b1)}y';
      problems.add(
        MathProblem(
          question: question,
          answer: formatXYPairAnswer(x: ansX, y: ansY),
          explanation:
              '① $eq1\n'
              '② $eq2\n'
              '$elimLine\n'
              '$xCoefText = ${_uNum(shownRhs)}${_inikka(shownRhs)} x = ${_uNum(x)}야.\n'
              '①에 x = ${_uNum(x)}${_eulReul(x)} 넣으면 $yCoefText = ${_uNum(yRhs)}야.\n'
              '따라서 x = ${_uNum(x)}, y = ${_uNum(y)}야.',
          symbols: const ['x', 'y'],
          answerPrefix: '',
        ),
      );
    }
    return problems;
  }

  String _formatLinearEq(int a, int b, int c) {
    final xPart = a == 1
        ? 'x'
        : a == -1
            ? '−x'
            : '${a}x';
    final yPart = b == 1
        ? '+ y'
        : b == -1
            ? '− y'
            : b > 0
                ? '+ ${b}y'
                : '− ${-b}y';
    return '$xPart $yPart = $c';
  }

  /// M-EQ-09 연립 + 괄호: a(x±y)=…, x−y=…
  List<MathProblem> _generateLinearSystemParen(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-09');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 91 + attempts);
      final x = rng.nextInt(9) - 4;
      final y = rng.nextInt(9) - 4;
      if (x == 0 && y == 0) continue;

      final mode = rng.nextInt(3);
      late final String eq1;
      late final String eq2;
      late final String explanation;

      if (mode == 0) {
        // k(x+y)=c1, x-y=c2
        final k = 2 + rng.nextInt(3);
        final c1 = k * (x + y);
        final c2 = x - y;
        eq1 = '$k(x + y) = $c1';
        eq2 = 'x − y = $c2';
        explanation =
            '①÷$k: x + y = ${x + y}\n'
            '②: x − y = $c2\n'
            '①+②: 2x = ${2 * x} → x = $x\n'
            'y = $y';
      } else if (mode == 1) {
        final k = 2 + rng.nextInt(3);
        final c1 = k * (x - y);
        final c2 = x + y;
        eq1 = '$k(x − y) = $c1';
        eq2 = 'x + y = $c2';
        explanation =
            '①÷$k: x − y = ${x - y}\n'
            '②: x + y = $c2\n'
            '→ x = $x, y = $y';
      } else {
        // 2(x+y)+y = ..., x-2y = ...
        final c2 = x - 2 * y;
        final c1 = 2 * (x + y) + y; // 2x+3y
        eq1 = '2(x + y) + y = $c1';
        eq2 = 'x − 2y = $c2';
        explanation =
            '① 전개: 2x + 2y + y = $c1 → 2x + 3y = $c1\n'
            '②와 연립 → x = $x, y = $y';
      }

      final question = '다음 연립방정식의 해 (x, y)를 구하시오.\n$eq1\n$eq2';
      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: formatXYPairAnswer(x: '$x', y: '$y'),
          explanation: explanation,
          symbols: const ['x', 'y'],
          answerPrefix: '',
        ),
      );
    }
    return problems;
  }

  /// M-EQ-10 연립 + 분수: x/a + y/b = …
  List<MathProblem> _generateLinearSystemFraction(int count) {
    final used = <String>{};
    final problems = <MathProblem>[];
    var attempts = 0;
    final baseSeed = levelIdSeed('M-EQ-10');

    while (problems.length < count && attempts < count * 50) {
      attempts++;
      final rng = Random(baseSeed + problems.length * 93 + attempts);
      // pick x,y so fractions clear nicely
      final x = 2 * (1 + rng.nextInt(5));
      final y = 2 * (1 + rng.nextInt(5));
      final mode = rng.nextInt(2);

      late final String eq1;
      late final String eq2;
      late final String explanation;

      if (mode == 0) {
        // x/2 + y/2 = s, x - y = d
        final s = x ~/ 2 + y ~/ 2;
        final d = x - y;
        eq1 = 'x/2 + y/2 = $s';
        eq2 = 'x − y = $d';
        explanation =
            '①×2: x + y = ${2 * s}\n'
            '②: x − y = $d\n'
            '→ x = $x, y = $y';
      } else {
        // x/2 + y/3 = s (need x,y such that divisible)
        final x2 = 6 * (1 + rng.nextInt(3));
        final y2 = 6 * (1 + rng.nextInt(3));
        final s = x2 ~/ 2 + y2 ~/ 3;
        final d = x2 - y2;
        eq1 = 'x/2 + y/3 = $s';
        eq2 = 'x − y = $d';
        explanation =
            '①×6: 3x + 2y = ${6 * s}\n'
            '②와 연립 → x = $x2, y = $y2';
        final question =
            '다음 연립방정식의 해 (x, y)를 구하시오.\n$eq1\n$eq2';
        if (!used.add(question)) continue;
        problems.add(
          MathProblem(
            question: question,
            answer: formatXYPairAnswer(x: '$x2', y: '$y2'),
            explanation: explanation,
            symbols: const ['x', 'y'],
            answerPrefix: '',
          ),
        );
        continue;
      }

      final question = '다음 연립방정식의 해 (x, y)를 구하시오.\n$eq1\n$eq2';
      if (!used.add(question)) continue;
      problems.add(
        MathProblem(
          question: question,
          answer: formatXYPairAnswer(x: '$x', y: '$y'),
          explanation: explanation,
          symbols: const ['x', 'y'],
          answerPrefix: '',
        ),
      );
    }
    return problems;
  }
}

// ── 중등 방정식·부등식·이차방정식 문항 글 다듬기 ──
// 생성 문항의 질문·해설·힌트에 공통 적용한다 (답 문자열은 건드리지 않는다).
// 1) 존댓말·해라체 끝맺음 → 반말
// 2) 하이픈 음수 → 유니코드 마이너스, '+ −' 같은 겹친 부호, '0x' 항, '1x' 계수 정리
// 3) 숫자·식 뒤 조사(이야/야, 을/를, 은/는, 이/가, 과/와, 으로/로 …)를 받침에 맞춤

/// 문항 하나를 다듬어 새 MathProblem으로 돌려준다.
MathProblem polishMiddleEquationProblem(MathProblem p) {
  final q = polishMiddleEquationText(p.question);
  final e = polishMiddleEquationText(p.explanation);
  final h = p.hint == null ? null : polishMiddleEquationText(p.hint!);
  if (q == p.question && e == p.explanation && h == p.hint) return p;
  return MathProblem(
    question: q,
    answer: p.answer,
    explanation: e,
    hint: h,
    intermediateSteps: p.intermediateSteps,
    symbols: p.symbols,
    horizontalLayout: p.horizontalLayout,
    answerPrefix: p.answerPrefix,
    functionExtras: p.functionExtras,
    geometryExtras: p.geometryExtras,
    animalCounter: p.animalCounter,
    fractionShading: p.fractionShading,
    isOxQuiz: p.isOxQuiz,
    blackboardPages: p.blackboardPages,
    multipleChoiceGridLayout: p.multipleChoiceGridLayout,
    practiceTypeId: p.practiceTypeId,
  );
}

/// 중등 방정식 라인 글 다듬기 (반말·기호·조사).
/// 객관식 보기 '해가 없다'·'해가 무수히 많다'는 보기 문구를 그대로 둔다.
String polishMiddleEquationText(String text) {
  if (text.isEmpty) return text;
  const keepNo = '<<HAE_EOPDA>>';
  const keepInf = '<<HAE_MUSU>>';
  var t = text
      .replaceAll('해가 없다', keepNo)
      .replaceAll('해가 무수히 많다', keepInf);
  t = _middleInformal(t);
  t = _middleNotation(t);
  t = fixMiddleMathJosa(t);
  return t.replaceAll(keepNo, '해가 없다').replaceAll(keepInf, '해가 무수히 많다');
}

const _middleEnd = r'''(?=$|[\s,.?!)\]:;'"~…])''';

// 긴 것부터. (존댓말/해라체, 반말)
const _middleEndings = <List<String>>[
  ['외워두세요', '외워 둬'],
  ['확인하세요', '확인해'],
  ['기억하세요', '기억해'],
  ['주의하세요', '주의해'],
  ['구하세요', '구해'],
  ['고르세요', '골라'],
  ['구하시오', '구해'],
  ['고르시오', '골라'],
  ['나타내시오', '나타내'],
  ['쓰시오', '써'],
  ['놓아봅시다', '놓아 보자'],
  ['봅시다', '보자'],
  ['두었습니다', '두었어'],
  ['았습니다', '았어'],
  ['었습니다', '었어'],
  ['있습니다', '있어'],
  ['없습니다', '없어'],
  ['않습니다', '않아'],
  ['같습니다', '같아'],
  ['맞습니다', '맞아'],
  ['짧습니다', '짧아'],
  ['찾습니다', '찾아'],
  ['묶습니다', '묶어'],
  ['놓습니다', '놓아'],
  ['많습니다', '많아'],
  ['작습니다', '작아'],
  ['좋습니다', '좋아'],
  ['넣습니다', '넣어'],
  ['읽습니다', '읽어'],
  ['깔끔합니다', '깔끔해'],
  ['지저분합니다', '지저분해'],
  ['만족합니다', '만족해'],
  ['아닙니다', '아니야'],
  ['됩니다', '돼'],
  ['합니다', '해'],
  ['나옵니다', '나와'],
  ['고릅니다', '골라'],
  ['바꿉니다', '바꿔'],
  ['버립니다', '버려'],
  ['씁니다', '써'],
  ['둡니다', '둬'],
  ['줄입니다', '줄여'],
  ['쪼갭니다', '쪼개'],
  ['풀립니다', '풀려'],
  ['나타냅니다', '나타내'],
  ['달라집니다', '달라져'],
  ['커집니다', '커져'],
  ['작아집니다', '작아져'],
  ['뺍니다', '빼'],
  ['나눕니다', '나눠'],
  ['만듭니다', '만들어'],
  ['줍니다', '줘'],
  ['있어요', '있어'],
  ['없어요', '없어'],
  ['중요해요', '중요해'],
  ['해요', '해'],
  ['돼요', '돼'],
  ['인수분해한다', '인수분해해'],
  ['요약한다', '요약해'],
  ['적용한다', '적용해'],
  ['제곱한다', '제곱해'],
  ['구한다', '구해'],
  ['더한다', '더해'],
  ['한다', '해'],
  ['된다', '돼'],
  ['뺀다', '빼'],
  ['묶는다', '묶어'],
  ['뽑는다', '뽑아'],
  ['않는다', '않아'],
  ['읽는다', '읽어'],
  ['있다', '있어'],
  ['없다', '없어'],
  ['같다', '같아'],
  ['아니다', '아니야'],
];

final List<(RegExp, String)> _middleEndingRules = [
  for (final e in _middleEndings) (RegExp('${e[0]}$_middleEnd'), e[1]),
];

String _middleInformal(String text) {
  var t = text;
  for (final (re, to) in _middleEndingRules) {
    t = t.replaceAll(re, to);
  }
  // 서술격 조사: 입니다/이에요/예요 → 이야/야, 숫자·식 뒤 '이다' → 이야/야
  t = t.replaceAllMapped(
    RegExp('(입니다|이에요|예요)$_middleEnd'),
    (m) {
      final before = t.substring(0, m.start);
      final b = _middleTailBatchim(before, hangul: true);
      return b == 0 ? '야' : '이야';
    },
  );
  t = t.replaceAllMapped(
    RegExp('(?<=[0-9A-Za-z²³)\\]])이다$_middleEnd'),
    (m) => '이야',
  );
  return t;
}

String _middleNotation(String text) {
  var t = text;
  // 음수 하이픈 → 유니코드 마이너스
  t = t.replaceAllMapped(
    RegExp(r'(^|[\s(=,±+×÷/<>≤≥:\[{·])-(?=[0-9a-zA-Z(√.])', multiLine: true),
    (m) => '${m[1]}−',
  );
  t = t.replaceAll(RegExp(r'(?<=[0-9a-z²³)\]])-(?=[0-9a-zA-Z(√])'), '−');
  // '= - 1' 처럼 띄어 쓴 음수 부호
  t = t.replaceAllMapped(
    RegExp(r'([=(,:→±]\s)-\s(?=[0-9a-z(√])'),
    (m) => '${m[1]}−',
  );
  // 항 사이 ' - ' (x² - 3x, 5 - 2)
  t = t.replaceAll(RegExp(r'(?<=[0-9a-zA-Z²³)\]]) - (?=[0-9a-zA-Z(√])'), ' − ');
  // 겹친 부호: '+ −3' → '− 3', '− −3' → '+ 3'
  t = t.replaceAllMapped(
    RegExp(r'( ?)\+ ?−( ?)(?=[0-9a-zA-Z(√])'),
    (m) => m[1]!.isEmpty ? '−' : ' − ',
  );
  t = t.replaceAllMapped(
    RegExp(r'( ?)− ?−( ?)(?=[0-9])'),
    (m) => m[1]!.isEmpty ? '+' : ' + ',
  );
  // 0x 항 지우기, 1x → x
  t = t.replaceAll(RegExp(r' [+−] 0[xy](?![0-9²])'), '');
  t = t.replaceAll(RegExp(r'(?<=[0-9a-zA-Z²)])[+−]0[xy](?![0-9²])'), '');
  t = t.replaceAllMapped(
    RegExp(r'(?<![0-9.,/])1([xy])(?![0-9])'),
    (m) => m[1]!,
  );
  return t;
}

final RegExp _middleJosa = RegExp(
  '(이야|이니까|이라서|이면|으로|이|야|니까|라서|면|로|은|는|을|를|가|과|와)'
  "(?=\$|[\\s,.?!)\\]·:;'\"~…(])",
);

/// 숫자·문자식 뒤 조사를 받침에 맞게 고친다. 한글 뒤 조사는 건드리지 않는다.
String fixMiddleMathJosa(String text) {
  return text.replaceAllMapped(_middleJosa, (m) {
    final b = _middleTailBatchim(text.substring(0, m.start));
    if (b == null) return m[0]!;
    final has = b != 0;
    final rieul = b == 2;
    switch (m[1]) {
      case '이야':
      case '야':
        return has ? '이야' : '야';
      case '이니까':
      case '니까':
        return has ? '이니까' : '니까';
      case '이라서':
      case '라서':
        return has ? '이라서' : '라서';
      case '이면':
      case '면':
        return has ? '이면' : '면';
      case '으로':
      case '로':
        return has && !rieul ? '으로' : '로';
      case '은':
      case '는':
        return has ? '은' : '는';
      case '을':
      case '를':
        return has ? '을' : '를';
      case '이':
      case '가':
        return has ? '이' : '가';
      case '과':
      case '와':
        return has ? '과' : '와';
    }
    return m[0]!;
  });
}

/// 글 끝 토큰의 받침: 0 없음, 1 있음, 2 ㄹ 받침, null 판단 안 함(한글 등).
int? _middleTailBatchim(String before, {bool hangul = false}) {
  var s = before;
  while (s.isNotEmpty && (s.endsWith(')') || s.endsWith(']') || s.endsWith('|'))) {
    s = s.substring(0, s.length - 1);
  }
  if (s.isEmpty) return null;
  final last = s[s.length - 1];
  final code = last.codeUnitAt(0);
  if (code >= 0xAC00 && code <= 0xD7A3) {
    // 한글 뒤 조사는 단어 일부일 수 있어(증가, 같이) 서술격 조사에만 쓴다.
    if (!hangul) return null;
    final jong = (code - 0xAC00) % 28;
    if (jong == 0) return 0;
    return jong == 8 ? 2 : 1;
  }
  if (last == '²' || last == '³') {
    // cm², m² 는 '…미터'로 읽는다.
    final prev = s.length >= 2 ? s[s.length - 2] : '';
    return prev == 'm' ? 0 : 1;
  }
  if (RegExp(r'[0-9]').hasMatch(last)) {
    // 분수 a/b는 'b분의 a'로 읽으니 분자로 판단한다.
    final frac = RegExp(r'(?<![0-9])([0-9]+)/[0-9]+$').firstMatch(s);
    if (frac != null) s = s.substring(0, s.length - frac[0]!.length) + frac[1]!;
    final num = RegExp(r'[0-9]+$').firstMatch(s)![0]!;
    final dot = s.length > num.length && s[s.length - num.length - 1] == '.';
    final lastDigit = num[num.length - 1];
    if (!dot && num.length > 1 && num.endsWith('0')) {
      // 10, 100, 1000, 10000 … 십·백·천·만 모두 받침(ㄹ 아님)
      return 1;
    }
    const sound = {'0': 1, '1': 2, '2': 0, '3': 1, '4': 0, '5': 0, '6': 1, '7': 2, '8': 2, '9': 0};
    return sound[lastDigit];
  }
  final prev = s.length >= 2 ? s[s.length - 2] : '';
  final afterDigit = RegExp(r'[0-9]').hasMatch(prev);
  switch (last) {
    case 'm':
      return afterDigit || prev == 'c' || prev == 'k' || prev == 'm' ? 0 : 1;
    case 'g':
      return afterDigit || prev == 'k' ? 1 : 0;
    case 'L':
    case '%':
    case '°':
    case 'π':
    case 'α':
    case 'β':
      return 0;
    case 'n':
      return 1;
    case 'l':
    case 'r':
      return 2;
  }
  if (RegExp(r'[A-Za-z]').hasMatch(last)) return 0;
  return null;
}
