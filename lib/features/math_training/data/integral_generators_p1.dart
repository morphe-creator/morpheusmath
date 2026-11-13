import 'dart:math';

import 'package:morpheusmath/features/math_training/data/derivative_generators_p1.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_math.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 생성 문항 하나와 테스트용 기록.
/// [spec]에는 정답을 다시 계산할 수 있는 매개변수(정수·분수 문자열)를 담는다.
class IntegralItem {
  const IntegralItem({
    required this.problem,
    required this.modeId,
    required this.spec,
  });

  final MathProblem problem;
  final String modeId;
  final Map<String, Object> spec;
}

/// 신판 적분 P1(Word 01~03)의 파라미터 문항 생성기.
/// 유형마다 식 고르기·값 구하기·문자 결정·오개념 판정을 섞는다.
/// 정답은 보기 1번에 두고, 회차 조립 단계에서 슬롯을 다시 정한다.
abstract final class IntegralGeneratorsP1 {
  static const supportedTypeIds = <String>{
    'i01_find_anti',
    'i01_const_relation',
    'i01_coeff_def',
    'i02_termwise',
    'i02_frac_neg',
    'i02_read_result',
    'i03_property_roundtrip',
    'i03_expand_simplify',
    'i03_letter_combine',
  };

  static List<MathProblem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) => [
    for (final item in generateItems(typeId: typeId, count: count, random: random))
      item.problem,
  ];

  static List<IntegralItem> generateItems({
    required String typeId,
    required int count,
    required Random random,
  }) {
    if (count <= 0 || !supportedTypeIds.contains(typeId)) return const [];
    final out = <IntegralItem>[];
    final seen = <String>{};
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final item = _one(typeId, random);
      if (item == null) continue;
      if (!seen.add(stemKey(item.problem.question))) continue;
      out.add(item);
    }
    return out;
  }

  static String stemKey(String question) =>
      DerivativeGeneratorsP1.stemKey(question);

  static String askModeOf(String question) =>
      DerivativeGeneratorsP1.askModeOf(question);

  static IntegralItem? _one(String typeId, Random r) => switch (typeId) {
    'i01_find_anti' => _u01FindAnti(r),
    'i01_const_relation' => _u01ConstRelation(r),
    'i01_coeff_def' => _u01CoeffDef(r),
    'i02_termwise' => _u02Termwise(r),
    'i02_frac_neg' => _u02FracNeg(r),
    'i02_read_result' => _u02ReadResult(r),
    'i03_property_roundtrip' => _u03Roundtrip(r),
    'i03_expand_simplify' => _u03Expand(r),
    'i03_letter_combine' => _u03Letter(r),
    _ => null,
  };

  // ───────────────────────── 1. 부정적분의 뜻 ─────────────────────────

  static IntegralItem? _u01FindAnti(Random r) {
    final mode = r.nextInt(4);
    // F의 계수를 정수로 먼저 고르고 f=F′을 만든다.
    final deg = 2 + r.nextInt(2);
    final fc = <int>[0, for (var k = 1; k <= deg; k++) _range(r, -4, 4)];
    fc[deg] = _nonZero(r, -3, 3);
    if (fc.where((v) => v != 0).length < 2) fc[1] = _nonZero(r, -5, 5);
    final bigF = Poly.fromInts(fc);
    final f = bigF.derivative();
    if (mode == 0) {
      final noDivide = Poly([
        Rational(0),
        for (final c in f.coefficients) c,
      ]);
      final options = _exprOptions(
        correct: polyText(bigF, plusC: true),
        wrong: [
          polyText(f.derivative(), plusC: true),
          polyText(noDivide, plusC: true),
          polyText(_flipTerm(bigF, 1), plusC: true),
          polyText(_dropLowest(bigF), plusC: true),
          polyText(_scaleTop(bigF, 2), plusC: true),
        ],
      );
      if (options == null) return null;
      return _item(
        'i01_find_anti',
        'pick',
        '다음 중 f(x)=${polyText(f)}의 부정적분인 것은?',
        options,
        '(${polyText(bigF)})′=${polyText(f)}이므로 ${polyText(bigF)}+C가 부정적분이에요. 보기를 하나씩 미분해서 f(x)가 나오는지 확인하면 돼요. 오답 분석 — ${polyText(f.derivative())}+C : f(x)를 미분한 식이에요.',
        {'F': _coef(bigF), 'f': _coef(f)},
      );
    }
    if (mode == 1) {
      final ks = [0, 3, -7, 5, -2, 10, 1, -4]..shuffle(r);
      final wrong = Poly([
        bigF.coefficients[0] + Rational(1),
        bigF.coefficients[1] + Rational(_nonZero(r, -2, 2)),
        ...bigF.coefficients.skip(2),
      ]);
      final options = _exprOptions(
        correct: polyText(wrong),
        wrong: [
          for (final k in ks.take(4))
            polyText(Poly([Rational(k), ...bigF.coefficients.skip(1)])),
        ],
      );
      if (options == null) return null;
      return _item(
        'i01_find_anti',
        'not',
        '다음 중 f(x)=${polyText(f)}의 부정적분이 아닌 것은?',
        options,
        '${polyText(wrong)}을 미분하면 ${polyText(wrong.derivative())}이라서 f(x)가 아니에요. 나머지는 모두 ${polyText(Poly([Rational(0), ...bigF.coefficients.skip(1)]))}에 상수를 더한 꼴이어서 미분하면 f(x)예요.',
        {'F': _coef(bigF), 'answer': polyText(wrong)},
      );
    }
    final a = _range(r, -2, 3);
    final ra = Rational(a);
    if (mode == 2) {
      final value = f.evaluate(ra);
      return _numItem(
        'i01_find_anti',
        'fvalue',
        '함수 f(x)의 한 부정적분이 F(x)=${polyText(bigF)}일 때, f(${_n(ra)})의 값은?',
        value,
        [bigF.evaluate(ra), f.evaluate(Rational(0)), f.derivative().evaluate(ra)],
        'f(x)=F′(x)=${polyText(f)}이므로 f(${_n(ra)})=${_n(value)}이에요. 오답 분석 — ${_n(bigF.evaluate(ra))} : F(${_n(ra)})예요 (미분하지 않았어요).',
        {'F': _coef(bigF), 'a': a, 'ask': 'f'},
      );
    }
    final value = f.derivative().evaluate(ra);
    return _numItem(
      'i01_find_anti',
      'fprime',
      '함수 f(x)의 한 부정적분이 F(x)=${polyText(bigF)}일 때, f′(${_n(ra)})의 값은?',
      value,
      [f.evaluate(ra), bigF.evaluate(ra), f.derivative().derivative().evaluate(ra)],
      'f(x)=F′(x)=${polyText(f)}이고 f′(x)=${polyText(f.derivative())}이므로 f′(${_n(ra)})=${_n(value)}이에요. 오답 분석 — ${_n(f.evaluate(ra))} : f(${_n(ra)})예요 (한 번만 미분했어요).',
      {'F': _coef(bigF), 'a': a, 'ask': 'fprime'},
    );
  }

  static IntegralItem? _u01ConstRelation(Random r) {
    final mode = r.nextInt(4);
    if (mode == 0) {
      final p = _nonZero(r, -6, 6);
      final q = _nonZero(r, -5, 5);
      final k = _nonZero(r, -6, 6);
      final f = Poly.fromInts([p, 2 * q]);
      final base = Poly.fromInts([0, p, q]);
      final ans = Poly.fromInts([k, p, q]);
      final options = _exprOptions(
        correct: polyText(ans),
        wrong: [
          polyText(Poly.fromInts([-k, p, q])),
          polyText(base),
          polyText(Poly.fromInts([k, p, 2 * q])),
          polyText(Poly.fromInts([k, -p, q])),
          polyText(Poly.fromInts([k, 2 * q])),
        ],
      );
      if (options == null) return null;
      return _item(
        'i01_const_relation',
        'pickC',
        'f(x)=${polyText(f)}의 부정적분 F(x) 중 F(0)=${_i(k)}인 것은?',
        options,
        'F(x)=${polyText(base)}+C이고 F(0)=C=${_i(k)}이므로 F(x)=${polyText(ans)}예요. 오답 분석 — ${polyText(base)} : F(0)=0이에요. C를 빠뜨린 거예요.',
        {'f': _coef(f), 'k': k},
      );
    }
    if (mode == 1) {
      final a = _nonZero(r, -3, 3);
      final b = _range(r, -3, 3);
      final c = _range(r, -4, 4);
      final f = Poly.fromInts([c, 2 * b, 3 * a]);
      final base = Poly.fromInts([0, c, b, a]);
      final x0 = _range(r, -1, 1);
      final x1 = x0 + 1 + r.nextInt(2);
      final cval = _range(r, -5, 6);
      final k = base.evaluate(Rational(x0)) + Rational(cval);
      final full = Poly([Rational(cval), ...base.coefficients.skip(1)]);
      final value = full.evaluate(Rational(x1));
      return _numItem(
        'i01_const_relation',
        'value',
        'f(x)=${polyText(f)}의 부정적분 F(x)가 F(${_i(x0)})=${_n(k)}를 만족시킬 때, F(${_i(x1)})의 값은?',
        value,
        [
          base.evaluate(Rational(x1)),
          f.evaluate(Rational(x1)),
          base.evaluate(Rational(x1)) + k,
        ],
        'F(x)=${polyText(base)}+C이고 F(${_i(x0)})=${_n(base.evaluate(Rational(x0)))}+C=${_n(k)}이므로 C=${_i(cval)}이에요. 따라서 F(${_i(x1)})=${_n(value)}이에요. 오답 분석 — ${_n(base.evaluate(Rational(x1)))} : C를 빠뜨렸어요. / ${_n(f.evaluate(Rational(x1)))} : f(${_i(x1)})예요.',
        {'f': _coef(f), 'x0': x0, 'k': _n(k), 'x1': x1},
      );
    }
    if (mode == 2) {
      final p = _range(r, -1, 2);
      final q = p == 0 ? 1 : 0;
      final gp = _range(r, -3, 4);
      final diff = _nonZero(r, -4, 5);
      final fp = gp + diff;
      final fq = _range(r, -2, 7);
      final value = fq - diff;
      return _numItem(
        'i01_const_relation',
        'twoF',
        '함수 f(x)의 두 부정적분 F(x), G(x)가 F(${_i(p)})=${_i(fp)}, G(${_i(p)})=${_i(gp)}, F(${_i(q)})=${_i(fq)}를 만족시킬 때, G(${_i(q)})의 값은?',
        Rational(value),
        [Rational(diff), Rational(fq), Rational(fq + diff)],
        'F(x)−G(x)는 상수이고 F(${_i(p)})−G(${_i(p)})=${_i(diff)}이므로 모든 x에서 F(x)−G(x)=${_i(diff)}이에요. 따라서 G(${_i(q)})=F(${_i(q)})−(${_i(diff)})=${_i(value)}이에요. 오답 분석 — ${_i(fq)} : G=F로 본 거예요. / ${_i(fq + diff)} : 차를 반대로 더했어요.',
        {'fp': fp, 'gp': gp, 'fq': fq},
      );
    }
    final q = _nonZero(r, -5, 5);
    final p = _nonZero(r, -5, 5);
    final rr = _nonZero(r, -9, 9);
    final askSum = r.nextBool();
    final value = askSum ? q + p : q - p;
    final label = askSum ? 'a+b' : 'a−b';
    return _numItem(
      'i01_const_relation',
      'coeffs',
      '함수 f(x)의 두 부정적분이 F(x)=x³+ax²${_term(Rational(p), 1)}, G(x)=x³${_term(Rational(q), 2)}+bx${_term(Rational(rr), 0)}일 때, 상수 a, b에 대하여 $label의 값은?',
      Rational(value),
      [Rational(q), Rational(p), Rational(askSum ? -q + p : -q - p)],
      'F(x)−G(x)는 상수여야 하므로 x², x의 계수가 같아야 해요. 따라서 a=${_i(q)}, b=${_i(p)}이고 $label=${_i(value)}이에요. 오답 분석 — ${_i(q)} : a만 구한 거예요. / ${_i(p)} : b만 구한 거예요.',
      {'a': q, 'b': p, 'ask': label},
    );
  }

  static IntegralItem? _u01CoeffDef(Random r) {
    final mode = r.nextInt(4);
    if (mode == 0) {
      final m = _nonZero(r, -3, 3);
      final k = _nonZero(r, -4, 4);
      final a = 3 * m;
      final b = k;
      return _numItem(
        'i01_coeff_def',
        'two',
        '등식 ∫(ax²${_term(Rational(2 * k), 1)})dx=${polyText(Poly.fromInts([0, 0, 0, m]))}+bx²+C가 성립할 때, 상수 a, b에 대하여 a+b의 값은?',
        Rational(a + b),
        [Rational(a), Rational(m + b), Rational(a + 2 * k)],
        '양변을 미분하면 ax²${_term(Rational(2 * k), 1)}=${_i(3 * m)}x²+2bx예요. 따라서 a=${_i(a)}, 2b=${_i(2 * k)}이므로 b=${_i(b)}이고 a+b=${_i(a + b)}예요. 오답 분석 — ${_i(a)} : a만 구한 거예요. / ${_i(m + b)} : 미분하지 않고 x³의 계수를 a로 본 거예요.',
        {'a': a, 'b': b, 'ask': 'a+b'},
      );
    }
    if (mode == 1) {
      final p = _nonZero(r, 1, 3);
      final q = _nonZero(r, -4, 4);
      final c0 = _nonZero(r, -6, 6);
      final rr = _nonZero(r, -9, 9);
      final a = 2 * q;
      final b = p;
      final c = c0;
      final sum = a + b + c;
      return _numItem(
        'i01_coeff_def',
        'three',
        '등식 ∫(${_i(3 * p)}x²+ax${_term(Rational(c0), 0)})dx=bx³${_term(Rational(q), 2)}+cx${_term(Rational(rr), 0)}가 성립할 때, 상수 a, b, c에 대하여 a+b+c의 값은?',
        Rational(sum),
        [Rational(a + 3 * p + c), Rational(-a + b + c), Rational(a + b)],
        '양변을 미분하면 ${_i(3 * p)}x²+ax${_term(Rational(c0), 0)}=3bx²${_term(Rational(2 * q), 1)}+c예요. 따라서 a=${_i(a)}, b=${_i(b)}, c=${_i(c)}이고 a+b+c=${_i(sum)}이에요. 오답 분석 — ${_i(a + 3 * p + c)} : b=${_i(3 * p)}로 본 거예요 (미분하지 않았어요). / ${_i(-a + b + c)} : a의 부호를 틀렸어요.',
        {'a': a, 'b': b, 'c': c, 'ask': 'a+b+c'},
      );
    }
    if (mode == 2) {
      final a = _nonZero(r, -3, 3);
      final p = _range(r, -6, 6);
      final f = Poly.fromInts([p, 2 * a, 3]);
      final k = f.evaluate(Rational(1));
      final t = 2 + r.nextInt(2);
      final value = f.evaluate(Rational(t));
      final wrongA = Poly.fromInts([p, -2 * a, 3]);
      return _numItem(
        'i01_coeff_def',
        'fcond',
        '∫f(x)dx=x³+ax²${_term(Rational(p), 1)}+C이고 f(1)=${_n(k)}일 때, f(${_i(t)})의 값은? (단, a는 상수)',
        value,
        [
          wrongA.evaluate(Rational(t)),
          Poly.fromInts([0, p, a, 1]).evaluate(Rational(t)),
          value + Rational(2 * a),
        ],
        'f(x)=3x²+2ax${_term(Rational(p), 0)}이에요. f(1)=${_i(3 + p)}+2a=${_n(k)}이므로 a=${_i(a)}이고, f(${_i(t)})=${_n(value)}이에요.',
        {'a': a, 'p': p, 't': t},
      );
    }
    final fc = [_nonZero(r, -6, 6), _nonZero(r, -4, 4), _nonZero(r, -3, 3)];
    final bigF = Poly.fromInts([0, fc[0], fc[1], fc[2]]);
    final f = bigF.derivative();
    final a = f.coefficients[2].numerator;
    final b = f.coefficients[1].numerator;
    final c = f.coefficients[0].numerator;
    final askKind = r.nextInt(3);
    final label = ['a−b+c', 'a+b+c', 'a+b−c'][askKind];
    int combo(int x, int y, int z) => switch (askKind) {
      0 => x - y + z,
      1 => x + y + z,
      _ => x + y - z,
    };
    final value = combo(a, b, c);
    return _numItem(
      'i01_coeff_def',
      'abc',
      '등식 ∫(ax²+bx+c)dx=${polyText(bigF)}+C가 성립할 때, 상수 a, b, c에 대하여 $label의 값은?',
      Rational(value),
      [
        Rational(combo(fc[2], fc[1], fc[0])),
        Rational(combo(a, -b, c)),
        Rational(combo(a, b, -c)),
      ],
      '양변을 미분하면 ax²+bx+c=${polyText(f)}이므로 a=${_i(a)}, b=${_i(b)}, c=${_i(c)}예요. 따라서 $label=${_i(value)}이에요. 오답 분석 — ${_i(combo(fc[2], fc[1], fc[0]))} : 미분하지 않고 오른쪽 계수를 그대로 썼어요.',
      {'a': a, 'b': b, 'c': c, 'ask': label},
    );
  }

  // ───────────────────────── 2. 다항함수의 부정적분 ─────────────────────────

  static IntegralItem? _u02Termwise(Random r) {
    final mode = r.nextInt(4);
    // 적분 결과 계수가 정수가 되도록 F를 먼저 정한다.
    final deg = 3 + (mode == 0 ? r.nextInt(2) : 0);
    final fc = <int>[0, for (var k = 1; k <= deg; k++) _range(r, -3, 3)];
    fc[deg] = _nonZero(r, -2, 3);
    fc[1] = _nonZero(r, -6, 6);
    final bigF = Poly.fromInts(fc);
    final f = bigF.derivative();
    if (mode == 0) {
      final noDivide = Poly([Rational(0), ...f.coefficients]);
      final noLinear = _dropLowest(bigF);
      final options = _exprOptions(
        correct: polyText(bigF, plusC: true),
        wrong: [
          polyText(noDivide, plusC: true),
          polyText(f.derivative(), plusC: true),
          '${polyText(noLinear)}${_term(f.coefficients[0], 0)}+C',
          polyText(_scaleTop(bigF, deg), plusC: true),
          polyText(_flipTerm(bigF, deg - 1), plusC: true),
        ],
      );
      if (options == null) return null;
      return _item(
        'i02_termwise',
        'expr',
        '∫(${polyText(f)})dx와 같은 것은?',
        options,
        '항별로 적분하면 ${polyText(bigF)}+C예요. 항마다 지수에 1을 더하고 그 수로 나누며, 상수항 ${_n(f.coefficients[0])}은 ${_n(f.coefficients[0])}x가 돼요. 오답 분석 — ${polyText(f.derivative())}+C : 피적분함수를 미분한 식이에요.',
        {'f': _coef(f), 'F': _coef(bigF)},
      );
    }
    final a = bigF.coefficients[3];
    final b = bigF.coefficients[2];
    final c = bigF.coefficients[1];
    if (mode == 1) {
      final value = a + b + c;
      return _numItem(
        'i02_termwise',
        'sum',
        '∫(${polyText(f)})dx=ax³+bx²+cx+C일 때, 상수 a, b, c에 대하여 a+b+c의 값은?',
        value,
        [
          f.coefficients[2] + f.coefficients[1] + f.coefficients[0],
          a + b,
          a + f.coefficients[1] + c,
        ],
        '∫(${polyText(f)})dx=${polyText(bigF)}+C이므로 a=${_n(a)}, b=${_n(b)}, c=${_n(c)}이고 a+b+c=${_n(value)}이에요. 오답 분석 — ${_n(f.coefficients[2] + f.coefficients[1] + f.coefficients[0])} : 피적분함수의 계수를 그대로 더했어요.',
        {'f': _coef(f), 'ask': 'a+b+c'},
      );
    }
    if (mode == 2) {
      final hi = 1 + r.nextInt(3);
      final lo = hi == 1 ? -1 : _range(r, -1, 0);
      final value = bigF.evaluate(Rational(hi)) - bigF.evaluate(Rational(lo));
      return _numItem(
        'i02_termwise',
        'diff',
        '함수 f(x)=${polyText(f)}의 한 부정적분을 F(x)라 할 때, F(${_i(hi)})−F(${_i(lo)})의 값은?',
        value,
        [
          f.evaluate(Rational(hi)) - f.evaluate(Rational(lo)),
          bigF.evaluate(Rational(hi)),
          f.evaluate(Rational(hi)),
        ],
        'F(x)=${polyText(bigF)}+C이므로 F(${_i(hi)})−F(${_i(lo)})=${_n(value)}이에요. C는 서로 소거돼요. 오답 분석 — ${_n(f.evaluate(Rational(hi)))} : f(${_i(hi)})예요 (적분하지 않았어요).',
        {'f': _coef(f), 'hi': hi, 'lo': lo},
      );
    }
    // 분수 계수: 피적분함수의 계수를 정수로 두고 12(a+b+c)를 묻는다.
    final g = Poly.fromInts([_nonZero(r, -9, 9), _nonZero(r, -4, 4) * 2, _nonZero(r, -3, 3)]);
    final big = _integrate(g);
    final sum = big.coefficients[3] + big.coefficients[2] + big.coefficients[1];
    final value = sum * Rational(12);
    final noDiv = g.coefficients[2] + g.coefficients[1] + g.coefficients[0];
    return _numItem(
      'i02_termwise',
      'twelve',
      '∫(${polyText(g)})dx=ax³+bx²+cx+C일 때, 상수 a, b, c에 대하여 12(a+b+c)의 값은?',
      value,
      [
        noDiv * Rational(12),
        (big.coefficients[3] + g.coefficients[1] + big.coefficients[1]) * Rational(12),
        (g.coefficients[2] + big.coefficients[2] + big.coefficients[1]) * Rational(12),
      ],
      '∫(${polyText(g)})dx=${polyText(big)}+C이므로 a=${_n(big.coefficients[3])}, b=${_n(big.coefficients[2])}, c=${_n(big.coefficients[1])}예요. 따라서 12(a+b+c)=12×(${_n(sum)})=${_n(value)}이에요. 오답 분석 — ${_n(noDiv * Rational(12))} : 나누기를 빠뜨렸어요.',
      {'f': _coef(g), 'ask': '12(a+b+c)'},
    );
  }

  static IntegralItem? _u02FracNeg(Random r) {
    final mode = r.nextInt(4);
    // 피적분함수 계수는 정수, 결과에 분수가 나오도록 일차·상수항을 홀수로 둔다.
    final top = _nonZero(r, -3, 3) * 3;
    final lin = _pick(r, [-5, -3, -1, 1, 3, 5]);
    final con = _nonZero(r, -6, 6);
    final f = Poly.fromInts([mode == 0 ? 0 : con, lin, top]);
    final bigF = _integrate(f);
    if (mode == 0 || mode == 2) {
      final v = mode == 2 ? 't' : 'x';
      final noDivTop = Poly([
        bigF.coefficients[0],
        bigF.coefficients[1],
        bigF.coefficients[2],
        Rational(top),
      ]);
      final noDivLin = Poly([
        bigF.coefficients[0],
        bigF.coefficients[1],
        Rational(lin),
        bigF.coefficients[3],
      ]);
      final wrong = <String>[
        polyText(f.derivative(), v: v, plusC: true),
        polyText(_trimPoly(noDivTop), v: v, plusC: true),
        polyText(_flipTerm(bigF, 2), v: v, plusC: true),
        polyText(noDivLin, v: v, plusC: true),
        if (mode == 2) polyText(bigF, plusC: true),
      ];
      final options = _exprOptions(
        correct: polyText(bigF, v: v, plusC: true),
        wrong: mode == 2 ? [wrong.last, ...wrong.take(4)] : wrong,
      );
      if (options == null) return null;
      return _item(
        'i02_frac_neg',
        mode == 2 ? 'dt' : 'expr',
        '∫(${polyText(f, v: v)})d$v와 같은 것은?',
        options,
        '${mode == 2 ? 'dt이므로 t로 적분해요. ' : ''}항마다 계수와 부호를 그대로 가지고 가서 적분하면 ${polyText(bigF, v: v)}+C예요. 오답 분석 — ${polyText(noDivLin, v: v)}+C : 일차항의 나누기 2를 빠뜨렸어요.${mode == 2 ? ' / ${polyText(bigF)}+C : 적분변수가 t인데 x로 썼어요.' : ''}',
        {'f': _coef(f), 'v': v},
      );
    }
    final a = bigF.coefficients[3];
    final b = bigF.coefficients[2];
    final c = bigF.coefficients[1];
    if (mode == 1) {
      final value = a + Rational(2) * b + c;
      return _numItem(
        'i02_frac_neg',
        'combo',
        '∫(${polyText(f)})dx=ax³+bx²+cx+C일 때, 상수 a, b, c에 대하여 a+2b+c의 값은?',
        value,
        [a + Rational(2 * lin) + c, a + Rational(2) * b, Rational(top) + Rational(2) * b + c],
        '∫(${polyText(f)})dx=${polyText(bigF)}+C이므로 a=${_n(a)}, b=${_n(b)}, c=${_n(c)}예요. 따라서 a+2b+c=${_n(value)}이에요. 오답 분석 — ${_n(a + Rational(2 * lin) + c)} : b를 ${_i(lin)}로 계산했어요 (나누기 2를 빠뜨렸어요). / ${_n(a + Rational(2) * b)} : c를 빠뜨렸어요.',
        {'f': _coef(f), 'ask': 'a+2b+c'},
      );
    }
    // abc: 결과가 정수가 되도록 일차항 계수를 짝수로 바꾼다.
    final g = Poly.fromInts([con, 2 * _nonZero(r, -3, 3), top]);
    final big = _integrate(g);
    final ga = big.coefficients[3];
    final gb = big.coefficients[2];
    final gc = big.coefficients[1];
    final value = ga * gb * gc;
    return _numItem(
      'i02_frac_neg',
      'product',
      '∫(${polyText(g)})dx=ax³+bx²+cx+C일 때, 상수 a, b, c에 대하여 abc의 값은?',
      value,
      [
        g.coefficients[2] * g.coefficients[1] * g.coefficients[0],
        ga * gb * (-gc),
        ga * g.coefficients[1] * gc,
      ],
      '∫(${polyText(g)})dx=${polyText(big)}+C이므로 a=${_n(ga)}, b=${_n(gb)}, c=${_n(gc)}이에요. 따라서 abc=${_n(value)}이에요. 오답 분석 — ${_n(g.coefficients[2] * g.coefficients[1] * g.coefficients[0])} : 나누기를 빠뜨렸어요.',
      {'f': _coef(g), 'ask': 'abc'},
    );
  }

  static IntegralItem? _u02ReadResult(Random r) {
    final mode = r.nextInt(4);
    if (mode == 0) {
      final fc = <int>[0, _nonZero(r, -5, 5), _range(r, -3, 3), _nonZero(r, -3, 3), r.nextBool() ? _nonZero(r, -2, 2) : 0];
      final bigF = Poly.fromInts(fc);
      final f = bigF.derivative();
      final a = _range(r, -2, 2);
      final ra = Rational(a);
      final value = f.evaluate(ra);
      return _numItem(
        'i02_read_result',
        'fvalue',
        '∫f(x)dx=${polyText(bigF)}+C일 때, f(${_i(a)})의 값은?',
        value,
        [bigF.evaluate(ra), f.evaluate(Rational(0)), f.derivative().evaluate(ra)],
        'f(x)=(${polyText(bigF)})′=${polyText(f)}이므로 f(${_i(a)})=${_n(value)}이에요. 오답 분석 — ${_n(bigF.evaluate(ra))} : 부정적분의 값이에요 (미분하지 않았어요).',
        {'F': _coef(bigF), 'a': a},
      );
    }
    if (mode == 1) {
      final m = _nonZero(r, -4, 4);
      final k = _nonZero(r, -6, 6);
      final a = 2 * m;
      final b = k;
      return _numItem(
        'i02_read_result',
        'linear',
        '∫(ax${_term(Rational(k), 0)})dx=${polyText(Poly.fromInts([0, 0, m]))}+bx+C가 성립할 때, 상수 a, b에 대하여 a+b의 값은?',
        Rational(a + b),
        [Rational(m + b), Rational(a), Rational(a - b)],
        '양변을 미분하면 ax${_term(Rational(k), 0)}=${_i(2 * m)}x+b예요. 따라서 a=${_i(a)}, b=${_i(b)}이고 a+b=${_i(a + b)}예요. 오답 분석 — ${_i(m + b)} : a=${_i(m)}로 본 거예요 (미분하지 않았어요).',
        {'a': a, 'b': b},
      );
    }
    if (mode == 2) {
      final n = 2 + r.nextInt(8);
      final style = r.nextInt(2);
      final stem = style == 0
          ? 'n이 자연수이고 ∫xⁿdx=(1)/(${n + 1})${_pow('x', n + 1)}+C일 때, n의 값은?'
          : 'n이 자연수이고 ∫xⁿ⁻¹dx=(1)/($n)${_pow('x', n)}+C일 때, n의 값은?';
      return _numItem(
        'i02_read_result',
        style == 0 ? 'degree' : 'degreeShift',
        stem,
        Rational(n),
        style == 0
            ? [Rational(n + 1), Rational(n - 1), Rational(n + 2)]
            : [Rational(n - 1), Rational(n + 1), Rational(n - 2)],
        style == 0
            ? '∫xⁿdx=(1)/(n+1)xⁿ⁺¹+C이므로 n+1=${n + 1}이에요. 따라서 n=$n이에요. 오답 분석 — ${n + 1} : 지수 n+1을 n으로 착각했어요. / ${n - 1} : 지수를 1 줄였어요.'
            : '∫xⁿ⁻¹dx=(1)/(n)xⁿ+C이므로 결과의 지수 $n이 곧 n이에요. 오답 분석 — ${n - 1} : 피적분함수의 지수를 답으로 썼어요.',
        {'n': n},
      );
    }
    final a = _nonZero(r, -2, 3);
    final b = _nonZero(r, -3, 3);
    final p = _nonZero(r, -6, 6);
    final f = Poly.fromInts([p, 2 * b, 3 * a]);
    final f1 = f.evaluate(Rational(1));
    final f2 = f.evaluate(Rational(2));
    return _numItem(
      'i02_read_result',
      'system',
      '다항함수 f(x)가 ∫f(x)dx=ax³+bx²${_term(Rational(p), 1)}+C를 만족시키고 f(1)=${_n(f1)}, f(2)=${_n(f2)}일 때, a+b의 값은?',
      Rational(a + b),
      [Rational(a), Rational(b), Rational(a - b)],
      '양변을 미분하면 f(x)=3ax²+2bx${_term(Rational(p), 0)}이에요. f(1)=3a+2b${_term(Rational(p), 0)}=${_n(f1)}, f(2)=12a+4b${_term(Rational(p), 0)}=${_n(f2)}을 연립하면 a=${_i(a)}, b=${_i(b)}이고 a+b=${_i(a + b)}예요. 오답 분석 — ${_i(a)} : a만 구했어요.',
      {'a': a, 'b': b, 'p': p},
    );
  }

  // ───────────────────────── 3. 부정적분의 성질 ─────────────────────────

  static IntegralItem? _u03Roundtrip(Random r) {
    final mode = r.nextInt(4);
    if (mode == 0) {
      final bigF = Poly.fromInts([0, _nonZero(r, -4, 4), 0, _nonZero(r, -2, 2)]);
      final bigG = Poly.fromInts([0, _nonZero(r, -4, 4), _nonZero(r, -2, 2)]);
      final p = _nonZero(r, 1, 3);
      final q = _nonZero(r, -3, 3);
      final ans = _lin(Rational(p), bigF, Rational(-q), bigG);
      final options = _exprOptions(
        correct: polyText(ans, plusC: true),
        wrong: [
          polyText(_lin(Rational(p), bigF, Rational(q), bigG), plusC: true),
          polyText(ans.derivative(), plusC: true),
          polyText(_lin(Rational(1), bigF, Rational(-q), bigG), plusC: true),
          polyText(_lin(Rational(p), bigF, Rational(-q), bigG.derivative()), plusC: true),
          polyText(_lin(Rational(p), bigF, Rational(-1), bigG), plusC: true),
        ],
      );
      if (options == null) return null;
      final comb = '${p == 1 ? '' : '$p'}f(x)${q < 0 ? '+${q == -1 ? '' : '${-q}'}' : '−${q == 1 ? '' : '$q'}'}g(x)';
      return _item(
        'i03_property_roundtrip',
        'lincomb',
        '두 함수 f(x), g(x)의 한 부정적분이 각각 ${polyText(bigF)}, ${polyText(bigG)}일 때, ∫($comb)dx와 같은 것은?',
        options,
        '실수배·합·차는 쪼갤 수 있으므로 부정적분끼리 같은 계수로 계산해요. ∫($comb)dx=${polyText(ans)}+C예요. 오답 분석 — ${polyText(ans.derivative())}+C : 피적분함수를 그대로 썼어요 (적분하지 않았어요).',
        {'F': _coef(bigF), 'G': _coef(bigG), 'p': p, 'q': q},
      );
    }
    if (mode == 1) {
      final bigF = Poly.fromInts([0, 0, _nonZero(r, -3, 3), _nonZero(r, -2, 2)]);
      final f = bigF.derivative();
      final ans = _add(bigF, f);
      final options = _exprOptions(
        correct: polyText(ans, plusC: true),
        wrong: [
          polyText(_add(bigF, _dropLowest(f)), plusC: true),
          polyText(_add(_integrate(bigF), bigF), plusC: true),
          polyText(_add(bigF, f.derivative()), plusC: true),
          polyText(_add(_add(bigF, f), f), plusC: true),
          polyText(_add(f, f.derivative()), plusC: true),
        ],
      );
      if (options == null) return null;
      return _item(
        'i03_property_roundtrip',
        'fplusfprime',
        '∫f(x)dx=${polyText(bigF)}+C일 때, ∫(f(x)+f′(x))dx와 같은 것은?',
        options,
        'f(x)=${polyText(f)}이고 ∫f′(x)dx=f(x)+C이므로 ∫(f(x)+f′(x))dx=(${polyText(bigF)})+(${polyText(f)})+C=${polyText(ans)}+C예요. 오답 분석 — ${polyText(_add(bigF, f.derivative()))}+C : ∫f′(x)dx를 f′(x)로 두었어요.',
        {'F': _coef(bigF)},
      );
    }
    if (mode == 2) {
      final pc = <int>[_range(r, -3, 3), _nonZero(r, -4, 4), _range(r, -2, 2), _nonZero(r, -2, 2)];
      final p = Poly.fromInts(pc);
      final k = _nonZero(r, -5, 6);
      final t = _pick(r, [1, 2, -1]);
      // f(x)=P(x)+C, f(0)=k → C=k−P(0)
      final cval = Rational(k) - p.evaluate(Rational(0));
      if (cval == Rational(0)) return null;
      final value = p.evaluate(Rational(t)) + cval;
      final named = r.nextBool() ? 'f' : 'F';
      return _numItem(
        'i03_property_roundtrip',
        'ddxint',
        '함수 $named(x)=∫((d)/(dx)(${polyText(p)}))dx이고 $named(0)=${_i(k)}일 때, $named(${_i(t)})의 값은?',
        value,
        [
          p.evaluate(Rational(t)),
          p.derivative().evaluate(Rational(t)) + Rational(k),
          p.evaluate(Rational(t)) + Rational(k),
        ],
        '∫((d)/(dx)(${polyText(p)}))dx=${polyText(p)}+C이고 $named(0)=${_n(p.evaluate(Rational(0)))}+C=${_i(k)}이므로 C=${_n(cval)}이에요. 따라서 $named(${_i(t)})=${_n(value)}이에요. 오답 분석 — ${_n(p.evaluate(Rational(t)))} : C를 정하지 않았어요.',
        {'P': _coef(p), 'k': k, 't': t},
      );
    }
    final bigF = Poly.fromInts([0, _nonZero(r, -4, 4), 0, _nonZero(r, -2, 2)]);
    final m = _nonZero(r, 2, 3);
    final k = _nonZero(r, -3, 3);
    final ans = _add(_scale(bigF, Rational(m)), Poly.fromInts([0, k]));
    final options = _exprOptions(
      correct: polyText(ans, plusC: true),
      wrong: [
        polyText(_scale(bigF, Rational(m)).derivative() + Rational(k), plusC: true),
        polyText(_add(bigF, Poly.fromInts([0, k])), plusC: true),
        '${polyText(_scale(bigF, Rational(m)))}${_term(Rational(k), 0)}+C',
        polyText(_scale(bigF, Rational(m)), plusC: true),
        polyText(_add(_scale(bigF, Rational(m)), Poly.fromInts([0, -k])), plusC: true),
      ],
    );
    if (options == null) return null;
    return _item(
      'i03_property_roundtrip',
      'kfplus',
      '∫f(x)dx=${polyText(bigF)}+C일 때, ∫(${m}f(x)${_term(Rational(k), 0)})dx와 같은 것은?',
      options,
      '∫(${m}f(x)${_term(Rational(k), 0)})dx=$m∫f(x)dx+∫(${_i(k)})dx=${polyText(ans)}+C예요. 오답 분석 — ${polyText(_scale(bigF, Rational(m)))}${_term(Rational(k), 0)}+C : 상수 ${_i(k)}을 적분하지 않고 그대로 두었어요.',
      {'F': _coef(bigF), 'm': m, 'k': k},
    );
  }

  static IntegralItem? _u03Expand(Random r) {
    final mode = r.nextInt(4);
    if (mode == 0 || mode == 3) {
      final p = _nonZero(r, -4, 4);
      var q = _nonZero(r, -4, 4);
      if (p + q == 0) q = q > 0 ? q + 1 : q - 1;
      final product = Poly.fromInts([p * q, p + q, 1]);
      final ans = _integrate(product);
      final factors = '${_linFactor(p)}${_linFactor(q)}';
      if (mode == 0) {
        final options = _exprOptions(
          correct: polyText(ans, plusC: true),
          wrong: [
            polyText(Poly([Rational(0), ...product.coefficients]), plusC: true),
            polyText(product.derivative(), plusC: true),
            '${polyText(_dropLowest(ans))}${_term(Rational(p * q), 0)}+C',
            polyText(_integrate(Poly.fromInts([p * q, 0, 1])), plusC: true),
            polyText(_flipTerm(ans, 2), plusC: true),
          ],
        );
        if (options == null) return null;
        return _item(
          'i03_expand_simplify',
          'product',
          '∫${factors}dx와 같은 것은?',
          options,
          '$factors=${polyText(product)}이므로 ∫(${polyText(product)})dx=${polyText(ans)}+C예요. 오답 분석 — ${polyText(product.derivative())}+C : 곱을 미분했어요. / ${polyText(_integrate(Poly.fromInts([p * q, 0, 1])))}+C : 가운데 항을 빠뜨리고 전개했어요.',
          {'p': p, 'q': q},
        );
      }
      final k = _range(r, -4, 5);
      final t = _pick(r, [3, -3, 6]);
      final full = Poly([Rational(k), ...ans.coefficients.skip(1)]);
      final value = full.evaluate(Rational(t));
      return _numItem(
        'i03_expand_simplify',
        'productValue',
        '함수 f(x)=∫${factors}dx이고 f(0)=${_i(k)}일 때, f(${_i(t)})의 값은?',
        value,
        [
          ans.evaluate(Rational(t)),
          product.evaluate(Rational(t)),
          Poly([Rational(k), ...product.coefficients]).evaluate(Rational(t)),
        ],
        '$factors=${polyText(product)}이므로 f(x)=${polyText(_trimPoly(ans))}+C예요. f(0)=C=${_i(k)}이므로 f(${_i(t)})=${_n(value)}이에요. 오답 분석 — ${_n(ans.evaluate(Rational(t)))} : C를 빠뜨렸어요.',
        {'p': p, 'q': q, 'k': k, 't': t},
      );
    }
    if (mode == 1) {
      final s = _nonZero(r, -2, 2);
      final t = _nonZero(r, -3, 3);
      // (x+s)²(x+t)
      final sq = Poly.fromInts([s * s, 2 * s, 1]);
      final product = _mul(sq, Poly.fromInts([t, 1]));
      final ans = _integrate(product);
      final wrongSq = _mul(Poly.fromInts([s * s, 0, 1]), Poly.fromInts([t, 1]));
      final options = _exprOptions(
        correct: polyText(ans, plusC: true),
        wrong: [
          polyText(product.derivative(), plusC: true),
          '${polyText(_dropLowest(ans))}${_term(product.coefficients[0], 0)}+C',
          polyText(_integrate(wrongSq), plusC: true),
          polyText(Poly([Rational(0), ...product.coefficients]), plusC: true),
          polyText(_flipTerm(ans, 1), plusC: true),
        ],
      );
      if (options == null) return null;
      return _item(
        'i03_expand_simplify',
        'square',
        '∫(x${_term(Rational(s), 0)})²${_linFactor(t)}dx와 같은 것은?',
        options,
        '(x${_term(Rational(s), 0)})²${_linFactor(t)}=${polyText(product)}이므로 ${polyText(ans)}+C예요. (x${_term(Rational(s), 0)})²은 x²${_term(Rational(2 * s), 1)}${_term(Rational(s * s), 0)}이에요. 오답 분석 — ${polyText(_integrate(wrongSq))}+C : (x${_term(Rational(s), 0)})²을 x²${_term(Rational(s * s), 0)}로 전개했어요.',
        {'s': s, 't': t},
      );
    }
    // mode 2: 분수식 약분
    final a = _nonZero(r, -3, 3);
    final cube = r.nextBool();
    final num = cube
        ? Poly.fromInts([-(a * a * a), 0, 0, 1])
        : Poly.fromInts([-(a * a), 0, 1]);
    final quotient = cube ? Poly.fromInts([a * a, a, 1]) : Poly.fromInts([a, 1]);
    final ans = _integrate(quotient);
    final wrongQ = cube ? Poly.fromInts([-(a * a), 0, 1]) : Poly.fromInts([-a, 1]);
    final options = _exprOptions(
      correct: polyText(ans, plusC: true),
      wrong: [
        polyText(_integrate(wrongQ), plusC: true),
        polyText(Poly([Rational(0), ...quotient.coefficients]), plusC: true),
        '${polyText(_dropLowest(ans))}${_term(quotient.coefficients[0], 0)}+C',
        polyText(_flipTerm(ans, 1), plusC: true),
        polyText(_integrate(num), plusC: true),
      ],
    );
    if (options == null) return null;
    final den = 'x${_term(Rational(-a), 0)}';
    return _item(
      'i03_expand_simplify',
      'fraction',
      '∫(${polyText(num)})/($den)dx와 같은 것은? (단, x≠${_i(a)})',
      options,
      '${polyText(num)}=($den)(${polyText(quotient)})이므로 약분하면 ${polyText(quotient)}이에요. 따라서 ${polyText(ans)}+C예요. 오답 분석 — ${polyText(_integrate(num))}+C : 분자만 적분했어요.',
      {'a': a, 'cube': cube ? 1 : 0},
    );
  }

  static IntegralItem? _u03Letter(Random r) {
    final mode = r.nextInt(4);
    if (mode == 0 || mode == 1) {
      final p = _nonZero(r, 1, 4) * 2;
      final q = _pick(r, [-5, -3, -1, 1, 3, 5]);
      final px = '${p}x';
      final qt = '${q.abs() == 1 ? '' : q.abs()}t';
      final body = '$px${q < 0 ? '−' : '+'}$qt';
      if (mode == 0) {
        // t는 상수, x로 적분
        final c1 = p ~/ 2;
        final correct = '${_coefX(c1, 'x²')}${_signed(q)}tx+C';
        final options = _exprOptions(
          correct: correct,
          wrong: [
            '${_coefX(c1, 'x²')}${_signed(q)}x+C',
            '${_coefX(c1, 'x²')}${_signed(q)}t+C',
            '${_coefX(c1, 'x²')}${q < 0 ? '−' : '+'}(${q.abs()})/(2)t²+C',
            '$p${_signed(q)}t+C',
            '${_coefX(p, 'x²')}${_signed(q)}tx+C',
          ],
        );
        if (options == null) return null;
        return _item(
          'i03_letter_combine',
          'dxConst',
          't가 상수일 때, ∫($body)dx와 같은 것은?',
          options,
          'dx이므로 x로 적분하고 t는 상수로 봐요. ∫($body)dx=$correct예요. 오답 분석 — ${_coefX(c1, 'x²')}${q < 0 ? '−' : '+'}(${q.abs()})/(2)t²+C : t를 적분변수로 착각했어요.',
          {'p': p, 'q': q, 'v': 'x'},
        );
      }
      final correct = '${p}xt${q < 0 ? '−' : '+'}(${q.abs()})/(2)t²+C';
      final options = _exprOptions(
        correct: correct,
        wrong: [
          '${_coefX(p ~/ 2, 'x²')}${_signed(q)}tx+C',
          '${p}xt${_signed(q)}t²+C',
          '${p}x${q < 0 ? '−' : '+'}(${q.abs()})/(2)t²+C',
          '${_coefX(p ~/ 2, 'x²')}${q < 0 ? '−' : '+'}(${q.abs()})/(2)t²+C',
          '${p}xt${q < 0 ? '+' : '−'}(${q.abs()})/(2)t²+C',
        ],
      );
      if (options == null) return null;
      return _item(
        'i03_letter_combine',
        'dtConst',
        'x가 상수일 때, ∫($body)dt와 같은 것은?',
        options,
        'dt이므로 t로 적분하고 x는 상수로 봐요. ∫($body)dt=$correct예요. 오답 분석 — ${_coefX(p ~/ 2, 'x²')}${_signed(q)}tx+C : x를 적분변수로 적분했어요.',
        {'p': p, 'q': q, 'v': 't'},
      );
    }
    if (mode == 2) {
      final a = _nonZero(r, -4, 5);
      final p = _pick(r, [1, 2]);
      // f(x)=∫(3x²+2ax)dx, f(0)=0, f(p)=p³+a p²
      final value = p * p * p + a * p * p;
      return _numItem(
        'i03_letter_combine',
        'findA',
        '함수 f(x)=∫(3x²+2ax)dx가 f(0)=0, f(${_i(p)})=${_i(value)}을 만족시킬 때, 상수 a의 값은?',
        Rational(a),
        [Rational(a + p), Rational(2 * a), Rational(-a)],
        'f(x)=x³+ax²+C이고 f(0)=C=0이에요. f(${_i(p)})=${_i(p * p * p)}+${p * p == 1 ? '' : p * p}a=${_i(value)}이므로 a=${_i(a)}예요.',
        {'a': a, 'p': p},
      );
    }
    final m = _nonZero(r, -3, 3);
    final a = 3 * m + 1;
    final p = _nonZero(r, -4, 4);
    final q = _nonZero(r, -4, 4);
    return _numItem(
      'i03_letter_combine',
      'combine',
      '∫(ax²${_term(Rational(p), 1)})dx−∫(x²${_term(Rational(q), 1)})dx를 계산한 결과에서 x³의 계수가 ${_i(m)}일 때, 상수 a의 값은?',
      Rational(a),
      [Rational(3 * m - 1), Rational(m + 1), Rational(3 * m)],
      '두 부정적분을 합치면 ∫((a−1)x²${_term(Rational(p - q), 1)})dx=(a−1)/(3)x³+…+C예요. x³의 계수가 (a−1)/(3)=${_i(m)}이므로 a=${_i(a)}예요. 오답 분석 — ${_i(3 * m - 1)} : 빼는 식의 부호를 틀렸어요. / ${_i(m + 1)} : 나누기 3을 빠뜨렸어요.',
      {'m': m, 'a': a},
    );
  }

  // ───────────────────────── 공용 도구 ─────────────────────────

  static IntegralItem _item(
    String typeId,
    String modeId,
    String stem,
    List<String> options,
    String explanation,
    Map<String, Object> spec,
  ) {
    assert(options.length == 5);
    final cleanStem = fixJosa(stem);
    return IntegralItem(
      problem: MathProblem(
        question:
            '$cleanStem\n${[for (var i = 0; i < options.length; i++) '${i + 1}. ${options[i]}'].join('\n')}',
        answer: '1',
        explanation: fixJosa(cleanExplanation(explanation, options)),
        multipleChoiceGridLayout: true,
        practiceTypeId: typeId,
      ),
      modeId: modeId,
      spec: {...spec, 'mode': modeId, 'correct': options.first},
    );
  }


  /// 「오답 분석 — 값 : 이유 / …」에서 실제 오답 보기에 없는 값·중복 값을 지운다.
  /// (오답 후보가 정답과 겹치거나 5개를 넘어 잘린 경우)
  static String cleanExplanation(String explanation, List<String> options) {
    const marker = '오답 분석 — ';
    final at = explanation.indexOf(marker);
    if (at < 0) return explanation;
    final head = explanation.substring(0, at).trimRight();
    final wrong = options.skip(1).toSet();
    final seen = <String>{};
    final kept = <String>[];
    for (final seg in explanation.substring(at + marker.length).split(' / ')) {
      final cut = seg.indexOf(' : ');
      if (cut < 0) continue;
      final value = seg.substring(0, cut).trim();
      if (!wrong.contains(value) || !seen.add(value)) continue;
      kept.add(seg.trim());
    }
    if (kept.isEmpty) return head;
    return '$head $marker${kept.join(' / ')}';
  }

  static const _vowelEnd = '2459xtCabck';
  static const _pairs = <List<String>>[
    ['이에요', '예요'],
    ['이라서', '라서'],
    ['을', '를'],
    ['이', '가'],
    ['은', '는'],
    ['과', '와'],
  ];

  /// 숫자·문자 식 뒤 조사를 읽는 소리에 맞춘다. 예: 4이에요→4예요, 7를→7을, x을→x를.
  static String fixJosa(String text) {
    final alt = _pairs.expand((p) => p).toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    final re = RegExp(
      '([0-9xtCabck²³⁴⁵⁶⁷⁸⁹ⁿ)])(${alt.join('|')})(?=[\\s.,?!)]|\$)',
    );
    return text.replaceAllMapped(re, (m) {
      final before = text.substring(0, m.start + 1);
      final last = _readLast(before);
      if (last == null) return m.group(0)!;
      final particle = m.group(2)!;
      final pair = _pairs.firstWhere((p) => p.contains(particle));
      final vowel = _vowelEnd.contains(last);
      return '${m.group(1)}${vowel ? pair[1] : pair[0]}';
    });
  }

  /// 식의 마지막 읽는 소리를 대표하는 글자. 괄호로 끝나면 분수의 분자나 괄호 안 마지막 글자.
  static String? _readLast(String s) {
    final ch = s[s.length - 1];
    if (ch != ')') return ch;
    final frac = RegExp(r'\(([^()]*)\)/\(([^()]*)\)$').firstMatch(s);
    final inner = frac != null
        ? frac.group(1)!
        : RegExp(r'\(([^()]*)\)$').firstMatch(s)?.group(1);
    if (inner == null || inner.isEmpty) return null;
    return _readLast(inner);
  }

  static IntegralItem? _numItem(
    String typeId,
    String modeId,
    String stem,
    Rational correct,
    List<Rational> wrong,
    String explanation,
    Map<String, Object> spec,
  ) {
    final values = <Rational>[correct];
    for (final w in wrong) {
      if (values.length == 5) break;
      if (!values.contains(w)) values.add(w);
    }
    for (final d in const [1, -1, 2, -2, 3, -3, 4, -4, 5, -5]) {
      if (values.length == 5) break;
      final v = correct + Rational(d);
      if (!values.contains(v)) values.add(v);
    }
    return _item(
      typeId,
      modeId,
      stem,
      [for (final v in values) _n(v)],
      explanation,
      {...spec, 'answerValue': correct.toString()},
    );
  }

  /// 식 보기: 정답이 맨 앞, 서로 다른 오답 4개. 모자라면 null(다시 뽑기).
  static List<String>? _exprOptions({
    required String correct,
    required List<String> wrong,
  }) {
    final out = <String>[correct];
    for (final w in wrong) {
      if (out.length == 5) break;
      if (!out.contains(w)) out.add(w);
    }
    return out.length == 5 ? out : null;
  }

  static List<String> _coef(Poly p) => [for (final c in p.coefficients) c.toString()];

  static int _range(Random r, int min, int max) => min + r.nextInt(max - min + 1);

  static int _nonZero(Random r, int min, int max) {
    int v;
    do {
      v = _range(r, min, max);
    } while (v == 0);
    return v;
  }

  static int _pick(Random r, List<int> values) => values[r.nextInt(values.length)];

  static String _i(int v) => v < 0 ? '−${v.abs()}' : '$v';

  /// 값 표기: 정수는 그대로, 분수는 (분자)/(분모), 음수는 앞에 −.
  static String _n(Rational v) {
    if (v.denominator == 1) return _i(v.numerator);
    final body = '(${v.numerator.abs()})/(${v.denominator})';
    return v.numerator < 0 ? '−$body' : body;
  }

  static String _signed(int v) => v < 0 ? '−${v.abs() == 1 ? '' : v.abs()}' : '+${v == 1 ? '' : v}';

  static String _coefX(int c, String body) =>
      c == 1 ? body : (c == -1 ? '−$body' : '${_i(c)}$body');

  static const _sup = {
    '0': '⁰', '1': '¹', '2': '²', '3': '³', '4': '⁴',
    '5': '⁵', '6': '⁶', '7': '⁷', '8': '⁸', '9': '⁹',
  };

  static String _pow(String v, int power) {
    if (power == 0) return '';
    if (power == 1) return v;
    return '$v${'$power'.split('').map((d) => _sup[d]!).join()}';
  }

  /// 부호가 붙은 항 하나(첫 항이 아닐 때). [name]이 있으면 계수 대신 문자.
  static String _term(Rational c, int power, [String name = '', String v = 'x']) {
    if (name.isNotEmpty) {
      final sign = c.numerator < 0 ? '−' : '+';
      return '$sign$name${_pow(v, power)}';
    }
    if (c.numerator == 0) return '';
    final sign = c.numerator < 0 ? '−' : '+';
    final abs = Rational(c.numerator.abs(), c.denominator);
    return '$sign${_coefBody(abs, power, v)}';
  }

  static String _coefBody(Rational abs, int power, String v) {
    final variable = _pow(v, power);
    if (power == 0) return _n(abs);
    if (abs.denominator == 1) {
      return abs.numerator == 1 ? variable : '${abs.numerator}$variable';
    }
    return '(${abs.numerator})/(${abs.denominator})$variable';
  }

  /// 다항식을 앱 마크업으로 쓴다. 높은 차수부터, 상수항은 마지막.
  static String polyText(Poly p, {String v = 'x', bool plusC = false}) {
    final b = StringBuffer();
    for (var power = p.coefficients.length - 1; power >= 0; power--) {
      final c = p.coefficients[power];
      if (c.numerator == 0) continue;
      final abs = Rational(c.numerator.abs(), c.denominator);
      final body = _coefBody(abs, power, v);
      if (b.isEmpty) {
        b.write(c.numerator < 0 ? '−$body' : body);
      } else {
        b.write(c.numerator < 0 ? '−$body' : '+$body');
      }
    }
    final text = b.isEmpty ? '0' : b.toString();
    return plusC ? (text == '0' ? 'C' : '$text+C') : text;
  }

  static String _linFactor(int root) => '(x${_term(Rational(root), 0)})';

  static Poly _integrate(Poly p) => Poly([
    Rational(0),
    for (var k = 0; k < p.coefficients.length; k++)
      p.coefficients[k] / Rational(k + 1),
  ]);

  static Poly _add(Poly a, Poly b) {
    final n = max(a.coefficients.length, b.coefficients.length);
    return Poly([
      for (var k = 0; k < n; k++)
        (k < a.coefficients.length ? a.coefficients[k] : Rational(0)) +
            (k < b.coefficients.length ? b.coefficients[k] : Rational(0)),
    ]);
  }

  static Poly _scale(Poly a, Rational k) =>
      Poly([for (final c in a.coefficients) c * k]);

  static Poly _lin(Rational p, Poly a, Rational q, Poly b) =>
      _add(_scale(a, p), _scale(b, q));

  static Poly _mul(Poly a, Poly b) {
    final out = List<Rational>.filled(
      a.coefficients.length + b.coefficients.length - 1,
      Rational(0),
    );
    for (var i = 0; i < a.coefficients.length; i++) {
      for (var j = 0; j < b.coefficients.length; j++) {
        out[i + j] = out[i + j] + a.coefficients[i] * b.coefficients[j];
      }
    }
    return Poly(out);
  }

  static Poly _trimPoly(Poly p) => Poly(p.coefficients);

  /// [power]차 항의 부호를 바꾼다(그 항이 0이면 그대로).
  static Poly _flipTerm(Poly p, int power) => Poly([
    for (var k = 0; k < p.coefficients.length; k++)
      k == power ? -p.coefficients[k] : p.coefficients[k],
  ]);

  /// 0이 아닌 가장 낮은 차수 항을 뺀다.
  static Poly _dropLowest(Poly p) {
    final cs = [...p.coefficients];
    for (var k = 0; k < cs.length; k++) {
      if (cs[k].numerator != 0) {
        cs[k] = Rational(0);
        break;
      }
    }
    return Poly(cs);
  }

  static Poly _scaleTop(Poly p, int factor) {
    final cs = [...p.coefficients];
    cs[cs.length - 1] = cs[cs.length - 1] * Rational(factor);
    return Poly(cs);
  }
}

extension on Poly {
  Poly operator +(Rational k) => Poly([
    coefficients[0] + k,
    ...coefficients.skip(1),
  ]);
}
