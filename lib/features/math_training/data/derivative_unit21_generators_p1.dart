import 'dart:math';

import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// Word 21단원 「몫의 미분법 [심화·미적분Ⅰ 선행]」 문항 생성기.
abstract final class DerivativeUnit21GeneratorsP1 {
  static const supportedTypeIds = <String>{
    'd19_fix_formula',
    'd19_table_value',
    'd19_domain_cancel',
    'd19_const_cond',
    'd19_reciprocal_special',
    'd19_point_derivative',
  };

  static MathProblem? generate(String typeId, Random random) => switch (typeId) {
    'd19_fix_formula' => _fixFormula(random),
    'd19_table_value' => _tableValue(random),
    'd19_domain_cancel' => _domainCancel(random),
    'd19_const_cond' => _constantCondition(random),
    'd19_reciprocal_special' => _reciprocalSpecial(random),
    'd19_point_derivative' => _pointDerivative(random),
    _ => null,
  };

  static MathProblem _fixFormula(Random random) {
    final mode = random.nextInt(4);
    final p = 1 + random.nextInt(6);
    final q = 1 + random.nextInt(6);
    if (mode == 0) {
      return _mc(
        'd19_fix_formula',
        'u(a)=$p, u′(a)=$q, v(a)=${q + 1}, v′(a)=${p + 1}이고 v(a)≠0이다. (u/v)′(a)를 구할 때 사용할 식은?',
        '(u′(a)v(a)−u(a)v′(a))/v(a)²',
        const [
          '(u(a)v′(a)−u′(a)v(a))/v(a)²',
          'u′(a)/v′(a)',
          '(u′(a)v(a)+u(a)v′(a))/v(a)²',
          '(u′(a)v(a)−u(a)v′(a))/v(a)',
        ],
        '몫의 미분은 앞을 미분한 항에서 뒤를 미분한 항을 빼고, 원래 분모를 제곱해. 따라서 (u′v−uv′)/v²을 써야 해.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd19_fix_formula',
        '학생이 (f/g)′=(fg′−f′g)/g²이라고 썼다. 가장 정확한 교정은?',
        '분자의 두 항 순서를 바꾸어 (f′g−fg′)/g²로 쓴다.',
        const [
          '분모만 g로 바꾼다.',
          '분자의 빼기를 더하기로 바꾼다.',
          'f′/g′로 바꾼다.',
          '분모를 g′²으로 바꾼다.',
        ],
        '새 몫에서 원래 몫을 빼 통분하면 f′g−fg′ 순서가 나와. 순서를 뒤집으면 전체 부호가 반대가 돼.',
      );
    }
    if (mode == 2) {
      final c = 1 + random.nextInt(5);
      final d = c + 1 + random.nextInt(5);
      final numerator = d - c;
      return _mc(
        'd19_fix_formula',
        'q(x)=(x+$c)/(x+$d)일 때 q′(x)는?',
        '$numerator/(x+$d)²',
        [
          '${-numerator}/(x+$d)²',
          '$numerator/(x+$d)',
          '1',
          '(2x+${c + d})/(x+$d)²',
        ],
        'q′(x)=((x+$d)−(x+$c))/(x+$d)²=$numerator/(x+$d)²이야. 분자의 순서와 분모 제곱을 함께 확인해.',
      );
    }
    return _mc(
      'd19_fix_formula',
      '몫의 미분 공식에서 분모가 g²으로 남는 이유는?',
      '차분몫을 통분할 때 생긴 g(a+h)g(a)가 극한에서 g(a)²이 되기 때문이다.',
      const [
        'g를 미분하면 언제나 g²이 되기 때문이다.',
        '도함수 f′와 g′를 곱하기 때문이다.',
        '분자의 두 항을 제곱하기 때문이다.',
        'g가 이차함수일 때만 성립하기 때문이다.',
      ],
      '분모 제곱은 통분 과정에서 생겨. 원래 분모를 미분해서 제곱한 것이 아니야.',
    );
  }

  static MathProblem _tableValue(Random random) {
    final mode = random.nextInt(4);
    final f = _nonZero(random, -6, 6);
    final fp = _nonZero(random, -5, 5);
    final g = _nonZero(random, -5, 5);
    final gp = _nonZero(random, -4, 4);
    final numerator = fp * g - f * gp;
    final answer = _fraction(numerator, g * g);
    if (mode == 0) {
      return _numberChoice(
        'd19_table_value',
        '한 점 a에서 f(a)=$f, f′(a)=$fp, g(a)=$g, g′(a)=$gp이다. q=f/g일 때 q′(a)는?',
        answer,
        [
          _fraction(-numerator, g * g),
          _fraction(numerator, g),
          _fraction(fp, gp),
          _fraction(fp * g + f * gp, g * g),
        ],
        '같은 점의 네 값을 넣으면 q′(a)=($fp×$g−$f×$gp)/($g)²=$answer이야.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd19_table_value',
        'q=f/g의 한 점 미분계수를 표에서 구하려 한다. 가장 먼저 확인할 조건은?',
        '그 점의 g값이 0이 아닌지 확인한다.',
        const [
          '그 점의 g′값이 양수인지 확인한다.',
          'f와 g의 차수가 같은지 확인한다.',
          'f′값과 g′값이 서로 다른지 확인한다.',
          'f값이 반드시 양수인지 확인한다.',
        ],
        '몫 자체와 차분몫이 정의되려면 원래 분모값 g(a)가 0이 아니어야 해. g′(a)=0인 것은 금지 조건이 아니야.',
      );
    }
    if (mode == 2) {
      final zeroFAnswer = _fraction(fp, g);
      return _numberChoice(
        'd19_table_value',
        'f(a)=0, f′(a)=$fp, g(a)=$g이고 g′(a)의 수치는 주어지지 않았다. q=f/g일 때 q′(a)는?',
        zeroFAnswer,
        ['0', _fraction(-fp, g), '$fp', 'g′(a)를 알아야만 정할 수 있다.'],
        'f(a)=0이므로 fg′ 항만 사라져. q′(a)=f′(a)g(a)/g(a)²=f′(a)/g(a)=$zeroFAnswer이야.',
      );
    }
    return _mc(
      'd19_table_value',
      '표에 f(a), f′(a), g(a), g′(a)가 함께 있을 때 잘못된 계산은?',
      '서로 다른 행의 f′값과 g값을 섞어 공식에 넣는다.',
      const [
        '같은 점의 네 값을 한 행에서 고른다.',
        'g(a)≠0인지 먼저 확인한다.',
        '분자에서 f′g−fg′ 순서로 계산한다.',
        '마지막에 g(a)²으로 나눈다.',
      ],
      '몫의 미분계수는 같은 점의 네 자료를 함께 써야 해. 서로 다른 행의 값을 섞으면 한 점의 미분계수가 아니야.',
    );
  }

  static MathProblem _domainCancel(Random random) {
    final mode = random.nextInt(4);
    final a = 1 + random.nextInt(6);
    final excluded = random.nextBool() ? a : -a;
    final other = excluded == a ? -a : a;
    final sign = excluded == a ? '−' : '+';
    final reduced = excluded == a ? 'x+$a' : 'x−$a';
    if (mode == 0) {
      return _mc(
        'd19_domain_cancel',
        'F(x)=(x²−${a * a})/(x$sign$a)를 원래 몫이 정의되는 곳에서만 정의한다. 옳은 설명은?',
        'x≠$excluded에서 F(x)=$reduced이고 F′(x)=1이지만 F′($excluded)은 정의되지 않는다.',
        [
          '모든 실수에서 F(x)=$reduced이다.',
          'F′($excluded)=1이다.',
          'x≠$excluded에서 F′(x)=0이다.',
          '한 점에서 정의되지 않으므로 모든 x에서 미분할 수 없다.',
        ],
        '약분식은 원래 정의역 x≠$excluded에서만 같아. 제외점에 값을 새로 정하지 않았으므로 F($excluded)와 F′($excluded)은 없어.',
      );
    }
    if (mode == 1) {
      return _mc(
        'd19_domain_cancel',
        'F(x)=(x²−${a * a})/(x$sign$a)와 L(x)=$reduced의 차이는?',
        '두 식은 x≠$excluded에서 같지만 L만 x=$excluded에서도 정의된다.',
        const [
          '두 함수는 정의역까지 완전히 같다.',
          'F만 모든 실수에서 정의된다.',
          '약분하면 F의 제외점이 자동으로 채워진다.',
          'x≠제외점에서도 두 식의 값이 다르다.',
        ],
        '약분은 원래 몫의 정의역을 넓히지 않아. L은 제외점까지 따로 정의한 별도 함수야.',
      );
    }
    if (mode == 2) {
      return _numberChoice(
        'd19_domain_cancel',
        'F(x)=(x²−${a * a})/(x$sign$a)일 때 정의역에 속하는 x=$other에서 F′($other)의 값은?',
        '1',
        const ['0', '2', '−1', '정의되지 않음'],
        'x≠$excluded에서 F(x)=$reduced이므로 도함수는 1이야. x=$other는 제외점이 아니어서 F′($other)=1이야.',
      );
    }
    return _mc(
      'd19_domain_cancel',
      '약분 뒤 생긴 일차식의 제외점에서도 미분계수를 말하려면 무엇이 필요한가?',
      '제외점의 함숫값을 별도로 정의해 새로운 함수를 만든 뒤 미분가능성을 확인해야 한다.',
      const [
        '약분했다는 사실만 있으면 된다.',
        '분자도 0이라는 사실만 있으면 된다.',
        '도함수 식에 그 값을 바로 대입하면 된다.',
        '원래 몫의 정의역은 확인하지 않아도 된다.',
      ],
      '원래 몫에는 그 점의 함숫값이 없어 미분계수도 없어. 값을 따로 채운 새 함수인지 먼저 구별해야 해.',
    );
  }

  static MathProblem _constantCondition(Random random) {
    final mode = random.nextInt(4);
    final c = 2 + random.nextInt(5);
    final b = 1 + random.nextInt(6);
    final k = _nonZero(random, -4, 5);
    final target = _fraction(k * c - b, c * c);
    if (mode == 0) {
      return _numberChoice(
        'd19_const_cond',
        'q(x)=(ax+$b)/(x+$c)이고 q′(0)=$target일 때 a는?',
        '$k',
        ['${k - 1}', '${k + 1}', '${-k}', '$b'],
        'q′(0)=(${c == 1 ? '' : c}a−$b)/${c * c}야. 이를 $target과 같게 두면 a=$k를 얻어.',
      );
    }
    if (mode == 1) {
      return _numberChoice(
        'd19_const_cond',
        'q(x)=(${k}x+$b)/(x+$c)일 때 q′(0)는?',
        target,
        [
          _fraction(k * c + b, c * c),
          _fraction(k, c),
          _fraction(k * c - b, c),
          '$k',
        ],
        'q′(0)=($k×$c−$b)/$c²=$target이야.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd19_const_cond',
        'q(x)=(ax+b)/(x+c)의 q′(0)을 구하는 식으로 옳은 것은? 단, c≠0이다.',
        '(ac−b)/c²',
        const ['(a−b)/c', '(ac+b)/c²', 'a/c', '(b−ac)/c²'],
        '분자와 분모의 값·미분계수를 x=0에 넣으면 (a·c−b·1)/c²=(ac−b)/c²이야.',
      );
    }
    return _mc(
      'd19_const_cond',
      'q(x)=(ax+b)/(x+c)에서 q′(0)의 조건으로 a를 정할 때 빠뜨리면 안 되는 것은?',
      'c≠0이어서 x=0이 원래 몫의 정의역에 속하는지 확인한다.',
      const [
        'a는 반드시 양수라고 가정한다.',
        'b를 먼저 0으로 둔다.',
        '분모의 미분계수 1로 나눈다.',
        '원래 분모 대신 그 도함수를 제곱한다.',
      ],
      '공식을 쓰려는 점에서 원래 분모가 0이면 안 돼. q′(0)을 묻는다면 c≠0이 먼저 필요해.',
    );
  }

  static MathProblem _reciprocalSpecial(Random random) {
    final mode = random.nextInt(4);
    final k = 1 + random.nextInt(7);
    final c = _nonZero(random, -5, 5);
    var a = _nonZero(random, -4, 4);
    while (a + c == 0) {
      a = _nonZero(random, -4, 4);
    }
    final denominator = a + c;
    if (mode == 0) {
      return _mc(
        'd19_reciprocal_special',
        '(1/g)′의 공식은? 단, g≠0이다.',
        '−g′/g²',
        const ['1/g′', 'g′/g²', '−1/g′', '−g′/g'],
        '분자 1의 도함수는 0이므로 (0·g−1·g′)/g²=−g′/g²이야.',
      );
    }
    if (mode == 1) {
      return _numberChoice(
        'd19_reciprocal_special',
        'q(x)=$k/(x${_signed(c)})일 때 q′($a)는?',
        _fraction(-k, denominator * denominator),
        [
          _fraction(k, denominator * denominator),
          _fraction(-k, denominator),
          _fraction(k, denominator),
          '0',
        ],
        'q′(x)=−$k/(x${_signed(c)})²이므로 q′($a)=${_fraction(-k, denominator * denominator)}이야.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd19_reciprocal_special',
        'q(x)=$k/x에서 x<0일 때도 q′(x)가 음수인 이유는?',
        'q′(x)=−$k/x²이고 x²은 양수이기 때문이다.',
        const [
          '음수를 제곱하면 음수이기 때문이다.',
          '분모의 부호가 그대로 남기 때문이다.',
          'q′(x)=k/x이기 때문이다.',
          'x<0에서는 미분계수가 정의되지 않기 때문이다.',
        ],
        '분모가 x²이므로 x의 부호와 관계없이 양수야. 분자 −$k가 음수라 전체도 음수야.',
      );
    }
    return _mc(
      'd19_reciprocal_special',
      '상수 d≠0에 대하여 (f/d)′을 가장 간단히 나타낸 것은?',
      'f′/d',
      const ['f′/d′', '−f′/d²', 'f/d²', '0'],
      'd′=0을 몫 공식에 넣으면 (f′d−f·0)/d²=f′/d가 되어 상수배 규칙과 같아.',
    );
  }

  static MathProblem _pointDerivative(Random random) {
    final mode = random.nextInt(4);
    final a = 1 + random.nextInt(4);
    final p = 1 + random.nextInt(5);
    final q = 1 + random.nextInt(5);
    final r = 1 + random.nextInt(5);
    final s = 1 + random.nextInt(5);
    final f = p * a + q;
    final g = r * a + s;
    final numerator = p * g - f * r;
    final answer = _fraction(numerator, g * g);
    if (mode == 0) {
      return _numberChoice(
        'd19_point_derivative',
        'h(x)=(${p}x+$q)/(${r}x+$s)일 때 h′($a)는?',
        answer,
        [
          _fraction(-numerator, g * g),
          _fraction(numerator, g),
          _fraction(p, r),
          _fraction(p * g + f * r, g * g),
        ],
        'x=$a에서 분자·분모의 값은 $f, $g이고 미분계수는 $p, $r이야. 따라서 h′($a)=($p×$g−$f×$r)/$g²=$answer이야.',
      );
    }
    if (mode == 1) {
      final c = 1 + random.nextInt(4);
      return _numberChoice(
        'd19_point_derivative',
        '다항함수 f가 f($a)=$f, f′($a)=$p를 만족한다. h(x)=f(x)/(x+$c)일 때 h′($a)는?',
        _fraction(p * (a + c) - f, (a + c) * (a + c)),
        [
          _fraction(p, a + c),
          _fraction(f - p * (a + c), (a + c) * (a + c)),
          _fraction(p * (a + c) + f, (a + c) * (a + c)),
          '$p',
        ],
        '분모값은 ${a + c}, 분모의 미분계수는 1이야. 같은 점의 네 값을 공식에 넣으면 돼.',
      );
    }
    if (mode == 2) {
      return _mc(
        'd19_point_derivative',
        '한 점에서 몫의 미분계수만 구할 때 계산을 가장 줄이는 방법은?',
        '도함수 식 전체를 전개하지 않고 그 점의 f, f′, g, g′ 네 값만 공식에 넣는다.',
        const [
          '분자와 분모를 각각 전개한 뒤 도함수끼리 나눈다.',
          '함숫값은 쓰지 않고 미분계수만 나눈다.',
          '분모의 제곱을 생략한다.',
          '항상 먼저 약분하여 다항식으로 만든다.',
        ],
        '한 점의 값만 필요하면 네 값을 같은 점에서 구해 바로 대입하는 편이 안전하고 짧아.',
      );
    }
    final b = 2 + random.nextInt(5);
    final value = 2 + random.nextInt(7);
    final slope = _nonZero(random, -4, 5);
    final quotientAnswer = _fraction(slope * b - value, b * b);
    return _numberChoice(
      'd19_point_derivative',
      '다항함수 f가 lim_{x→$b}(f(x)−$value)/(x−$b)=$slope을 만족하고 f($b)=$value이다. h(x)=f(x)/x일 때 h′($b)는?',
      quotientAnswer,
      [
        '$slope',
        _fraction(value - slope * b, b * b),
        _fraction(slope * b - value, b),
        _fraction(slope, b),
      ],
      '극한값은 f′($b)=$slope이야. h′($b)=($slope×$b−$value)/$b²=$quotientAnswer이야.',
    );
  }

  static MathProblem _numberChoice(
    String id,
    String stem,
    String answer,
    List<String> distractors,
    String explanation,
  ) => _mc(id, stem, answer, distractors, explanation);

  static MathProblem _mc(
    String id,
    String stem,
    String answer,
    List<String> distractors,
    String explanation,
  ) {
    final options = <String>[answer];
    for (final value in distractors) {
      if (options.length == 5) break;
      if (!options.contains(value)) options.add(value);
    }
    var filler = 1;
    while (options.length < 5) {
      final candidate = '해당 없음 ${filler++}';
      if (!options.contains(candidate)) options.add(candidate);
    }
    return MathProblem(
      question: '$stem\n${[for (var i = 0; i < 5; i++) '${i + 1}. ${options[i]}'].join('\n')}',
      answer: '1',
      explanation: explanation,
      multipleChoiceGridLayout: true,
      practiceTypeId: id,
    );
  }

  static String _fraction(int numerator, int denominator) {
    if (denominator == 0) return '정의되지 않음';
    final sign = denominator < 0 ? -1 : 1;
    final n0 = numerator * sign;
    final d0 = denominator.abs();
    final divisor = _gcd(n0.abs(), d0);
    final n = n0 ~/ divisor;
    final d = d0 ~/ divisor;
    return d == 1 ? '$n' : '$n/$d';
  }

  static int _gcd(int a, int b) {
    var x = a;
    var y = b;
    while (y != 0) {
      final remainder = x % y;
      x = y;
      y = remainder;
    }
    return x == 0 ? 1 : x;
  }

  static int _nonZero(Random random, int min, int max) {
    var value = 0;
    while (value == 0) {
      value = min + random.nextInt(max - min + 1);
    }
    return value;
  }

  static String _signed(int value) => value < 0 ? '−${-value}' : '+$value';
}
