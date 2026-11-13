import 'dart:math';

import 'package:morpheusmath/features/math_training/data/calculus_theory_diagrams.dart';
import 'package:morpheusmath/features/math_training/data/integral_generators_p1.dart';
import 'package:morpheusmath/features/math_training/domain/derivative_math.dart';
import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';
import 'package:morpheusmath/features/math_training/domain/math_problem.dart';

/// 신판 적분 P2(Word 07·08·09·10·13·17·18·21·24 → H-INT-04~12)의 파라미터 문항 생성기.
/// 유형마다 묻는 방식을 여러 가지로 두고, 정답은 보기 1번에 둔다.
abstract final class IntegralGeneratorsP2 {
  static const supportedTypeIds = <String>{
    'i04_value_sign',
    'i04_graph_area',
    'i04_variable_orient',
    'i05_poly_value',
    'i05_expand_cancel',
    'i05_letter_bounds',
    'i06_diff_integral',
    'i06_ftc_values',
    'i06_ftc_connect',
    'i07_lin_combo',
    'i07_interval_split',
    'i07_combine_intervals',
    'i08_def_values',
    'i08_recover_f',
    'i08_reversed',
    'i09_one_side',
    'i09_cross_axis',
    'i09_enclosed',
    'i10_given_bounds',
    'i10_intersect',
    'i10_swap',
    'i11_position',
    'i11_distance',
    'i11_accel',
    'i12_compute',
    'i12_defined',
    'i12_area_motion',
    'i13_point',
    'i13_tangent',
    'i13_extrema',
    'i14_relation',
    'i14_sumdiff',
    'i14_piece',
    'i14a_product',
    'i14a_eqn',
    'i14a_nested',
    'i15_piece',
    'i15_abs',
    'i15_evenodd',
    'i15_period',
    'i15a_absk',
    'i15a_symper',
    'i15a_minfn',
    'i16_fixed',
    'i16_coeff',
    'i16_bound',
    'i17_ext',
    'i17_mm',
    'i17_lim',
    'i17a_xt',
    'i17a_move',
    'i17a_outx',
    'i18_tan',
    'i18_equal',
    'i18_sym',
    'i18a_ext',
    'i18a_ratio',
    'i18a_horiz',
    'i19_turn',
    'i19_return',
    'i19_throw',
    'i19a_meet',
    'i19a_split',
    'i19a_const',
    'i20_anti',
    'i20_defint',
    'i20_motion',
    'i20_area',
    'i20a_func',
    'i20a_calc',
    'i20a_area',
  };

  static List<MathProblem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) => [
    for (final item in generateItems(
      typeId: typeId,
      count: count,
      random: random,
    ))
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
      if (!seen.add(IntegralGeneratorsP1.stemKey(item.problem.question))) {
        continue;
      }
      out.add(item);
    }
    return out;
  }

  static IntegralItem? _one(String typeId, Random r) => switch (typeId) {
    'i04_value_sign' => _valueSign(r),
    'i04_graph_area' => _graphArea(r),
    'i04_variable_orient' => _variableOrient(r),
    'i05_poly_value' => _polyValue(r),
    'i05_expand_cancel' => _expandCancel(r),
    'i05_letter_bounds' => _letterBounds(r),
    'i06_diff_integral' => _diffIntegral(r),
    'i06_ftc_values' => _ftcValues(r),
    'i06_ftc_connect' => _ftcConnect(r),
    'i07_lin_combo' => _linCombo(r),
    'i07_interval_split' => _intervalSplit(r),
    'i07_combine_intervals' => _combineIntervals(r),
    'i08_def_values' => _defValues(r),
    'i08_recover_f' => _recoverF(r),
    'i08_reversed' => _reversed(r),
    'i09_one_side' => _oneSide(r),
    'i09_cross_axis' => _crossAxis(r),
    'i09_enclosed' => _enclosed(r),
    'i10_given_bounds' => _givenBounds(r),
    'i10_intersect' => _intersectArea(r),
    'i10_swap' => _swapArea(r),
    'i11_position' => _positionFromV(r),
    'i11_distance' => _distanceFromV(r),
    'i11_accel' => _accelMotion(r),
    'i12_compute' => _computeMix(r),
    'i12_defined' => _definedMix(r),
    'i12_area_motion' => _areaMotion(r),
    'i13_point' => _recoverPointMix(r),
    'i13_tangent' => _tangentMix(r),
    'i13_extrema' => _extremaMix(r),
    'i14_relation' => _relationMix(r),
    'i14_sumdiff' => _sumdiffMix(r),
    'i14_piece' => _pieceMix(r),
    'i14a_product' => _productMix(r),
    'i14a_eqn' => _eqnMix(r),
    'i14a_nested' => _nestedMix(r),
    'i15_piece' => _pw15Mix(r),
    'i15_abs' => _ab15Mix(r),
    'i15_evenodd' => _eo15Mix(r),
    'i15_period' => _pd15Mix(r),
    'i15a_absk' => _abskMix(r),
    'i15a_symper' => _symperMix(r),
    'i15a_minfn' => _minfnMix(r),
    'i16_fixed' => _fixedMix(r),
    'i16_coeff' => _coeffMix(r),
    'i16_bound' => _boundMix(r),
    'i17_ext' => _ext17Mix(r),
    'i17_mm' => _mm17Mix(r),
    'i17_lim' => _lim17Mix(r),
    'i17a_xt' => _xt17aMix(r),
    'i17a_move' => _mv17aMix(r),
    'i17a_outx' => _ox17aMix(r),
    'i18_tan' => _tn18Mix(r),
    'i18_equal' => _eq18Mix(r),
    'i18_sym' => _sy18Mix(r),
    'i18a_ext' => _ex18aMix(r),
    'i18a_ratio' => _ra18aMix(r),
    'i18a_horiz' => _hz18aMix(r),
    'i19_turn' => _tr19Mix(r),
    'i19_return' => _rt19Mix(r),
    'i19_throw' => _th19Mix(r),
    'i19a_meet' => _mt19aMix(r),
    'i19a_split' => _sp19aMix(r),
    'i19a_const' => _kc19aMix(r),
    'i20_anti' => _m20Anti(r),
    'i20_defint' => _m20Defint(r),
    'i20_motion' => _m20Motion(r),
    'i20_area' => _m20Area(r),
    'i20a_func' => _m20aFunc(r),
    'i20a_calc' => _m20aCalc(r),
    'i20a_area' => _m20aArea(r),
    _ => null,
  };

  static IntegralItem? _valueSign(Random r) {
    final modes = [_valueCompute, _valueWhichZero, _valueNegativeBound, _valueFbOnlyCheck];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _graphArea(Random r) {
    final modes = [_graphTriangle, _graphSignedLine, _graphS1S2, _graphS1S2Combo];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _variableOrient(Random r) {
    final modes = [_varRename, _varReverse, _varSameEndSum, _varFindK];
    return modes[r.nextInt(modes.length)](r);
  }

  /// 다항함수의 정적분 값을 구한다.
  static IntegralItem? _valueCompute(Random r) {
    final f = _smallPoly(r);
    var a = r.nextInt(5) - 2;
    var b = a + 1 + r.nextInt(4);
    if (a == b) b = a + 2;
    final correct = _def(f, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(f);
    final fb = F.evaluate(Rational(b));
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      fb,
      fa,
      -correct,
      fb + fa,
      _defPoint(f, b) - _defPoint(f, a),
      Rational(b) - Rational(a),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i04_value_sign',
      'value',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(fb)}−(${_num(fa)})=${_num(correct)}예요.  오답 분석 — ${_num(fb)} : 위끝만 대입했어요. / ${_num(fa)} : 아래끝만 구했어요. / ${_num(-correct)} : F(아래끝)−F(위끝)으로 순서를 바꿨어요.',
      {'mode': 'value', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 다섯 정적분 가운데 값이 0인 것을 고른다.
  static IntegralItem? _valueWhichZero(Random r) {
    final kind = r.nextInt(2);
    late String correct;
    late String why;
    late List<String> rest;
    if (kind == 0) {
      final p = 1 + r.nextInt(3);
      correct = '∫_{${_n(-p)}}^{${_n(p)}} x dx';
      why =
          '$correct=[(1)/(2)x²]_{${_n(-p)}}^{${_n(p)}}=${_num(Rational(p * p, 2))}−${_num(Rational(p * p, 2))}=0이에요. 위와 아래의 넓이가 같아서 상쇄돼요.';
      rest = [
        '∫_{${_n(-p)}}^{${_n(p)}} x²dx',
        '∫_{0}^{${_n(p)}} x dx',
        '∫_{0}^{${_n(p + 1)}} x dx',
        '∫_{${_n(p)}}^{${_n(p + 1)}} 2x dx',
      ];
    } else {
      final a = 1 + r.nextInt(3);
      final c = a + 2 + r.nextInt(2);
      correct = '∫_{${_n(a)}}^{${_n(a)}} (x²+1)dx';
      why = '위끝과 아래끝이 같으면 F(a)−F(a)=0이므로 $correct=0이에요.';
      rest = [
        '∫_{${_n(a)}}^{${_n(c)}} x dx',
        '∫_{${_n(-1)}}^{${_n(1)}} x²dx',
        '∫_{0}^{${_n(a)}} 2x dx',
        '∫_{${_n(a)}}^{${_n(c)}} 1 dx',
      ];
    }
    return _item(
      'i04_value_sign',
      'which_zero',
      '다음 중 값이 0인 것은?',
      [correct, ...rest],
      '$why  오답 분석 — 나머지 정적분은 값이 0이 아니에요.',
      {'mode': 'which_zero', 'correct': correct},
    );
  }

  /// 아래끝이 음수인 F(b)−F(a) 계산.
  static IntegralItem? _valueNegativeBound(Random r) {
    final a = -(1 + r.nextInt(3));
    final b = r.nextInt(3);
    if (b == a) return null;
    final p = Poly([
      Rational(0),
      Rational((r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1)),
      Rational(r.nextBool() ? 2 : 3),
    ]);
    final correct = _def(p, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(p);
    final fb = F.evaluate(Rational(b));
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      -correct,
      fb,
      fb + fa,
      fa,
      Rational(a + b),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(p);
    return _item(
      'i04_value_sign',
      'neg_bound',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx의 값은? (아래끝 대입은 괄호로 묶어 빼요.)',
      [_num(correct), ...wrong.take(4).map(_num)],
      'F(x)=${IntegralGeneratorsP1.polyText(F)}이므로 F(${_n(b)})−F(${_n(a)})=${_num(fb)}−(${_num(fa)})=${_num(correct)}예요.  오답 분석 — ${_num(-correct)} : 빼는 순서를 바꿨어요. / ${_num(fb)} : 위끝만 대입했어요. / ${_num(fb + fa)} : 아래끝을 빼지 않고 더했어요.',
      {'mode': 'neg_bound', 'f': _spec(p), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 위끝만 대입하는 실수를 가려 내게 한다.
  static IntegralItem? _valueFbOnlyCheck(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final correct = _def(f, a, b);
    final F = _integrate(f);
    final fb = F.evaluate(Rational(b));
    if (!_plain(correct) || fb == correct) return null;
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      fb,
      fa,
      -correct,
      _defPoint(f, b),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i04_value_sign',
      'fb_check',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx를 [F(x)]_{${_n(a)}}^{${_n(b)}}로 계산한 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      'F(x)=${IntegralGeneratorsP1.polyText(F)}이고 정의가 F(위끝)−F(아래끝)이므로 ${_num(fb)}−(${_num(fa)})=${_num(correct)}예요. 위끝만 대입하면 ${_num(fb)}가 되어 틀려요.',
      {'mode': 'fb_check', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 원점을 지나는 직선 삼각형 넓이.
  static IntegralItem? _graphTriangle(Random r) {
    final m = [1, 2, 3, 4][r.nextInt(4)];
    final b = 2 + r.nextInt(4);
    final height = m * b;
    final correct = Rational(m * b * b, 2);
    if (!_plain(correct)) return null;
    final wrong = _uniqueRationals(correct, [
      Rational(height),
      Rational(m * b * b),
      Rational(b),
      Rational(m * b * b, 2) * Rational(-1),
      Rational(m + b),
    ]);
    if (wrong.length < 4) return null;
    final fx = m == 1 ? 'x' : '${m}x';
    return _item(
      'i04_graph_area',
      'triangle',
      '그림은 y=$fx의 그래프이다. ∫_{0}^{${_n(b)}} $fx dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '밑변 ${_n(b)}, 높이 ${_n(height)}인 삼각형의 넓이는 (1)/(2)×${_n(b)}×${_n(height)}=${_num(correct)}예요. 계산하면 [${m == 1 ? '(1)/(2)x²' : (m == 2 ? 'x²' : '($m)/(2)x²')}]_{0}^{${_n(b)}}=${_num(correct)}로 같아요.  오답 분석 — ${_n(height)} : f(${_n(b)})이에요 (적분하지 않았어요). / ${_n(m * b * b)} : 밑변 × 높이를 구했어요 (삼각형은 (1)/(2)을 곱해야 해요).',
      {
        'mode': 'triangle',
        'm': m,
        'c': 0,
        'a': 0,
        'b': b,
        'correct': _num(correct),
      },
      diagram: _lineDiagram(m, 0, 0, b, 'y=$fx  (0≤x≤$b)'),
    );
  }

  /// x축을 지나는 직선의 부호 있는 넓이.
  static IntegralItem? _graphSignedLine(Random r) {
    final m = [1, 2, -1, -2][r.nextInt(4)];
    final root = 1 + r.nextInt(4);
    final left = r.nextInt(root);
    var right = root + 1 + r.nextInt(3);
    if (right == left) right = root + 2;
    final c = -m * root;
    final f = Poly([Rational(c), Rational(m)]);
    final correct = _def(f, left, right);
    if (!_plain(correct)) return null;
    final above = _posArea(m, c, left, right);
    final below = _negArea(m, c, left, right);
    final wrong = _uniqueRationals(correct, [
      above + below,
      above,
      below,
      -correct,
      Rational(m * right + c),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i04_graph_area',
      'signed_line',
      '그림은 y=$fx의 그래프이다. ∫_{${_n(left)}}^{${_n(right)}} ($fx)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      'x=${_n(root)}에서 x축을 지나므로 위쪽 넓이 ${_num(above)}, 아래쪽 넓이 ${_num(below)}예요. 정적분은 위는 +, 아래는 −이므로 ${_num(above)}−${_num(below)}=${_num(correct)}예요.  오답 분석 — ${_num(above + below)} : 두 넓이를 더했어요. / ${_num(above)} : 위쪽 넓이만 구했어요. / ${_num(below)} : 아래쪽 넓이만 구했어요.',
      {
        'mode': 'signed_line',
        'm': m,
        'c': c,
        'a': left,
        'b': right,
        'correct': _num(correct),
      },
      diagram: _lineDiagram(m, c, left, right, 'y=$fx'),
    );
  }

  /// S₁, S₂가 주어질 때 ∫=S₁−S₂.
  static IntegralItem? _graphS1S2(Random r) {
    final s1 = 3 + r.nextInt(8);
    var s2 = 1 + r.nextInt(7);
    if (s2 == s1) s2 = s1 + 1;
    final correct = Rational(s1 - s2);
    final wrong = _uniqueRationals(correct, [
      Rational(s2 - s1),
      Rational(s1),
      Rational(s1 + s2),
      Rational(s2),
      Rational(s1 * s2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i04_graph_area',
      's1s2',
      '그림과 같이 닫힌구간 [a,c]에서 곡선 y=f(x)와 x축으로 둘러싸인 두 부분의 넓이가 S₁=$s1, S₂=$s2이다. ∫_{a}^{c} f(x)dx의 값은? (단, S₁은 x축 위, S₂는 x축 아래)',
      [_num(correct), ...wrong.take(4).map(_num)],
      '정적분은 S₁−S₂이므로 $s1−$s2=${_num(correct)}이에요.  오답 분석 — ${_n(s2 - s1)} : S₂−S₁이에요. / $s1 : S₁만 계산했어요. / ${s1 + s2} : 두 넓이를 더했어요.',
      {'mode': 's1s2', 's1': s1, 's2': s2, 'correct': _num(correct)},
      diagram: CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int04_s1s2__')!,
    );
  }

  /// S₁, S₂와 구간 조합(예: ∫_a^c − ∫_b^c).
  static IntegralItem? _graphS1S2Combo(Random r) {
    final s1 = 4 + r.nextInt(7);
    var s2 = 1 + r.nextInt(6);
    if (s2 == s1) s2 = s1 - 1;
    if (s2 <= 0) s2 = 1;
    final ac = s1 - s2;
    final bc = -s2;
    final kind = r.nextInt(3);
    late String stem;
    late Rational correct;
    late String why;
    if (kind == 0) {
      correct = Rational(ac - bc);
      stem =
          '그림과 같이 닫힌구간 [a,c]에서 곡선 y=f(x)와 x축으로 둘러싸인 두 부분의 넓이가 S₁=$s1, S₂=$s2이다. ∫_{a}^{c} f(x)dx−∫_{b}^{c} f(x)dx의 값은? (단, S₁은 x축 위, S₂는 x축 아래이고 f(b)=0)';
      why =
          '∫_{a}^{c} f(x)dx=$s1−$s2=${_n(ac)}, ∫_{b}^{c} f(x)dx=−$s2=${_n(bc)}이므로 ${_n(ac)}−(${_n(bc)})=${_num(correct)}이에요.';
    } else if (kind == 1) {
      correct = Rational(s1);
      stem =
          '그림과 같이 닫힌구간 [a,c]에서 곡선 y=f(x)와 x축으로 둘러싸인 두 부분의 넓이가 S₁=$s1, S₂=$s2이다. ∫_{a}^{b} f(x)dx의 값은? (단, S₁은 x축 위, S₂는 x축 아래이고 f(b)=0)';
      why = 'a에서 b까지는 x축 위 넓이만 있으므로 ∫_{a}^{b} f(x)dx=S₁=$s1이에요.';
    } else {
      correct = Rational(bc);
      stem =
          '그림과 같이 닫힌구간 [a,c]에서 곡선 y=f(x)와 x축으로 둘러싸인 두 부분의 넓이가 S₁=$s1, S₂=$s2이다. ∫_{b}^{c} f(x)dx의 값은? (단, S₁은 x축 위, S₂는 x축 아래이고 f(b)=0)';
      why = 'b에서 c까지는 x축 아래이므로 ∫_{b}^{c} f(x)dx=−S₂=−$s2=${_n(bc)}이에요.';
    }
    final wrong = _uniqueRationals(correct, [
      Rational(s1 + s2),
      Rational(s1 - s2),
      Rational(s1),
      Rational(-s2),
      Rational(s2),
      Rational(s2 - s1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i04_graph_area',
      's1s2_combo',
      stem,
      [_num(correct), ...wrong.take(4).map(_num)],
      '$why  오답 분석 — ${s1 + s2} : 두 넓이를 더했어요. / $s1 : S₁만 구했어요.',
      {
        'mode': 's1s2_combo',
        's1': s1,
        's2': s2,
        'kind': kind,
        'correct': _num(correct),
      },
      diagram: CalculusTheoryDiagrams.extrasFor('__DIAGRAM:int04_s1s2__')!,
    );
  }

  /// 적분변수 이름만 다른 식.
  static IntegralItem? _varRename(Random r) {
    final a = 1 + r.nextInt(3);
    final b = a + 1 + r.nextInt(3);
    final p = r.nextBool() ? 'x²+1' : 'x²+2x';
    final q = p.replaceAll('x', 't');
    final correct = '∫_{${_n(a)}}^{${_n(b)}} ($q)dt';
    final options = [
      correct,
      '∫_{${_n(b)}}^{${_n(a)}} ($p)dx',
      '∫_{${_n(a)}}^{${_n(b - 1 < a ? b + 1 : b - 1)}} ($p)dx',
      '∫_{${_n(a)}}^{${_n(b)}} ($p)dt',
      '∫_{0}^{${_n(b)}} ($p)dx',
    ];
    if (options.toSet().length < 5) return null;
    return _item(
      'i04_variable_orient',
      'rename',
      '다음 중 ∫_{${_n(a)}}^{${_n(b)}} ($p)dx와 항상 같은 것은?',
      options,
      '적분변수의 문자가 달라도 구간과 식이 같으면 값이 같아요.  오답 분석 — ∫_{${_n(b)}}^{${_n(a)}} ($p)dx : 부호가 반대예요. / ∫_{${_n(a)}}^{${_n(b)}} ($p)dt : dt이므로 $p가 상수로 취급되어 값이 달라요.',
      {'mode': 'rename', 'a': a, 'b': b, 'p': p, 'correct': correct},
    );
  }

  /// 끝을 바꾸면 부호가 반대.
  static IntegralItem? _varReverse(Random r) {
    final a = 1 + r.nextInt(4);
    final b = a + 1 + r.nextInt(3);
    final k = (2 + r.nextInt(9)) * (r.nextBool() ? 1 : -1);
    final correct = Rational(-k);
    final wrong = _uniqueRationals(correct, [
      Rational(k),
      Rational(0),
      Rational(k + 1),
      Rational(-k - 1),
      Rational(2 * k),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i04_variable_orient',
      'reverse',
      '∫_{${_n(a)}}^{${_n(b)}} f(x)dx=${_n(k)}일 때, ∫_{${_n(b)}}^{${_n(a)}} f(t)dt의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '위끝과 아래끝을 바꾸면 부호가 반대가 되므로 ∫_{${_n(b)}}^{${_n(a)}} f(t)dt=−∫_{${_n(a)}}^{${_n(b)}} f(t)dt=−(${_n(k)})=${_num(correct)}이에요.  오답 분석 — ${_n(k)} : 부호를 바꾸지 않았어요. / 0 : 위끝과 아래끝이 같다고 착각했어요.',
      {'mode': 'reverse', 'a': a, 'b': b, 'k': k, 'correct': _num(correct)},
    );
  }

  /// 방향 바꾸기 + 같은 끝의 합.
  static IntegralItem? _varSameEndSum(Random r) {
    final a = 1 + r.nextInt(4);
    final b = a + 2 + r.nextInt(3);
    final c = a + 1;
    final k = 3 + r.nextInt(8);
    final correct = Rational(-k);
    final wrong = _uniqueRationals(correct, [
      Rational(k),
      Rational(0),
      Rational(-2 * k),
      Rational(k - 1),
      Rational(-k + 1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i04_variable_orient',
      'same_end',
      '∫_{${_n(a)}}^{${_n(b)}} f(x)dx=$k일 때, ∫_{${_n(b)}}^{${_n(a)}} f(t)dt+∫_{${_n(c)}}^{${_n(c)}} f(x)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '∫_{${_n(b)}}^{${_n(a)}} f(t)dt=−$k이고 ∫_{${_n(c)}}^{${_n(c)}} f(x)dx=0이므로 합은 ${_num(correct)}이에요.  오답 분석 — 0 : 같은 끝의 적분만 생각했어요. / $k : 부호를 바꾸지 않았어요. / ${_n(-2 * k)} : 같은 적분을 두 번 뺐어요.',
      {
        'mode': 'same_end',
        'a': a,
        'b': b,
        'c': c,
        'k': k,
        'correct': _num(correct),
      },
    );
  }

  /// ∫_p^k = 0인 k (같은 끝이 아닌 값).
  static IntegralItem? _varFindK(Random r) {
    if (r.nextBool()) {
      final p = 1 + r.nextInt(3);
      final correct = -p;
      final options = [_n(correct), _n(-2 * p), '0', _n(p), _n(2 * p)];
      if (options.toSet().length < 5) return null;
      return _item(
        'i04_variable_orient',
        'find_k',
        '∫_{${_n(p)}}^{k} 2x dx=0을 만족시키는 상수 k 중 ${_n(p)}이 아닌 것은?',
        options,
        '∫_{${_n(p)}}^{k} 2x dx=[x²]_{${_n(p)}}^{k}=k²−${p * p}=0이므로 k=${_n(p)} 또는 k=${_n(-p)}이에요. ${_n(p)}이 아닌 값은 ${_n(-p)}이에요.  오답 분석 — 0 : 대입하면 값이 0이 아니에요. / ${_n(p)} : 위끝과 아래끝이 같은 경우예요 (문제에서 제외된 값).',
        {'mode': 'find_k', 'kind': 0, 'p': p, 'correct': _n(correct)},
      );
    }
    final q = 1 + r.nextInt(3);
    final correct = 2 * q;
    final options = [_n(correct), '0', _n(q), _n(4 * q), _n(q + 1)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i04_variable_orient',
      'find_k_pos',
      '양수 k에 대하여 ∫_{0}^{k} (2x−${_n(2 * q)})dx=0일 때, k의 값은?',
      options,
      '∫_{0}^{k} (2x−${_n(2 * q)})dx=[x²−${_n(2 * q)}x]_{0}^{k}=k(k−${_n(2 * q)})=0이에요. k가 양수이므로 k=${_n(correct)}예요.  오답 분석 — 0 : k=0은 양수가 아니에요. / ${_n(q)} : 대입하면 조건에 맞지 않아요.',
      {'mode': 'find_k_pos', 'kind': 1, 'q': q, 'correct': _n(correct)},
    );
  }


  static IntegralItem? _polyValue(Random r) {
    final modes = [_polyCompute, _polyNegBound, _polyFbCheck, _polyConstTerm];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _expandCancel(Random r) {
    final modes = [_expProduct, _expSquare, _expCancel, _expCubicId];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _letterBounds(Random r) {
    final modes = [_letFindKPos, _letFindKGt, _letFindAx, _letFindConst];
    return modes[r.nextInt(modes.length)](r);
  }

  /// 다항함수를 항별로 적분해서 F(b)−F(a)를 구한다.
  static IntegralItem? _polyCompute(Random r) {
    final f = _smallPoly(r);
    var a = r.nextInt(4) - 1;
    var b = a + 1 + r.nextInt(4);
    if (a == b) b = a + 2;
    final correct = _def(f, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(f);
    final fb = F.evaluate(Rational(b));
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      fb,
      fa,
      -correct,
      fb + fa,
      _defPoint(f, b) - _defPoint(f, a),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i05_poly_value',
      'value',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(fb)}−(${_num(fa)})=${_num(correct)}예요.  오답 분석 — ${_num(fb)} : 위끝만 대입했어요. / ${_num(fa)} : 아래끝만 구했어요. / ${_num(-correct)} : 빼는 순서를 바꿨어요.',
      {'mode': 'value', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 아래끝이 음수일 때 괄호로 묶어 뺀다.
  static IntegralItem? _polyNegBound(Random r) {
    final a = -(1 + r.nextInt(3));
    final b = r.nextInt(4);
    if (b == a) return null;
    final p = Poly([
      Rational(r.nextBool() ? 1 : 2),
      Rational((r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1)),
      Rational(r.nextBool() ? 1 : 3),
    ]);
    final correct = _def(p, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(p);
    final fb = F.evaluate(Rational(b));
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      -correct,
      fb,
      fb + fa,
      fa,
      Rational(a + b),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(p);
    return _item(
      'i05_poly_value',
      'neg_bound',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx의 값은? (아래끝 대입은 괄호로 묶어 빼요.)',
      [_num(correct), ...wrong.take(4).map(_num)],
      'F(x)=${IntegralGeneratorsP1.polyText(F)}이므로 F(${_n(b)})−F(${_n(a)})=${_num(fb)}−(${_num(fa)})=${_num(correct)}예요.  오답 분석 — ${_num(-correct)} : 빼는 순서를 바꿨어요. / ${_num(fb)} : 위끝만 대입했어요. / ${_num(fb + fa)} : 아래끝을 빼지 않고 더했어요.',
      {'mode': 'neg_bound', 'f': _spec(p), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 위끝만 대입하는 실수를 가려 낸다.
  static IntegralItem? _polyFbCheck(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final correct = _def(f, a, b);
    final F = _integrate(f);
    final fb = F.evaluate(Rational(b));
    if (!_plain(correct) || fb == correct) return null;
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      fb,
      fa,
      -correct,
      _defPoint(f, b),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i05_poly_value',
      'fb_check',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx를 [F(x)]_{${_n(a)}}^{${_n(b)}}로 계산한 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      'F(x)=${IntegralGeneratorsP1.polyText(F)}이고 정의가 F(위끝)−F(아래끝)이므로 ${_num(fb)}−(${_num(fa)})=${_num(correct)}예요. 위끝만 대입하면 ${_num(fb)}가 되어 틀려요.',
      {'mode': 'fb_check', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 상수항의 적분 c(b−a)를 빠뜨리는 실수를 다룬다.
  static IntegralItem? _polyConstTerm(Random r) {
    final c0 = (r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1);
    final c1 = (r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1);
    final f = Poly([Rational(c0), Rational(c1)]);
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final correct = _def(f, a, b);
    if (!_plain(correct)) return null;
    final forgot = correct - Rational(c0 * (b - a));
    final F = _integrate(f);
    final fb = F.evaluate(Rational(b));
    final fa = F.evaluate(Rational(a));
    final wrong = _uniqueRationals(correct, [
      forgot,
      fb,
      -correct,
      Rational(c1 * (b - a)),
      Rational(c0 * (b - a)),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i05_poly_value',
      'const_term',
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '∫_{${_n(a)}}^{${_n(b)}} ($fx)dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(fb)}−(${_num(fa)})=${_num(correct)}예요. 상수항 ${_n(c0)}의 적분은 ${_n(c0)}×${_n(b - a)}=${_n(c0 * (b - a))}이에요.  오답 분석 — ${_num(forgot)} : 상수항의 적분을 빠뜨렸어요. / ${_num(fb)} : 위끝만 대입했어요.',
      {'mode': 'const_term', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// (x+p)(x+q) 또는 (mx+p)(x+q)를 전개한 뒤 적분한다.
  static IntegralItem? _expProduct(Random r) {
    final p0 = r.nextInt(5) - 2;
    var q = r.nextInt(5) - 2;
    if (q == p0) q = p0 + 1;
    final m = r.nextBool() ? 1 : (r.nextBool() ? 2 : 3);
    final f = Poly([
      Rational(p0 * q),
      Rational(m * q + p0),
      Rational(m),
    ]);
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final correct = _def(f, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(f);
    final left = m == 1 ? _lin('x', p0) : _lin('${m}x', p0);
    final right = _lin('x', q);
    final prodInt = _def(Poly([Rational(p0), Rational(m)]), a, b) *
        _def(Poly([Rational(q), Rational(1)]), a, b);
    final onlyQuad = _def(Poly([Rational(0), Rational(0), Rational(m)]), a, b);
    final wrong = _uniqueRationals(correct, [
      prodInt,
      onlyQuad,
      -correct,
      F.evaluate(Rational(b)),
      Rational((a + b) * m),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i05_expand_cancel',
      'product',
      '∫_{${_n(a)}}^{${_n(b)}} ($left)($right)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '($left)($right)=${IntegralGeneratorsP1.polyText(f)}이므로 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(correct)}이에요.  오답 분석 — ${_num(prodInt)} : 두 식을 따로 적분해서 곱했어요. / ${_num(onlyQuad)} : 최고차항만 적분했어요.',
      {
        'mode': 'product',
        'f': _spec(f),
        'a': a,
        'b': b,
        'correct': _num(correct),
      },
    );
  }

  /// (x+p)²를 전개한 뒤 적분한다. 가운데 항을 빠뜨리는 오답을 둔다.
  static IntegralItem? _expSquare(Random r) {
    final p0 = [1, 2, 3, -1, -2][r.nextInt(5)];
    final f = Poly([Rational(p0 * p0), Rational(2 * p0), Rational(1)]);
    final missed = Poly([Rational(p0 * p0), Rational(0), Rational(1)]);
    var a = r.nextInt(4) - 2;
    var b = a + 2 + r.nextInt(3);
    if (a == b) b = a + 3;
    final correct = _def(f, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(f);
    final missVal = _def(missed, a, b);
    final wrong = _uniqueRationals(correct, [
      missVal,
      -correct,
      F.evaluate(Rational(b)),
      Rational(p0 * p0 * (b - a)),
      _def(Poly([Rational(0), Rational(0), Rational(1)]), a, b),
    ]);
    if (wrong.length < 4) return null;
    final lin = _lin('x', p0);
    return _item(
      'i05_expand_cancel',
      'square',
      '∫_{${_n(a)}}^{${_n(b)}} ($lin)² dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '($lin)²=${IntegralGeneratorsP1.polyText(f)}이므로 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(correct)}이에요.  오답 분석 — ${_num(missVal)} : 가운데 항 ${_n(2 * p0)}x를 빠뜨리고 전개했어요.',
      {'mode': 'square', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// 구간 안에서 분모가 0이 되지 않는 분수식을 약분한 뒤 적분한다.
  static IntegralItem? _expCancel(Random r) {
    final p0 = [1, 2, 3, -1, -2][r.nextInt(5)];
    final q = [1, 2, 3, -1, -2, 0][r.nextInt(6)];
    // 약분 결과 x − q, 분모 x − p0. 구간은 p0를 포함하지 않게.
    if (p0 == q) return null;
    final simplified = Poly([Rational(-q), Rational(1)]);
    late int a, b;
    if (r.nextBool()) {
      a = p0 + 1;
      b = a + 1 + r.nextInt(3);
    } else {
      b = p0 - 1;
      a = b - 1 - r.nextInt(3);
    }
    if (a >= b) return null;
    // 구간이 p0를 포함하지 않는지 재확인
    if (a <= p0 && p0 <= b) return null;
    final correct = _def(simplified, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(simplified);
    final onlyX = _def(Poly([Rational(0), Rational(1)]), a, b);
    final uncancelled = _def(
      Poly([Rational(p0 * q), Rational(-(p0 + q)), Rational(1)]),
      a,
      b,
    );
    final wrong = _uniqueRationals(correct, [
      onlyX,
      uncancelled,
      -correct,
      F.evaluate(Rational(b)),
      Rational(b - a),
    ]);
    if (wrong.length < 4) return null;
    final num = _quadFromRoots(p0, q);
    final den = _lin('x', -p0);
    return _item(
      'i05_expand_cancel',
      'cancel',
      '∫_{${_n(a)}}^{${_n(b)}} ($num)/($den) dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '$num=($den)(${_lin('x', -q)})이므로 약분하면 ${_lin('x', -q)}예요. ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(simplified)})dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(correct)}예요.  오답 분석 — ${_num(onlyX)} : 약분한 식의 상수항을 빠뜨렸어요. / ${_num(uncancelled)} : 약분하지 않고 분자만 적분했어요.',
      {
        'mode': 'cancel',
        'f': _spec(simplified),
        'a': a,
        'b': b,
        'correct': _num(correct),
      },
    );
  }

  /// (x−p)(x²+px+p²)=x³−p³ 꼴을 정리한 뒤 적분한다.
  static IntegralItem? _expCubicId(Random r) {
    final p0 = [1, 2][r.nextInt(2)];
    final sign = r.nextBool() ? 1 : -1; // 1: x³−p³, -1: x³+p³ with (x+p)
    final a = 0;
    final b = 1 + r.nextInt(3);
    late Poly f;
    late String left;
    late String right;
    if (sign == 1) {
      f = Poly([Rational(-p0 * p0 * p0), Rational(0), Rational(0), Rational(1)]);
      left = _lin('x', -p0);
      right = p0 == 1 ? 'x²+x+1' : 'x²+${p0}x+${p0 * p0}';
    } else {
      f = Poly([Rational(p0 * p0 * p0), Rational(0), Rational(0), Rational(1)]);
      left = _lin('x', p0);
      right = p0 == 1 ? 'x²−x+1' : 'x²−${p0}x+${p0 * p0}';
    }
    final correct = _def(f, a, b);
    if (!_plain(correct)) return null;
    final F = _integrate(f);
    final onlyCube = _def(Poly([Rational(0), Rational(0), Rational(0), Rational(1)]), a, b);
    final wrong = _uniqueRationals(correct, [
      onlyCube,
      -correct,
      F.evaluate(Rational(b)),
      Rational(b - a),
      Rational(p0 * p0 * p0 * (b - a)),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i05_expand_cancel',
      'cubic_id',
      '∫_{${_n(a)}}^{${_n(b)}} ($left)($right)dx의 값은?',
      [_num(correct), ...wrong.take(4).map(_num)],
      '($left)($right)=${IntegralGeneratorsP1.polyText(f)}이므로 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx=[${IntegralGeneratorsP1.polyText(F)}]_{${_n(a)}}^{${_n(b)}}=${_num(correct)}예요.  오답 분석 — ${_num(onlyCube)} : x³ 항만 적분했어요.',
      {'mode': 'cubic_id', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(correct)},
    );
  }

  /// ∫_0^k (2x−1)dx = I 꼴에서 양수 k를 고른다. 다른 근은 음수다.
  static IntegralItem? _letFindKPos(Random r) {
    final k = 2 + r.nextInt(3); // 2,3,4
    // F=x²−x, other root = 1−k < 0
    final I = k * k - k;
    final other = 1 - k;
    final options = [_n(k), _n(other), '0', '1', _n(k + 1)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i05_letter_bounds',
      'letter_k_pos',
      '∫_{0}^{k} (2x−1)dx=${_n(I)}을 만족시키는 양수 k의 값은?',
      options,
      '∫_{0}^{k} (2x−1)dx=[x²−x]_{0}^{k}=k²−k=${_n(I)}에서 (k−${_n(k)})(k−(${_n(other)}))=0이에요. k가 양수이므로 k=${_n(k)}예요.  오답 분석 — ${_n(other)} : 양수가 아니에요. / 0 : 대입하면 값이 0이에요. / 1 : k²−k=0이 되어 조건에 맞지 않아요.',
      {'mode': 'letter_k_pos', 'k': k, 'I': I, 'correct': _n(k)},
    );
  }

  /// k>p일 때 ∫_p^k (2x+1)dx=I인 k. 다른 근은 음수다.
  static IntegralItem? _letFindKGt(Random r) {
    final p0 = 1 + r.nextInt(2); // 1 or 2
    final k = p0 + 1 + r.nextInt(2); // p+1 or p+2
    final I = (k * k + k) - (p0 * p0 + p0);
    final other = -(k + 1);
    final options = [_n(k), _n(other), _n(p0), '0', _n(k + 1)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i05_letter_bounds',
      'letter_k_gt',
      'k>${_n(p0)}일 때 ∫_{${_n(p0)}}^{k} (2x+1)dx=${_n(I)}을 만족시키는 k의 값은?',
      options,
      '∫_{${_n(p0)}}^{k} (2x+1)dx=[x²+x]_{${_n(p0)}}^{k}=k²+k−${_n(p0 * p0 + p0)}=${_n(I)}에서 (k−${_n(k)})(k−(${_n(other)}))=0이에요. k>${_n(p0)}이므로 k=${_n(k)}예요.  오답 분석 — ${_n(other)} : 조건 k>${_n(p0)}을 만족하지 않아요. / ${_n(p0)} : 위끝과 아래끝이 같아서 값이 0이에요.',
      {'mode': 'letter_k_gt', 'p': p0, 'k': k, 'I': I, 'correct': _n(k)},
    );
  }

  /// ∫_0^b (m x² + a x)dx = val에서 계수 a를 구한다.
  static IntegralItem? _letFindAx(Random r) {
    final b = r.nextBool() ? 2 : 4;
    const m = 3;
    final a = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final known = (m * b * b * b) ~/ 3;
    final coeffA = (b * b) ~/ 2;
    final val = known + coeffA * a;
    if (val == 0) return null;
    final forgotKnown = val ~/ coeffA;
    final asIfA = val - known;
    final options = [_n(a), _n(forgotKnown), _n(asIfA), _n(a + 1), _n(-a)];
    if (options.toSet().length < 5 || options[0] == '0') return null;
    return _item(
      'i05_letter_bounds',
      'letter_ax',
      '∫_{0}^{${_n(b)}} (3x²+ax)dx=${_n(val)}일 때, 상수 a의 값은?',
      options,
      '∫_{0}^{${_n(b)}} (3x²+ax)dx=[x³+(a)/(2)x²]_{0}^{${_n(b)}}=${_n(known)}+${_n(coeffA)}a=${_n(val)}이므로 a=${_n(a)}예요.  오답 분석 — ${_n(forgotKnown)} : ${_n(known)}을 빼지 않고 풀었어요. / ${_n(asIfA)} : (a)/(2)x²의 계수를 빠뜨렸어요.',
      {
        'mode': 'letter_ax',
        'm': m,
        'b': b,
        'a': a,
        'val': val,
        'correct': _n(a),
      },
    );
  }

  /// f(x)=m x² + a, ∫_0^b f = val에서 상수 a를 구한다.
  static IntegralItem? _letFindConst(Random r) {
    final b = 2 + r.nextInt(2);
    final m = [1, 3][r.nextInt(2)];
    if ((m * b * b * b) % 3 != 0) return null;
    final a = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final known = (m * b * b * b) ~/ 3;
    final val = known + a * b;
    if (val == 0) return null;
    final forgotLen = val - known; // student used ∫a = a, so a=val-known which equals a*b, wrong if b!=1
    final forgotKnown = val ~/ b;
    final options = [_n(a), _n(forgotLen), _n(forgotKnown), _n(a + b), '0'];
    if (options.toSet().length < 5) return null;
    final fx = m == 1 ? 'x²+a' : '${m}x²+a';
    return _item(
      'i05_letter_bounds',
      'letter_const',
      'f(x)=$fx에 대하여 ∫_{0}^{${_n(b)}} f(x)dx=${_n(val)}일 때, 상수 a의 값은?',
      options,
      '∫_{0}^{${_n(b)}} ($fx)dx=[${m == 1 ? '(1)/(3)x³' : (m == 3 ? 'x³' : '($m)/(3)x³')}+ax]_{0}^{${_n(b)}}=${_n(known)}+${_n(b)}a=${_n(val)}이므로 a=${_n(a)}예요.  오답 분석 — ${_n(forgotLen)} : ∫ a dx를 a로 계산했어요 (구간의 길이 ${_n(b)}를 곱해야 해요). / ${_n(forgotKnown)} : ${_n(known)}을 빼지 않고 풀었어요.',
      {
        'mode': 'letter_const',
        'm': m,
        'b': b,
        'a': a,
        'val': val,
        'correct': _n(a),
      },
    );
  }

  static IntegralItem? _diffIntegral(Random r) {
    final modes = [_diffEval, _diffEquals, _diffFprime, _diffConst];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _ftcValues(Random r) {
    final modes = [_ftcIntFp, _ftcFindFb, _ftcChange];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _ftcConnect(Random r) {
    final modes = [_connSum, _connRecover, _connCoeff];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _linCombo(Random r) {
    final modes = [_linFg, _linFgConst, _linFPoly];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _intervalSplit(Random r) {
    final modes = [_splitRev, _splitCombo, _splitChain];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _combineIntervals(Random r) {
    final modes = [_combSame, _combSubtract, _combJoin];
    return modes[r.nextInt(modes.length)](r);
  }

  /// (d)/(dx)∫_a^x f(t)dt 의 x=b에서 도함수의 값.
  static IntegralItem? _diffEval(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(5) - 2;
    var b = r.nextInt(5) - 1;
    if (b == a) b += 2;
    final val = _defPoint(f, b);
    if (!_plain(val)) return null;
    final lead = f.coefficients.isEmpty
        ? Rational(0)
        : _defPoint(Poly([Rational(0), ...List.filled(f.coefficients.length - 1, Rational(0)), f.coefficients.last]), b);
    final atA = _defPoint(f, a);
    final deriv = _defPoint(_diff(f), b);
    final integ = _def(f, a, b);
    final wrong = _uniqueRationals(val, [lead, atA, deriv, integ, val + Rational(1), -val, val - Rational(2)]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_diff_integral',
      'diff_eval',
      '(d)/(dx)∫_{${_n(a)}}^{x} (${IntegralGeneratorsP1.polyText(f, v: 't')})dt의 x=${_n(b)}에서 도함수의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '(d)/(dx)∫_{${_n(a)}}^{x} (${IntegralGeneratorsP1.polyText(f, v: 't')})dt=${IntegralGeneratorsP1.polyText(f)}이므로 x=${_n(b)}를 넣으면 ${_num(val)}이에요.  오답 분석 — ${_num(lead)} : 최고차 항만 계산했어요. / ${_num(atA)} : 아래끝 ${_n(a)}를 넣었어요.',
      {'mode': 'diff_eval', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(val)},
    );
  }

  /// 미분한 식과 같은 것을 고른다.
  static IntegralItem? _diffEquals(Random r) {
    final f = _cleanPoly(r);
    if (f == null) return null;
    final a = r.nextInt(3);
    final fx = IntegralGeneratorsP1.polyText(f);
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    final F = _integrate(f);
    final big = IntegralGeneratorsP1.polyText(F);
    final fp = IntegralGeneratorsP1.polyText(_diff(f));
    final dropped = _dropConst(f);
    final options = [fx, dropped, big, fp, ft];
    if (options.toSet().length < 5) return null;
    return _item(
      'i06_diff_integral',
      'diff_equals',
      '(d)/(dx)∫_{${_n(a)}}^{x} ($ft)dt와 같은 것은?',
      options,
      '미적분학의 기본정리에 따라 (d)/(dx)∫_{${_n(a)}}^{x} f(t)dt=f(x)이므로 $fx예요.  오답 분석 — $dropped : 상수항을 빠뜨렸어요. / $big : f(x)를 적분한 식이에요. / $fp : f(x)를 한 번 더 미분한 식이에요. / $ft : 적분변수 t가 결과에 남으면 안 돼요.',
      {'mode': 'diff_equals', 'f': _spec(f), 'a': a, 'correct': fx},
    );
  }

  /// f(x)=∫_a^x f(t)dt일 때 f′(b).
  static IntegralItem? _diffFprime(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(4) - 1;
    var b = r.nextInt(5) - 1;
    if (b == a) b += 2;
    final val = _defPoint(f, b);
    if (!_plain(val)) return null;
    final atA = _defPoint(f, a);
    final integ = _def(f, a, b);
    final deriv = _defPoint(_diff(f), b);
    final wrong = _uniqueRationals(val, [atA, integ, deriv, val + Rational(1), -val, Rational(0)]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_diff_integral',
      'diff_fprime',
      'f(x)=∫_{${_n(a)}}^{x} (${IntegralGeneratorsP1.polyText(f, v: 't')})dt일 때, f′(${_n(b)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'f′(x)=${IntegralGeneratorsP1.polyText(f)}이므로 f′(${_n(b)})=${_num(val)}이에요.  오답 분석 — ${_num(integ)} : ∫_{${_n(a)}}^{${_n(b)}}의 값이에요 (미분하지 않았어요). / ${_num(deriv)} : 한 번 더 미분한 도함수의 값이에요.',
      {'mode': 'diff_fprime', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(val)},
    );
  }

  /// g(x)=mx²+∫_p^q f(t)dt 에서 g′(c). 정적분은 상수라 사라진다.
  static IntegralItem? _diffConst(Random r) {
    final m = 1 + r.nextInt(3);
    final c = 1 + r.nextInt(3);
    final p0 = r.nextInt(3);
    final q = p0 + 1 + r.nextInt(2);
    final f = Poly([
      Rational(r.nextInt(3) + 1),
      Rational((r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1)),
    ]);
    final I = _def(f, p0, q);
    if (!_plain(I)) return null;
    final val = Rational(2 * m * c);
    final gPrimePlusI = val + I;
    final justI = I;
    final mx2 = Rational(m * c * c);
    final wrong = _uniqueRationals(val, [gPrimePlusI, justI, mx2, val + Rational(1), Rational(2 * m), -val]);
    if (wrong.length < 4) return null;
    final mx = m == 1 ? 'x²' : '${m}x²';
    return _item(
      'i06_diff_integral',
      'diff_const',
      'g(x)=$mx+∫_{${_n(p0)}}^{${_n(q)}} (${IntegralGeneratorsP1.polyText(f, v: 't')})dt일 때, g′(${_n(c)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '위끝과 아래끝이 모두 숫자인 정적분은 상수 ${_num(I)}라서 미분하면 0이에요. g′(x)=${m == 1 ? '2x' : '${2 * m}x'}이므로 g′(${_n(c)})=${_num(val)}이에요.  오답 분석 — ${_num(justI)} : 정적분의 값이에요 (미분하지 않았어요). / ${_num(gPrimePlusI)} : 상수가 미분해도 남는다고 더했어요.',
      {
        'mode': 'diff_const',
        'm': m,
        'c': c,
        'p': p0,
        'q': q,
        'f': _spec(f),
        'correct': _num(val),
      },
    );
  }

  /// ∫_a^b f′(x)dx = f(b)−f(a)
  static IntegralItem? _ftcIntFp(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(4) - 1;
    var b = a + 1 + r.nextInt(3);
    final val = _defPoint(f, b) - _defPoint(f, a);
    if (!_plain(val)) return null;
    final swapped = -val;
    final fpB = _defPoint(_diff(f), b);
    final fB = _defPoint(f, b);
    final wrong = _uniqueRationals(val, [swapped, fpB, fB, val + Rational(1), _defPoint(f, a)]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_ftc_values',
      'ftc_int_fp',
      'f(x)=${IntegralGeneratorsP1.polyText(f)}일 때, ∫_{${_n(a)}}^{${_n(b)}} f′(x)dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '미적분학의 기본정리에 따라 ∫_{${_n(a)}}^{${_n(b)}} f′(x)dx=f(${_n(b)})−f(${_n(a)})=${_num(_defPoint(f, b))}−(${_num(_defPoint(f, a))})=${_num(val)}이에요.  오답 분석 — ${_num(swapped)} : f(${_n(a)})−f(${_n(b)})로 순서를 바꿨어요. / ${_num(fpB)} : f′(${_n(b)})예요 (적분하지 않았어요. 도함수의 값이에요).',
      {'mode': 'ftc_int_fp', 'f': _spec(f), 'a': a, 'b': b, 'correct': _num(val)},
    );
  }

  /// f′, f(a)가 주어질 때 f(b)
  static IntegralItem? _ftcFindFb(Random r) {
    final fp = _smallPoly(r);
    if (fp.coefficients.length > 3) return null;
    final a = r.nextInt(3);
    final b = a + 1 + r.nextInt(3);
    final fa = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final change = _def(fp, a, b);
    final val = Rational(fa) + change;
    if (!_plain(val) || !_plain(change)) return null;
    final fpB = _defPoint(fp, b);
    final wrong = _uniqueRationals(val, [change, fpB, Rational(fa), val + Rational(1), -val, val - Rational(fa)]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_ftc_values',
      'ftc_find_fb',
      '다항함수 f(x)에 대하여 f′(x)=${IntegralGeneratorsP1.polyText(fp)}, f(${_n(a)})=${_n(fa)}일 때, f(${_n(b)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'f(${_n(b)})=f(${_n(a)})+∫_{${_n(a)}}^{${_n(b)}} f′(x)dx=${_sum(_n(fa), change)}=${_num(val)}이에요.  오답 분석 — ${_num(change)} : 변화량만 구하고 시작값 f(${_n(a)})를 더하지 않았어요. / ${_num(fpB)} : f′(${_n(b)})예요 (도함수의 값이에요).',
      {
        'mode': 'ftc_find_fb',
        'fp': _spec(fp),
        'a': a,
        'b': b,
        'fa': fa,
        'correct': _num(val),
      },
    );
  }

  /// 변화량 ∫ f′ 만 묻는다 (시작값을 더하면 오답).
  static IntegralItem? _ftcChange(Random r) {
    final fp = _smallPoly(r);
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(2);
    final fa = r.nextInt(6) + 1;
    final change = _def(fp, a, b);
    if (!_plain(change)) return null;
    final fb = Rational(fa) + change;
    final fpB = _defPoint(fp, b);
    final wrong = _uniqueRationals(change, [fb, fpB, Rational(fa), change + Rational(1), -change]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_ftc_values',
      'ftc_change',
      '다항함수 f(x)에 대하여 f′(x)=${IntegralGeneratorsP1.polyText(fp)}, f(${_n(a)})=${_n(fa)}일 때, ∫_{${_n(a)}}^{${_n(b)}} f′(x)dx의 값은?',
      [_num(change), ...wrong.take(4).map(_num)],
      '∫_{${_n(a)}}^{${_n(b)}} f′(x)dx=f(${_n(b)})−f(${_n(a)})이므로 변화량 ${_num(change)}이에요.  오답 분석 — ${_num(fb)} : 시작값까지 더한 f(${_n(b)})예요. / ${_num(fpB)} : f′(${_n(b)})예요 (도함수의 값이에요).',
      {
        'mode': 'ftc_change',
        'fp': _spec(fp),
        'a': a,
        'b': b,
        'fa': fa,
        'correct': _num(change),
      },
    );
  }

  /// F(x)=∫_p^x g(t)dt일 때 F(p)+F′(q)
  static IntegralItem? _connSum(Random r) {
    final g = _smallPoly(r);
    final p0 = r.nextInt(3);
    var q = r.nextInt(5) - 1;
    if (q == p0) q += 2;
    final val = _defPoint(g, q);
    if (!_plain(val)) return null;
    final bigFQ = _def(g, p0, q);
    final wrong = _uniqueRationals(val, [bigFQ, val + bigFQ, Rational(0), _defPoint(g, p0), -val, val + Rational(1)]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_ftc_connect',
      'conn_sum',
      'F(x)=∫_{${_n(p0)}}^{x} (${IntegralGeneratorsP1.polyText(g, v: 't')})dt일 때, F(${_n(p0)})+F′(${_n(q)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'F(${_n(p0)})=0이고 F′(x)=${IntegralGeneratorsP1.polyText(g)}이므로 F′(${_n(q)})=${_num(val)}이에요. 합은 ${_num(val)}이에요.  오답 분석 — 0 : F(${_n(p0)})=0만 계산하고 F′(${_n(q)})를 빠뜨렸어요. / ${_num(bigFQ)} : F(${_n(q)})의 값이에요.',
      {'mode': 'conn_sum', 'g': _spec(g), 'p': p0, 'q': q, 'correct': _num(val)},
    );
  }

  /// ∫_a^x f(t)dt = P(x) (P(a)=0)일 때 f(c)=P′(c)
  static IntegralItem? _connRecover(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(3);
    var c = r.nextInt(5) - 1;
    if (c == a) c += 2;
    final F = _integrate(f);
    final bigFA = F.evaluate(Rational(a));
    // P(x)=F(x)-F(a)
    final pCoeffs = [
      for (var i = 0; i < F.coefficients.length; i++)
        i == 0 ? F.coefficients[i] - bigFA : F.coefficients[i],
    ];
    final P = Poly(pCoeffs);
    final val = _defPoint(f, c);
    if (!_plain(val)) return null;
    final pAtC = P.evaluate(Rational(c));
    if (!_plain(pAtC) && pAtC.denominator != 1 && pAtC.denominator != 2 && pAtC.denominator != 3 && pAtC.denominator != 4) {
      return null;
    }
    final wrong = _uniqueRationals(val, [pAtC, _defPoint(_diff(f), c), val + Rational(1), -val, Rational(0)]);
    if (wrong.length < 4) return null;
    return _item(
      'i06_ftc_connect',
      'conn_recover',
      '함수 f(x)가 ∫_{${_n(a)}}^{x} f(t)dt=${IntegralGeneratorsP1.polyText(P)}를 만족시킬 때, f(${_n(c)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '양변을 x로 미분하면 f(x)=${IntegralGeneratorsP1.polyText(f)}이므로 f(${_n(c)})=${_num(val)}이에요.  오답 분석 — ${_num(pAtC)} : x=${_n(c)}를 정적분의 식에 넣은 값이에요 (미분하지 않았어요).',
      {
        'mode': 'conn_recover',
        'f': _spec(f),
        'P': _spec(P),
        'a': a,
        'c': c,
        'correct': _num(val),
      },
    );
  }

  /// g(x)=∫_p^x (t²+a t)dt, g′(b)=k에서 a
  static IntegralItem? _connCoeff(Random r) {
    final p0 = r.nextInt(3);
    final b = p0 + 1 + r.nextInt(3);
    final a = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final k = b * b + a * b;
    if (k == 0) return null;
    final forgotDiv = (k - b * b); // a*b, student forgot /b so answers a*b
    final onlySq = b * b;
    final options = [_n(a), _n(forgotDiv), _n(onlySq), _n(k), _n(-a)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i06_ftc_connect',
      'conn_coeff',
      'g(x)=∫_{${_n(p0)}}^{x} (t²+at)dt에 대하여 g′(${_n(b)})=${_n(k)}일 때, 상수 a의 값은?',
      options,
      'g′(x)=x²+ax이므로 g′(${_n(b)})=${_n(b * b)}+${_n(b)}a=${_n(k)}이에요. 따라서 a=${_n(a)}예요.  오답 분석 — ${_n(forgotDiv)} : ${_n(b)}a의 계수를 빠뜨렸어요. / ${_n(onlySq)} : x² 항만 남겼어요. / ${_n(k)} : g′(${_n(b)})의 값이에요 (도함수의 값이에요).',
      {
        'mode': 'conn_coeff',
        'p': p0,
        'b': b,
        'a': a,
        'k': k,
        'correct': _n(a),
      },
    );
  }

  /// 같은 구간에서 mf−ng
  static IntegralItem? _linFg(Random r) {
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final intF = (r.nextInt(6) + 2) * (r.nextBool() ? 1 : -1);
    var intG = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    if (intG == intF) intG += 1;
    final m = 2 + r.nextInt(3);
    final n = 1 + r.nextInt(3);
    final val = m * intF - n * intG;
    if (val == 0) return null;
    final plus = m * intF + n * intG;
    final noM = intF - n * intG;
    final noN = m * intF - intG;
    final options = [_n(val), _n(plus), _n(noM), _n(noN), _n(m * intF)];
    if (options.toSet().length < 5) return null;
    final body = n == 1 ? '${m}f(x)−g(x)' : '${m}f(x)−${n}g(x)';
    return _item(
      'i07_lin_combo',
      'lin_fg',
      '∫_{${_n(a)}}^{${_n(b)}} f(x)dx=${_n(intF)}, ∫_{${_n(a)}}^{${_n(b)}} g(x)dx=${_n(intG)}일 때, ∫_{${_n(a)}}^{${_n(b)}} ($body)dx의 값은?',
      options,
      '$m∫_{${_n(a)}}^{${_n(b)}} f(x)dx−${n == 1 ? '' : n}∫_{${_n(a)}}^{${_n(b)}} g(x)dx=${_n(m)}×${_n(intF)}−${n == 1 ? '' : '${_n(n)}×'}${_n(intG)}=${_n(val)}이에요.  오답 분석 — ${_n(plus)} : g(x)를 더했어요.',
      {
        'mode': 'lin_fg',
        'a': a,
        'b': b,
        'If': intF,
        'Ig': intG,
        'm': m,
        'n': n,
        'correct': _n(val),
      },
    );
  }

  /// mf−ng+c (상수항은 구간 길이)
  static IntegralItem? _linFgConst(Random r) {
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final len = b - a;
    final intF = r.nextInt(7) + 2;
    var intG = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final m = 2 + r.nextInt(2);
    final n = 1 + r.nextInt(2);
    final c = 1 + r.nextInt(3);
    if (intG == intF) intG += 1;
    final val = m * intF - n * intG + c * len;
    if (val == 0) return null;
    final forgotC = m * intF - n * intG;
    final cAsOne = forgotC + c;
    final plus = m * intF + n * intG + c * len;
    final options = [_n(val), _n(forgotC), _n(cAsOne), _n(plus), _n(val + len)];
    if (options.toSet().length < 5) return null;
    final mid = n == 1 ? '−g(x)' : '−${n}g(x)';
    final body = '${m}f(x)$mid+$c';
    return _item(
      'i07_lin_combo',
      'lin_fg_const',
      '∫_{${_n(a)}}^{${_n(b)}} f(x)dx=${_n(intF)}, ∫_{${_n(a)}}^{${_n(b)}} g(x)dx=${_n(intG)}일 때, ∫_{${_n(a)}}^{${_n(b)}} ($body)dx의 값은?',
      options,
      '$m×${_n(intF)}−${n == 1 ? '' : '${_n(n)}×'}${_n(intG)}+∫_{${_n(a)}}^{${_n(b)}} $c dx=${_n(forgotC)}+${_n(c * len)}=${_n(val)}이에요.  오답 분석 — ${_n(forgotC)} : 상수 $c 의 정적분을 빠뜨렸어요. / ${_n(cAsOne)} : 상수 $c 의 정적분을 $c 로 계산했어요 (구간의 길이 ${_n(len)}을 곱해야 해요).',
      {
        'mode': 'lin_fg_const',
        'a': a,
        'b': b,
        'If': intF,
        'Ig': intG,
        'm': m,
        'n': n,
        'c': c,
        'correct': _n(val),
      },
    );
  }

  /// ∫(f + k x^p)
  static IntegralItem? _linFPoly(Random r) {
    final a = 0;
    final b = 2 + r.nextInt(2); // 2 or 3
    final intF = r.nextInt(6) + 2;
    final k = [1, 2, 3][r.nextInt(3)];
    final pwr = r.nextBool() ? 1 : 2; // x or x²
    final extra = pwr == 1 ? Rational(k * (b * b - a * a), 2) : Rational(k * (b * b * b - a * a * a), 3);
    if (!_plain(extra)) return null;
    final val = Rational(intF) + extra;
    if (!_plain(val)) return null;
    final forgot = Rational(intF);
    final asFx = extra; // only the poly
    final wrongMul = Rational(intF) + Rational(k * (b - a));
    final wrong = _uniqueRationals(val, [forgot, asFx, wrongMul, val + Rational(1), val - Rational(1)]);
    if (wrong.length < 4) return null;
    final term = pwr == 1 ? (k == 1 ? 'x' : '${k}x') : (k == 1 ? 'x²' : '${k}x²');
    final anti = pwr == 1
        ? (k == 1 ? '(1)/(2)x²' : k == 2 ? 'x²' : '($k)/(2)x²')
        : (k == 1 ? '(1)/(3)x³' : k == 3 ? 'x³' : '($k)/(3)x³');
    return _item(
      'i07_lin_combo',
      'lin_f_poly',
      '∫_{${_n(a)}}^{${_n(b)}} f(x)dx=${_n(intF)}일 때, ∫_{${_n(a)}}^{${_n(b)}} (f(x)+$term)dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '∫_{${_n(a)}}^{${_n(b)}} f(x)dx+∫_{${_n(a)}}^{${_n(b)}} $term dx=${_n(intF)}+[$anti]_{${_n(a)}}^{${_n(b)}}=${_n(intF)}+${_num(extra)}=${_num(val)}이에요.  오답 분석 — ${_num(forgot)} : $term 항의 정적분을 빠뜨렸어요.',
      {
        'mode': 'lin_f_poly',
        'a': a,
        'b': b,
        'If': intF,
        'k': k,
        'pwr': pwr,
        'correct': _num(val),
      },
    );
  }

  /// 구간을 나눈 뒤 방향을 바꾼다.
  static IntegralItem? _splitRev(Random r) {
    final a = r.nextInt(3);
    final mid = a + 1 + r.nextInt(2);
    final b = mid + 1 + r.nextInt(3);
    final intAC = (r.nextInt(7) + 3) * (r.nextBool() ? 1 : -1);
    var intAMid = r.nextInt(5) + 1;
    if (intAMid == intAC) intAMid += 1;
    final intCB = intAC - intAMid;
    final val = -intCB;
    if (val == 0) return null;
    final options = [_n(val), _n(intCB), _n(-intAC), _n(-intAMid), _n(intAC)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i07_interval_split',
      'split_rev',
      '∫_{${_n(a)}}^{${_n(mid)}} f(x)dx=${_n(intAMid)}, ∫_{${_n(a)}}^{${_n(b)}} f(x)dx=${_n(intAC)}일 때, ∫_{${_n(b)}}^{${_n(mid)}} f(t)dt의 값은?',
      options,
      '∫_{${_n(mid)}}^{${_n(b)}} f(x)dx=${_n(intAC)}−${_n(intAMid)}=${_n(intCB)}이고, 끝을 바꾸면 ∫_{${_n(b)}}^{${_n(mid)}} f(t)dt=${_n(val)}예요.  오답 분석 — ${_n(intCB)} : 위끝과 아래끝을 바꾸면 부호가 반대가 된다는 것을 놓쳤어요.',
      {
        'mode': 'split_rev',
        'a': a,
        'mid': mid,
        'b': b,
        'Iab': intAMid,
        'Iac': intAC,
        'correct': _n(val),
      },
    );
  }

  /// ∫_mid^b (m f + c)
  static IntegralItem? _splitCombo(Random r) {
    final a = 0;
    final mid = 1 + r.nextInt(3);
    final b = mid + 2 + r.nextInt(3);
    final intAMid = r.nextInt(6) + 2;
    final intAC = intAMid + 1 + r.nextInt(6); // a to b in names: I a->mid and I a->b
    // Let Iamid = intAMid (confusing). Use intAM, intAEnd
    final intAM = intAMid;
    final intAEnd = intAC;
    final intMB = intAEnd - intAM;
    final m = 2 + r.nextInt(2);
    final c = r.nextBool() ? 1 : -1;
    final len = b - mid;
    final val = m * intMB + c * len;
    if (val == 0) return null;
    final forgotC = m * intMB;
    final cAsOne = forgotC + c;
    final usedWhole = m * intAEnd + c * (b - a);
    final options = [_n(val), _n(forgotC), _n(cAsOne), _n(usedWhole), _n(-val)];
    if (options.toSet().length < 5) return null;
    final body = c == 1 ? '${m}f(x)+1' : '${m}f(x)−1';
    return _item(
      'i07_interval_split',
      'split_combo',
      '∫_{${_n(a)}}^{${_n(mid)}} f(x)dx=${_n(intAM)}, ∫_{${_n(a)}}^{${_n(b)}} f(x)dx=${_n(intAEnd)}일 때, ∫_{${_n(mid)}}^{${_n(b)}} ($body)dx의 값은?',
      options,
      '∫_{${_n(mid)}}^{${_n(b)}} f(x)dx=${_n(intAEnd)}−${_n(intAM)}=${_n(intMB)}이고 ∫_{${_n(mid)}}^{${_n(b)}} 1 dx=${_n(len)}이므로 $m×${_n(intMB)}${c == 1 ? '+' : '−'}${_n(len)}=${_n(val)}이에요.  오답 분석 — ${_n(forgotC)} : 상수 항의 정적분을 빠뜨렸어요. / ${_n(cAsOne)} : 상수의 정적분에 구간의 길이를 곱하지 않았어요.',
      {
        'mode': 'split_combo',
        'a': a,
        'mid': mid,
        'b': b,
        'I0m': intAM,
        'I0b': intAEnd,
        'm': m,
        'c': c,
        'correct': _n(val),
      },
    );
  }

  /// 세 구간을 이은 뒤 +1
  static IntegralItem? _splitChain(Random r) {
    final xs = [0, 1 + r.nextInt(2), 3 + r.nextInt(2), 5 + r.nextInt(3)];
    // 0 = a, 1=p, 2=q, 3=b
    final int1 = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final int2 = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final int3 = (r.nextInt(5) + 1) * (r.nextBool() ? 1 : -1);
    final intF = int1 + int2 + int3;
    final len = xs[3] - xs[0];
    final val = intF + len;
    if (val == 0) return null;
    final options = [_n(val), _n(intF), _n(intF + 1), _n(int1 + int3 + len), _n(val + 1)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i07_interval_split',
      'split_chain',
      '∫_{${_n(xs[0])}}^{${_n(xs[1])}} f(x)dx=${_n(int1)}, ∫_{${_n(xs[1])}}^{${_n(xs[2])}} f(x)dx=${_n(int2)}, ∫_{${_n(xs[2])}}^{${_n(xs[3])}} f(x)dx=${_n(int3)}일 때, ∫_{${_n(xs[0])}}^{${_n(xs[3])}} (f(x)+1)dx의 값은?',
      options,
      '∫_{${_n(xs[0])}}^{${_n(xs[3])}} f(x)dx=${_n(int1)}+(${_n(int2)})+(${_n(int3)})=${_n(intF)}이고 ∫_{${_n(xs[0])}}^{${_n(xs[3])}} 1 dx=${_n(len)}이므로 ${_n(intF)}+${_n(len)}=${_n(val)}이에요.  오답 분석 — ${_n(intF)} : 상수 1의 정적분을 빠뜨렸어요. / ${_n(intF + 1)} : 상수 1의 정적분을 1로 계산했어요.',
      {
        'mode': 'split_chain',
        'xs': xs,
        'I1': int1,
        'I2': int2,
        'I3': int3,
        'correct': _n(val),
      },
    );
  }

  /// 같은 구간 두 식을 합친다.
  static IntegralItem? _combSame(Random r) {
    final a = r.nextInt(2);
    final b = a + 2 + r.nextInt(2);
    // (p x² + q x) + (−p x² + r x) = (q+r)x
    final p = 1 + r.nextInt(3);
    final q = 1 + r.nextInt(4);
    final s = (r.nextInt(4) + 1) * (r.nextBool() ? 1 : -1); // second x coeff
    final f1 = Poly([Rational(0), Rational(q), Rational(p)]);
    final f2 = Poly([Rational(0), Rational(s), Rational(-p)]);
    final sum = Poly([Rational(0), Rational(q + s)]);
    if (q + s == 0) return null;
    final val = _def(sum, a, b);
    if (!_plain(val)) return null;
    final only1 = _def(f1, a, b);
    final only2 = _def(f2, a, b);
    final noCancel = _def(Poly([Rational(0), Rational(q + s), Rational(p)]), a, b);
    final wrong = _uniqueRationals(val, [only1, only2, noCancel, val + Rational(1), Rational((q + s) * (b - a))]);
    if (wrong.length < 4) return null;
    return _item(
      'i07_combine_intervals',
      'comb_same',
      '∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f1)})dx+∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f2)})dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '구간이 같으므로 합치면 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(sum)})dx=${_num(val)}이에요.  오답 분석 — ${_num(only1)} : 앞의 정적분만 계산했어요.',
      {
        'mode': 'comb_same',
        'f1': _spec(f1),
        'f2': _spec(f2),
        'a': a,
        'b': b,
        'correct': _num(val),
      },
    );
  }

  /// ∫_a^b p − ∫_c^b p = ∫_a^c p
  static IntegralItem? _combSubtract(Random r) {
    final a = 0;
    final c = 1 + r.nextInt(2); // 1 or 2
    final b = c + 1 + r.nextInt(2);
    final k = [1, 2, 3][r.nextInt(3)];
    // k x², integral k/3 x³ — need divisible
    if ((k * c * c * c) % 3 != 0) return null;
    final f = Poly([Rational(0), Rational(0), Rational(k)]);
    final val = _def(f, a, c);
    if (!_plain(val)) return null;
    final whole = _def(f, a, b);
    final tail = _def(f, c, b);
    final wrong = _uniqueRationals(val, [whole, tail, val + tail, Rational(k * c * c), val + Rational(1)]);
    if (wrong.length < 4) return null;
    final fx = k == 1 ? 'x²' : '${k}x²';
    return _item(
      'i07_combine_intervals',
      'comb_subtract',
      '∫_{${_n(a)}}^{${_n(b)}} $fx dx−∫_{${_n(c)}}^{${_n(b)}} $fx dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '∫−∫=∫이므로 ∫_{${_n(a)}}^{${_n(c)}} $fx dx=${_num(val)}이에요.  오답 분석 — ${_num(tail)} : 빼는 구간의 값이에요. / ${_num(whole)} : 뒤의 정적분을 빼지 않았어요.',
      {
        'mode': 'comb_subtract',
        'k': k,
        'a': a,
        'c': c,
        'b': b,
        'correct': _num(val),
      },
    );
  }

  /// 이어진 구간을 합친다.
  static IntegralItem? _combJoin(Random r) {
    final a = r.nextBool() ? -1 : 0;
    final mid = a + 2 + r.nextInt(2);
    final b = mid + 1 + r.nextInt(2);
    final p = r.nextInt(3) + 1; // coeff of x
    final q = r.nextInt(5) - 2; // const
    final f = Poly([Rational(q), Rational(p)]);
    final val = _def(f, a, b);
    if (!_plain(val)) return null;
    final left = _def(f, a, mid);
    final right = _def(f, mid, b);
    if (!_plain(left) || !_plain(right)) return null;
    final wrong = _uniqueRationals(val, [left, right, val + Rational(1), -val, left - right]);
    if (wrong.length < 4) return null;
    return _item(
      'i07_combine_intervals',
      'comb_join',
      '∫_{${_n(a)}}^{${_n(mid)}} (${IntegralGeneratorsP1.polyText(f)})dx+∫_{${_n(mid)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '구간이 이어지므로 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx=${_num(val)}이에요.  오답 분석 — ${_num(left)} : 앞의 정적분만 계산했어요. / ${_num(right)} : 뒤의 정적분만 계산했어요.',
      {
        'mode': 'comb_join',
        'f': _spec(f),
        'a': a,
        'mid': mid,
        'b': b,
        'correct': _num(val),
      },
    );
  }


  static IntegralItem? _defValues(Random r) {
    final modes = [_defFb, _defFp, _defSum, _defCoeff];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _recoverF(Random r) {
    final modes = [_recFc, _recFa, _recFaPlus];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _reversed(Random r) {
    final modes = [_revEval, _revGp, _revSum];
    return modes[r.nextInt(modes.length)](r);
  }

  static String _minusHiLo(Rational hi, Rational lo) {
    if (lo.numerator == 0) return _num(hi);
    return _sum(_num(hi), -lo);
  }

  /// F(x)=∫_a^x f(t)dt일 때 F(b)
  static IntegralItem? _defFb(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(4) - 1;
    var b = a + 1 + r.nextInt(3);
    if (b == a) b = a + 2;
    final val = _def(f, a, b);
    if (!_plain(val)) return null;
    final big = _integrate(f);
    final atLower = big.evaluate(Rational(a));
    final atUpper = big.evaluate(Rational(b));
    final fp = _defPoint(f, b);
    final onlyUpper = atUpper;
    final wrong = _uniqueRationals(val, [
      fp,
      onlyUpper,
      atLower,
      Rational(0),
      -val,
      val + Rational(1),
      _defPoint(Poly([if (f.coefficients.length > 1) ...f.coefficients.skip(1) else Rational(0)]), b),
    ]);
    if (wrong.length < 4) return null;
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    return _item(
      'i08_def_values',
      'def_Fb',
      'F(x)=∫_{${_n(a)}}^{x} ($ft)dt일 때, F(${_n(b)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'F(${_n(b)})=∫_{${_n(a)}}^{${_n(b)}} ($ft)dt=[${IntegralGeneratorsP1.polyText(big, v: 't')}]_{${_n(a)}}^{${_n(b)}}=${_minusHiLo(atUpper, atLower)}=${_num(val)}이에요.  오답 분석 — ${_num(fp)} : F′(${_n(b)})이에요 (적분하지 않았어요).',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// F(x)=∫_a^x f(t)dt일 때 F′(b)
  static IntegralItem? _defFp(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(4) - 1;
    var b = a + 1 + r.nextInt(3);
    final val = _defPoint(f, b);
    if (!_plain(val)) return null;
    final integ = _def(f, a, b);
    final atA = _defPoint(f, a);
    final lead = f.coefficients.isEmpty
        ? Rational(0)
        : _defPoint(
            Poly([
              Rational(0),
              ...List.filled(f.coefficients.length - 1, Rational(0)),
              f.coefficients.last,
            ]),
            b,
          );
    final wrong = _uniqueRationals(val, [
      integ,
      atA,
      lead,
      Rational(0),
      -val,
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i08_def_values',
      'def_Fp',
      'F(x)=∫_{${_n(a)}}^{x} ($ft)dt일 때, F′(${_n(b)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'F′(x)=$fx이므로 F′(${_n(b)})=${_num(val)}이에요.  오답 분석 — ${_num(integ)} : F(${_n(b)})의 값이에요 (적분한 값이에요). / ${_num(lead)} : 최고차 항만 계산했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// F(a)+F′(b) = F′(b)
  static IntegralItem? _defSum(Random r) {
    final f = _smallPoly(r);
    final a = r.nextInt(4) - 1;
    var b = a + 1 + r.nextInt(3);
    if (b == a) b = a + 2;
    final val = _defPoint(f, b);
    if (!_plain(val)) return null;
    final integ = _def(f, a, b);
    final atA = _defPoint(f, a);
    final wrong = _uniqueRationals(val, [
      Rational(0),
      integ,
      atA,
      val + integ,
      -val,
      val + Rational(1),
      _defPoint(f, a) + val,
    ]);
    if (wrong.length < 4) return null;
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    final fx = IntegralGeneratorsP1.polyText(f);
    final stem = r.nextBool()
        ? 'F(x)=∫_{${_n(a)}}^{x} ($ft)dt일 때, F(${_n(a)})+F′(${_n(b)})의 값은?'
        : 'F(x)=∫_{${_n(a)}}^{x} ($ft)dt일 때, F′(${_n(b)})+F(${_n(a)})의 값은?';
    return _item(
      'i08_def_values',
      'def_sum',
      stem,
      [_num(val), ...wrong.take(4).map(_num)],
      'F(${_n(a)})=0이고 F′(x)=$fx이므로 F′(${_n(b)})=${_num(val)}이에요. 합은 ${_num(val)}이에요.  오답 분석 — 0 : F(${_n(a)})=0만 계산하고 F′(${_n(b)})를 빠뜨렸어요. / ${_num(atA)} : F(${_n(a)}) 대신 f(${_n(a)})를 더했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// F(x)=∫_a^x (m t² + k t)dt, F(b)=N에서 k
  static IntegralItem? _defCoeff(Random r) {
    final a = r.nextInt(3);
    final b = a + 2;
    final m = r.nextBool() ? 1 : 3;
    final k = (r.nextInt(4) + 1) * (r.nextBool() ? 1 : -1);
    final f = Poly([Rational(0), Rational(k), Rational(m)]);
    final fb = _def(f, a, b);
    if (!_plain(fb)) return null;
    final distractors = <int>{k + 1, k - 1, -k, 0, 2 * k, fb.numerator};
    distractors.remove(k);
    if (distractors.length < 4) return null;
    final options = [_n(k), ...distractors.take(4).map(_n)];
    if (options.toSet().length < 5) return null;
    final body = m == 1 ? 't²+kt' : '${m}t²+kt';
    final anti = m == 1 ? '(1)/(3)t³+(k)/(2)t²' : 't³+(k)/(2)t²';
    return _item(
      'i08_def_values',
      'def_coeff',
      'F(x)=∫_{${_n(a)}}^{x} ($body)dt에 대하여 F(${_n(b)})=${_num(fb)}일 때, 상수 k의 값은?',
      options,
      'F(${_n(b)})=∫_{${_n(a)}}^{${_n(b)}} ($body)dt=[$anti]_{${_n(a)}}^{${_n(b)}}=${_num(fb)}이므로 k=${_n(k)}예요.',
      {'a': a, 'b': b, 'm': m, 'Fb': fb.numerator, 'k': k},
    );
  }

  static Poly? _gVanishAt(int a, Random r) {
    if (r.nextBool()) {
      var s = a + (1 + r.nextInt(3)) * (r.nextBool() ? 1 : -1);
      if (s == a) s = a + 2;
      return Poly([Rational(a * s), Rational(-(a + s)), Rational(1)]);
    }
    final p = r.nextInt(5) - 2;
    final q = (r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1);
    return Poly([
      Rational(-a * q),
      Rational(q - a * p),
      Rational(p - a),
      Rational(1),
    ]);
  }

  /// ∫_a^x f = g, g(a)=0, f(c)=g′(c)
  static IntegralItem? _recFc(Random r) {
    final a = r.nextInt(3);
    final g = _gVanishAt(a, r);
    if (g == null) return null;
    var c = a + 1 + r.nextInt(3);
    if (c == a) c = a + 2;
    final f = _diff(g);
    final val = _defPoint(f, c);
    if (!_plain(val)) return null;
    final gAtC = g.evaluate(Rational(c));
    final wrong = _uniqueRationals(val, [
      gAtC,
      _defPoint(f, a),
      Rational(0),
      -val,
      val + Rational(1),
      _defPoint(_diff(f), c),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i08_recover_f',
      'rec_fc',
      '함수 f(x)가 ∫_{${_n(a)}}^{x} f(t)dt=${IntegralGeneratorsP1.polyText(g)}를 만족시킬 때, f(${_n(c)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '양변을 x로 미분하면 f(x)=${IntegralGeneratorsP1.polyText(f)}이므로 f(${_n(c)})=${_num(val)}이에요.  오답 분석 — ${_num(gAtC)} : x=${_n(c)}를 정적분의 식에 넣은 값이에요 (미분하지 않았어요).',
      {'g': _spec(g), 'x': c, 'a': a, 'f': _spec(f)},
    );
  }

  /// 아래끝에서 f(a)=g′(a). 학생은 g(a)=0을 f(a)=0으로 착각하기 쉽다.
  static IntegralItem? _recFa(Random r) {
    final a = r.nextInt(3);
    final g = _gVanishAt(a, r);
    if (g == null) return null;
    final f = _diff(g);
    final val = _defPoint(f, a);
    if (!_plain(val)) return null;
    var c = a + 2;
    final gAtA = g.evaluate(Rational(a)); // 0
    final fAtC = _defPoint(f, c);
    final wrong = _uniqueRationals(val, [
      Rational(0),
      gAtA,
      fAtC,
      -val,
      val + Rational(1),
      _defPoint(_diff(f), a),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i08_recover_f',
      'rec_fa',
      '함수 f(x)가 ∫_{${_n(a)}}^{x} f(t)dt=${IntegralGeneratorsP1.polyText(g)}를 만족시킬 때, f(${_n(a)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '양변을 x로 미분하면 f(x)=${IntegralGeneratorsP1.polyText(f)}이므로 f(${_n(a)})=${_num(val)}이에요.  오답 분석 — 0 : 아래끝에서 정적분이 0인 것을 f(${_n(a)})=0으로 착각했어요.',
      {'g': _spec(g), 'x': a, 'a': a, 'f': _spec(f)},
    );
  }

  /// 두 근 p,q와 조건으로 a를 정한 뒤 f(c)+a
  static IntegralItem? _recFaPlus(Random r) {
    var p = r.nextInt(5) - 1; // -1..3
    var q = p + 2 + r.nextInt(3);
    final useSmaller = r.nextBool();
    final a = useSmaller ? p : q;
    final other = useSmaller ? q : p;
    final bound = useSmaller ? q : p;
    final cond = useSmaller ? 'a<${_n(bound)}' : 'a>${_n(bound)}';
    var c = (p + q) + (r.nextBool() ? 0 : 1);
    if (c == a) c = a + 2;
    final g = Poly([Rational(p * q), Rational(-(p + q)), Rational(1)]);
    final f = _diff(g);
    final fc = _defPoint(f, c);
    final val = fc + Rational(a);
    if (!_plain(val) || !_plain(fc)) return null;
    final gAtC = g.evaluate(Rational(c));
    final wrong = _uniqueRationals(val, [
      fc,
      Rational(a),
      fc + Rational(other),
      gAtC + Rational(a),
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i08_recover_f',
      'rec_fa_plus',
      '함수 f(x)와 $cond인 상수 a가 ∫_{a}^{x} f(t)dt=${_quadFromRoots(p, q)}를 만족시킬 때, f(${_n(c)})+a의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '아래끝을 넣으면 0이 되므로 오른쪽 식의 근 ${_n(p)}, ${_n(q)} 가운데 $cond인 값은 a=${_n(a)}이에요. 양변을 미분하면 f(x)=${IntegralGeneratorsP1.polyText(f)}이므로 f(${_n(c)})=${_num(fc)}이에요. 따라서 f(${_n(c)})+a=${_num(val)}이에요.  오답 분석 — ${_num(fc)} : f(${_n(c)})만 구했어요. / ${_n(a)} : a만 구했어요. / ${_num(fc + Rational(other))} : 다른 근 a=${_n(other)}을 썼어요.',
      {'g': _spec(g), 'c': c, 'a': a, 'p': p, 'q': q},
    );
  }

  /// (d)/(dx)∫_x^p f(t)dt 의 x=b에서 도함수의 값 = −f(b)
  static IntegralItem? _revEval(Random r) {
    final f = _smallPoly(r);
    final p0 = 1 + r.nextInt(4);
    var b = r.nextInt(5) - 1;
    if (b == p0) b = p0 - 2;
    final val = -_defPoint(f, b);
    if (!_plain(val)) return null;
    final fb = _defPoint(f, b);
    final fp = _defPoint(f, p0);
    final integ = _def(f, b, p0);
    final wrong = _uniqueRationals(val, [
      fb,
      fp,
      -fp,
      integ,
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i08_reversed',
      'rev_eval',
      '(d)/(dx)∫_{x}^{${_n(p0)}} ($ft)dt의 x=${_n(b)}에서 도함수의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '∫_{x}^{${_n(p0)}} ($ft)dt=−∫_{${_n(p0)}}^{x} ($ft)dt이므로 미분하면 −($fx)이에요. x=${_n(b)}를 넣으면 ${_num(val)}예요.  오답 분석 — ${_num(fb)} : 부호를 틀렸어요. / ${_num(fp)} : 위끝 ${_n(p0)}을 넣은 값이에요.',
      {'f': _spec(f), 'p': p0, 'b': b},
    );
  }

  /// G(x)=∫_x^p f, G′(b)=−f(b)
  static IntegralItem? _revGp(Random r) {
    final f = _smallPoly(r);
    final p0 = 1 + r.nextInt(4);
    var b = r.nextInt(5) - 1;
    if (b == p0) b += 2;
    final val = -_defPoint(f, b);
    if (!_plain(val)) return null;
    final fb = _defPoint(f, b);
    final fp = _defPoint(f, p0);
    final integ = _def(f, b, p0);
    final wrong = _uniqueRationals(val, [
      fb,
      fp,
      -fp,
      integ,
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i08_reversed',
      'rev_Gp',
      'G(x)=∫_{x}^{${_n(p0)}} ($ft)dt일 때, G′(${_n(b)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'G(x)=−∫_{${_n(p0)}}^{x} ($ft)dt이므로 G′(x)=−($fx)예요. 따라서 G′(${_n(b)})=${_num(val)}이에요.  오답 분석 — ${_num(fb)} : 부호를 틀렸어요. / ${_num(fp)} : 위끝 ${_n(p0)}을 넣은 값이에요.',
      {'f': _spec(f), 'p': p0, 'b': b},
    );
  }

  /// G(c)+G′(d) = ∫_c^p f + (−f(d))
  static IntegralItem? _revSum(Random r) {
    final f = _smallPoly(r);
    final p0 = 1 + r.nextInt(4);
    var c = r.nextInt(4) - 1;
    var d = r.nextInt(5) - 1;
    if (c == p0) c = 0;
    if (d == p0) d = p0 - 2;
    final gAtC = _def(f, c, p0);
    final gd = -_defPoint(f, d);
    final val = gAtC + gd;
    if (!_plain(val)) return null;
    final wrong = _uniqueRationals(val, [
      gd,
      gAtC,
      gAtC - gd,
      -_defPoint(f, d) + _defPoint(f, c),
      Rational(0),
      -val,
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    final ft = IntegralGeneratorsP1.polyText(f, v: 't');
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i08_reversed',
      'rev_sum',
      'G(x)=∫_{x}^{${_n(p0)}} ($ft)dt일 때, G(${_n(c)})+G′(${_n(d)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'G(${_n(c)})=∫_{${_n(c)}}^{${_n(p0)}} ($ft)dt=${_num(gAtC)}이고 G′(x)=−($fx)이므로 G′(${_n(d)})=${_num(gd)}이에요. 합은 ${_num(val)}이에요.  오답 분석 — ${_num(gd)} : G′(${_n(d)})만 계산했어요. / ${_num(gAtC)} : G(${_n(c)})만 계산했어요.',
      {'f': _spec(f), 'p': p0, 'c': c, 'd': d},
    );
  }



  static IntegralItem? _oneSide(Random r) {
    final modes = [_oneAbove, _oneBelow, _oneEven];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _crossAxis(Random r) {
    final modes = [_crossTwo, _crossInside, _crossThree];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _enclosed(Random r) {
    final modes = [_encQuad, _encCubic, _encCoeff];
    return modes[r.nextInt(modes.length)](r);
  }

  static List<int> _interiorRoots(Poly f, int a, int b) {
    final lo = min(a, b);
    final hi = max(a, b);
    return [
      for (var x = lo + 1; x < hi; x++)
        if (_defPoint(f, x).numerator == 0) x,
    ];
  }

  static Rational _absArea(Poly f, int a, int b) {
    final xs = <int>[a, ..._interiorRoots(f, a, b), b];
    var s = Rational(0);
    for (var i = 0; i < xs.length - 1; i++) {
      final piece = _def(f, xs[i], xs[i + 1]);
      s += piece.numerator < 0 ? -piece : piece;
    }
    return s;
  }

  /// 구간에서 부호가 일정한 넓이.
  static IntegralItem? _oneAbove(Random r) {
    final a = r.nextInt(4);
    final b = a + 1 + r.nextInt(3);
    final p = 3 * (1 + r.nextInt(3));
    final q = 1 + r.nextInt(6);
    final f = Poly([Rational(q), Rational(0), Rational(p)]); // p x² + q > 0
    final val = _absArea(f, a, b);
    if (!_plain(val)) return null;
    final raw = _def(f, a, b);
    final onlyLead = _def(Poly([Rational(0), Rational(0), Rational(p)]), a, b);
    final onlyConst = _def(Poly([Rational(q)]), a, b);
    final upperOnly = _integrate(f).evaluate(Rational(b));
    final wrong = _uniqueRationals(val, [
      raw,
      onlyLead,
      onlyConst,
      upperOnly,
      -val,
      val + Rational(1),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_one_side',
      'one_above',
      '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '구간에서 $fx>0이므로 넓이는 ∫_{${_n(a)}}^{${_n(b)}} ($fx)dx=${_num(val)}이에요.  오답 분석 — ${_num(onlyLead)} : 최고차 항만 계산했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  static IntegralItem? _oneBelow(Random r) {
    final a = r.nextInt(3);
    final b = a + 1 + r.nextInt(3);
    final p = 3 * (1 + r.nextInt(3));
    final k = p * b * b + 1 + r.nextInt(5); // p x² - k < 0 on [a,b] if k > p b²
    final f = Poly([Rational(-k), Rational(0), Rational(p)]);
    if (_defPoint(f, a).numerator > 0 || _defPoint(f, b).numerator > 0) return null;
    final val = _absArea(f, a, b);
    if (!_plain(val)) return null;
    final raw = _def(f, a, b);
    final wrong = _uniqueRationals(val, [
      raw,
      -raw,
      _def(Poly([Rational(0), Rational(0), Rational(p)]), a, b),
      val + Rational(1),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_one_side',
      'one_below',
      '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '구간에서 $fx<0이므로 넓이는 −∫_{${_n(a)}}^{${_n(b)}} ($fx)dx=${_num(val)}이에요.  오답 분석 — ${_num(raw)} : 부호를 바꾸지 않았어요 (넓이는 음수일 수 없어요).',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  static IntegralItem? _oneEven(Random r) {
    final b = 1 + r.nextInt(3);
    final a = -b;
    final p = 3 * (1 + r.nextInt(3));
    final q = 1 + r.nextInt(5);
    final f = Poly([Rational(q), Rational(0), Rational(p)]);
    final val = _absArea(f, a, b);
    if (!_plain(val)) return null;
    final half = _absArea(f, 0, b);
    final raw = _def(f, a, b);
    final wrong = _uniqueRationals(val, [
      half,
      raw,
      Rational(0),
      val + Rational(2),
      _def(Poly([Rational(q)]), a, b),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_one_side',
      'one_even',
      '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '$fx>0이므로 넓이는 ∫_{${_n(a)}}^{${_n(b)}} ($fx)dx=${_num(val)}이에요.  오답 분석 — ${_num(half)} : 한쪽 구간만 계산했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// 구간 안에 교점 하나.
  static IntegralItem? _crossTwo(Random r) {
    if (r.nextBool()) {
      final root = 1 + r.nextInt(5);
      var a = root - 1 - r.nextInt(3);
      if (a == root) a = root - 1;
      final b = root + 1 + r.nextInt(3);
      final p = 2 * (1 + r.nextInt(6));
      final f = Poly([Rational(-p * root), Rational(p)]);
      final val = _absArea(f, a, b);
      if (!_plain(val)) return null;
      final raw = _def(f, a, b);
      final left = _absArea(f, a, root);
      final right = _absArea(f, root, b);
      final wrong = _uniqueRationals(val, [
        raw.numerator < 0 ? -raw : raw,
        raw,
        left,
        right,
        Rational(0),
        val + Rational(1),
      ]);
      if (wrong.length < 4) return null;
      final fx = IntegralGeneratorsP1.polyText(f);
      return _item(
        'i09_cross_axis',
        'cross_two',
        '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
        [_num(val), ...wrong.take(4).map(_num)],
        '$fx=0에서 x=${_n(root)}이에요. 교점에서 나누어 아래는 부호를 바꾸면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(raw.numerator < 0 ? -raw : raw)} : 나누지 않고 한꺼번에 계산한 값의 크기예요. / ${_num(left)} : 한 구간의 넓이만 구했어요.',
        {'f': _spec(f), 'a': a, 'b': b},
      );
    }
    final root = 1 + r.nextInt(4);
    final a = (root >= 2 && r.nextBool()) ? 1 : 0;
    final b = root + 1 + r.nextInt(3);
    final p = 3 * (1 + r.nextInt(3));
    // p(x² - root²) = p x² - p root², roots ±root, on [0,b] the inner root is root
    final f = Poly([Rational(-p * root * root), Rational(0), Rational(p)]);
    final val = _absArea(f, a, b);
    if (!_plain(val)) return null;
    final raw = _def(f, a, b);
    final left = _absArea(f, a, root);
    final right = _absArea(f, root, b);
    final wrong = _uniqueRationals(val, [
      raw.numerator < 0 ? -raw : raw,
      raw,
      left,
      right,
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_cross_axis',
      'cross_two',
      '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '$fx=0에서 x=${_n(root)} (x≥0)이에요. 교점에서 나누어 아래는 부호를 바꾸면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(raw.numerator < 0 ? -raw : raw)} : 나누지 않고 한꺼번에 계산한 값의 크기예요. / ${_num(left)} : 한 구간의 넓이만 구했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// 구간이 뿌리에서 시작하지 않음 (예: [1,3], 뿌리 2).
  static IntegralItem? _crossInside(Random r) {
    final root = 2 + r.nextInt(4);
    final a = root - 1 - (r.nextBool() && root >= 3 ? 1 : 0);
    if (a < 0) return null;
    final b = root + 1 + r.nextInt(3);
    final p = (root.isEven ? 3 : 6) * (1 + r.nextInt(2));
    // p x (x - root) = p x² - p root x
    final f = Poly([Rational(0), Rational(-p * root), Rational(p)]);
    final val = _absArea(f, a, b);
    if (!_plain(val)) return null;
    final raw = _def(f, a, b);
    final left = _absArea(f, a, root);
    final right = _absArea(f, root, b);
    final wrong = _uniqueRationals(val, [
      raw,
      raw.numerator < 0 ? -raw : raw,
      left,
      right,
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_cross_axis',
      'cross_inside',
      '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'x=${_n(root)}에서 x축과 만나요. 구간을 나누어 아래는 부호를 바꾸면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(raw)} : 한꺼번에 적분한 값이에요. / ${_num(right)} : 한 구간의 넓이만 구했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// 구간 안에 교점 둘, 세 조각.
  static IntegralItem? _crossThree(Random r) {
    final r1 = 1 + r.nextInt(3);
    final r2 = r1 + 2 + r.nextInt(3);
    return _crossThreeAt(r, r1, r2, 0, r2 + 1 + r.nextInt(2));
  }

  static IntegralItem? _crossThreeAt(Random r, int r1, int r2, int a, int b) {
    if (r2 <= r1 + 1) return null;
    final m = ((r1 + r2).isEven ? 3 : 6) * (1 + r.nextInt(2));
    final f = Poly([
      Rational(m * r1 * r2),
      Rational(-m * (r1 + r2)),
      Rational(m),
    ]);
    final val = _absArea(f, a, b);
    if (!_plain(val)) return null;
    final raw = _def(f, a, b);
    final mid = _absArea(f, r1, r2);
    final wrong = _uniqueRationals(val, [
      raw,
      mid,
      _absArea(f, a, r1),
      _absArea(f, r2, b),
      Rational(0),
      val + Rational(4),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_cross_axis',
      'cross_three',
      '곡선 y=$fx와 x축, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '$fx=0에서 x=${_n(r1)}, ${_n(r2)}이에요. 세 구간으로 나누어 아래는 부호를 바꾸면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(mid)} : 가운데 구간만 구했어요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// 두 근 사이 한 덩어리.
  static IntegralItem? _encQuad(Random r) {
    final wChoices = <(int, List<int>)>[
      (2, [3, 6, 9]),
      (3, [2, 4, 6]),
      (4, [3, 6, 9]),
      (6, [1, 2, 3]),
    ];
    final (w, ms) = wChoices[r.nextInt(wChoices.length)];
    final a = r.nextInt(5) - 2;
    final b = a + w;
    final m = ms[r.nextInt(ms.length)] * (r.nextBool() ? 1 : -1);
    // m(x-a)(x-b) = m x² - m(a+b)x + m a b
    final f = Poly([
      Rational(m * a * b),
      Rational(-m * (a + b)),
      Rational(m),
    ]);
    final val = _absArea(f, a, b);
    if (!_plain(val) || val.numerator == 0) return null;
    final raw = _def(f, a, b);
    final wrong = _uniqueRationals(val, [
      raw,
      -val,
      _def(Poly([Rational(0), Rational(0), Rational(m)]), a, b),
      Rational(0),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_enclosed',
      'enclosed',
      '곡선 y=$fx와 x축으로 둘러싸인 도형의 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '$fx=0에서 x=${_n(a)}, ${_n(b)}이에요. 이 구간에서 위아래를 확인한 뒤 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(raw)} : 부호를 바꾸지 않은 정적분의 값이에요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  /// 세 근, 두 부분의 합.
  static IntegralItem? _encCubic(Random r) {
    final p = 1 + r.nextInt(3);
    final n = (p == 2) ? (1 + r.nextInt(4)) : (2 * (1 + r.nextInt(3)));
    final f = Poly([Rational(0), Rational(-n * p * p), Rational(0), Rational(n)]);
    final val = _absArea(f, -p, p);
    if (!_plain(val)) return null;
    final raw = _def(f, -p, p);
    final half = _absArea(f, 0, p);
    final wrong = _uniqueRationals(val, [
      raw,
      half,
      Rational(0),
      val + Rational(4),
      -val,
    ]);
    if (wrong.length < 4) return null;
    final fx = IntegralGeneratorsP1.polyText(f);
    return _item(
      'i09_enclosed',
      'enc_cubic',
      '곡선 y=$fx와 x축으로 둘러싸인 두 부분의 넓이의 합은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '$fx=0에서 x=${_n(-p)}, 0, ${_n(p)}예요. 두 부분의 넓이를 더하면 ${_num(val)}이에요.  오답 분석 — 0 : 한꺼번에 적분해서 상쇄된 값이에요. / ${_num(half)} : 한쪽 부분만 계산했어요.',
      {'f': _spec(f), 'a': -p, 'b': p},
    );
  }

  /// 넓이가 주어진 식에서 계수 구하기. y=−m x² + k x 또는 y=x²−a x
  static IntegralItem? _encCoeff(Random r) {
    if (r.nextBool()) {
      const pairs = <(int, int)>[
        (1, 6),
        (2, 3),
        (2, 6),
        (3, 2),
        (3, 4),
        (3, 6),
        (4, 3),
        (6, 1),
        (6, 2),
        (6, 3),
        (6, 4),
        (6, 5),
      ];
      final (m, end) = pairs[r.nextInt(pairs.length)];
      final k = m * end;
      final f = Poly([Rational(0), Rational(k), Rational(-m)]);
      final given = _absArea(f, 0, end);
      if (!_plain(given)) return null;
      final distractors = <int>{k + m, k - m, end, given.numerator, 2 * k};
      distractors.remove(k);
      if (distractors.length < 4) return null;
      final options = [_n(k), ...distractors.take(4).map(_n)];
      if (options.toSet().length < 5) return null;
      final fx = '−${m}x²+kx';
      return _item(
        'i09_enclosed',
        'enc_coeff',
        '양수 k에 대하여 곡선 y=$fx와 x축으로 둘러싸인 도형의 넓이가 ${_num(given)}일 때, k의 값은?',
        options,
        '−${m}x²+kx=0에서 x=0, (k)/($m)이에요. 넓이를 구해 방정식을 풀면 k=${_n(k)}예요.',
        {'f': _spec(f), 'unknown': k, 'end': end, 'given': given.numerator, 'a': 0, 'b': end},
      );
    }
    const pairs = <(int, int)>[
      (1, 6),
      (2, 3),
      (2, 6),
      (3, 2),
      (3, 4),
      (3, 6),
      (6, 2),
      (6, 3),
      (6, 4),
    ];
    final (n, endA) = pairs[r.nextInt(pairs.length)];
    final f = Poly([Rational(0), Rational(-n * endA), Rational(n)]);
    final given = _absArea(f, 0, endA);
    if (!_plain(given)) return null;
    final distractors = <int>{endA + 1, endA - 1, given.numerator, 2 * endA, n, 3, 4};
    distractors.remove(endA);
    if (distractors.length < 4) return null;
    final options = [_n(endA), ...distractors.take(4).map(_n)];
    if (options.toSet().length < 5) return null;
    final shown = n == 1 ? 'x²−ax' : '${_n(n)}x²−${_n(n)}ax';
    return _item(
      'i09_enclosed',
      'enc_coeff',
      '양수 a에 대하여 곡선 y=$shown와 x축으로 둘러싸인 도형의 넓이가 ${_num(given)}일 때, a의 값은?',
      options,
      '교점은 x=0, a이고 이 구간에서 곡선은 아래에 있어요. 넓이가 ${_num(given)}이므로 a=${_n(endA)}이에요.',
      {'f': _spec(f), 'unknown': endA, 'end': endA, 'given': given.numerator, 'a': 0, 'b': endA},
    );
  }



  static Poly _sub(Poly f, Poly g) {
    final n = f.coefficients.length > g.coefficients.length
        ? f.coefficients.length
        : g.coefficients.length;
    return Poly([
      for (var i = 0; i < n; i++)
        (i < f.coefficients.length ? f.coefficients[i] : Rational(0)) -
            (i < g.coefficients.length ? g.coefficients[i] : Rational(0)),
    ]);
  }

  static IntegralItem? _givenBounds(Random r) {
    final modes = [_givenQuadLine, _givenCubicLine, _givenTwoQuad];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _intersectArea(Random r) {
    final modes = [_interQuadLine, _interCubic, _interCoeff];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _swapArea(Random r) {
    final modes = [_swapQuadLine, _swapConst, _swapCubic];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _givenQuadLine(Random r) {
    final a = r.nextInt(3);
    final b = a + 2 + r.nextInt(3);
    final p = 3 * (1 + r.nextInt(3));
    final m = 2 * (r.nextInt(5) - 2);
    final s = 4 + r.nextInt(6);
    final c = r.nextInt(5) - 3;
    final ff = Poly([Rational(s), Rational(0), Rational(p)]);
    final gg = Poly([Rational(c), Rational(m)]);
    final diff = _sub(ff, gg);
    for (var x = a; x <= b; x++) {
      if (_defPoint(diff, x).numerator < 0) return null;
    }
    final val = _absArea(diff, a, b);
    if (!_plain(val)) return null;
    final onlyF = _def(ff, a, b);
    final onlyG = _def(gg, a, b);
    final wrong = _uniqueRationals(val, [
      onlyF,
      onlyG,
      -val,
      onlyF + onlyG,
      val + Rational(2),
      val - Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_given_bounds',
      'two_ql',
      '곡선 y=${IntegralGeneratorsP1.polyText(ff)}와 직선 y=${IntegralGeneratorsP1.polyText(gg)}, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는? (단, 이 구간에서 곡선이 직선보다 위에 있다.)',
      [_num(val), ...wrong.take(4).map(_num)],
      '위 − 아래는 ${IntegralGeneratorsP1.polyText(diff)}이므로 넓이는 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(diff)})dx=${_num(val)}이에요.  오답 분석 — ${_num(onlyF)} : 위쪽 곡선 아래의 넓이만 구했어요.',
      {'f': _spec(ff), 'g': _spec(gg), 'a': a, 'b': b},
    );
  }

  static IntegralItem? _givenCubicLine(Random r) {
    if (r.nextBool()) {
      final lead = 4 * (1 + r.nextInt(4));
      final lin = 2 * (lead ~/ 4 + r.nextInt(5));
      if (lin < lead) return null;
      final f = Poly([Rational(0), Rational(0), Rational(0), Rational(lead)]);
      final g = Poly([Rational(0), Rational(lin)]);
      const a = 0;
      const b = 1;
      final val = _absArea(_sub(f, g), a, b);
      if (!_plain(val)) return null;
      final onlyG = _def(g, a, b);
      final raw = _def(_sub(f, g), a, b);
      final wrong = _uniqueRationals(val, [
        onlyG,
        raw,
        -raw,
        _def(f, a, b),
        Rational(0),
        val + Rational(2),
      ]);
      if (wrong.length < 4) return null;
      return _item(
        'i10_given_bounds',
        'two_cubic',
        '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)} 및 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
        [_num(val), ...wrong.take(4).map(_num)],
        '0<x<1에서 ${IntegralGeneratorsP1.polyText(g)}가 위이므로 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(onlyG)} : 직선 아래의 넓이만 구했어요.',
        {'f': _spec(f), 'g': _spec(g), 'a': a, 'b': b},
      );
    }
    final lead = 4 * (1 + r.nextInt(4));
    final f = Poly([Rational(0), Rational(0), Rational(0), Rational(lead)]);
    final g = Poly([Rational(0), Rational(lead)]);
    const a = 1;
    const b = 2;
    final val = _absArea(_sub(f, g), a, b);
    if (!_plain(val)) return null;
    final onlyF = _def(f, a, b);
    final raw = _def(_sub(f, g), a, b);
    final wrong = _uniqueRationals(val, [
      onlyF,
      raw,
      -raw,
      _def(g, a, b),
      Rational(0),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_given_bounds',
      'two_cubic',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)} 및 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '1<x<2에서 ${IntegralGeneratorsP1.polyText(f)}가 위이므로 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(onlyF)} : 곡선 아래의 넓이만 구했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': a, 'b': b},
    );
  }

  static IntegralItem? _givenTwoQuad(Random r) {
    final a = 0;
    final b = 2 + r.nextInt(3);
    final p = 3 * (1 + r.nextInt(3));
    final q = 3 * r.nextInt(p ~/ 3);
    final s = 3 + r.nextInt(6);
    final u = r.nextInt(s);
    final f = Poly([Rational(s), Rational(0), Rational(p)]);
    final g = Poly([Rational(u), Rational(0), Rational(q)]);
    final diff = _sub(f, g);
    for (var x = a; x <= b; x++) {
      if (_defPoint(diff, x).numerator < 0) return null;
    }
    final val = _absArea(diff, a, b);
    if (!_plain(val)) return null;
    final onlyF = _def(f, a, b);
    final onlyG = _def(g, a, b);
    final wrong = _uniqueRationals(val, [
      onlyF,
      onlyG,
      onlyF + onlyG,
      -val,
      val + Rational(1),
      val + Rational(3),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_given_bounds',
      'two_quads',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}와 곡선 y=${IntegralGeneratorsP1.polyText(g)}, 두 직선 x=${_n(a)}, x=${_n(b)}로 둘러싸인 넓이는? (단, 이 구간에서 첫째 곡선이 위에 있다.)',
      [_num(val), ...wrong.take(4).map(_num)],
      '위 − 아래를 적분하면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(onlyF)} : 위쪽 곡선 아래의 넓이만 구했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': a, 'b': b},
    );
  }

  static IntegralItem? _interQuadLine(Random r) {
    const pairs = <(int, int)>[
      (1, 6),
      (2, 3),
      (2, 6),
      (3, 2),
      (3, 4),
      (3, 6),
      (4, 3),
      (6, 1),
      (6, 2),
      (6, 3),
      (6, 4),
      (6, 5),
      (9, 2),
      (9, 4),
      (8, 3),
    ];
    final (p, end) = pairs[r.nextInt(pairs.length)];
    final k = p * end;
    final f = Poly([Rational(0), Rational(0), Rational(p)]);
    final g = Poly([Rational(0), Rational(k)]);
    final val = _absArea(_sub(f, g), 0, end);
    if (!_plain(val)) return null;
    final raw = _def(_sub(f, g), 0, end);
    final onlyF = _def(f, 0, end);
    final onlyG = _def(g, 0, end);
    final wrong = _uniqueRationals(val, [
      raw,
      -val,
      onlyF,
      onlyG,
      Rational(0),
      val + Rational(4),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_intersect',
      'two_inter_ql',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)}로 둘러싸인 도형의 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '교점은 x=0, ${_n(end)}이고 이 구간에서 직선이 위예요. 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(-val)} : 위아래를 거꾸로 빼서 계산했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': 0, 'b': end},
    );
  }

  static IntegralItem? _interCubic(Random r) {
    const triples = <(int, int, int)>[
      (2, 1, 1),
      (4, 1, 1),
      (6, 1, 1),
      (1, 2, 4),
      (2, 2, 4),
      (3, 2, 4),
      (4, 2, 4),
      (2, 3, 9),
      (4, 3, 9),
    ];
    final (n, root, c) = triples[r.nextInt(triples.length)];
    final f = Poly([Rational(0), Rational(0), Rational(0), Rational(n)]);
    final g = Poly([Rational(0), Rational(n * c)]);
    final val = _absArea(_sub(f, g), -root, root);
    if (!_plain(val)) return null;
    final raw = _def(_sub(g, f), -root, root);
    final half = _absArea(_sub(f, g), 0, root);
    final wrong = _uniqueRationals(val, [
      raw,
      half,
      Rational(0),
      val + Rational(4),
      -val,
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_intersect',
      'two_inter_cubic',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)}로 둘러싸인 두 부분의 넓이의 합은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '교점은 x=${_n(-root)}, 0, ${_n(root)}예요. 두 부분의 넓이를 더하면 ${_num(val)}이에요.  오답 분석 — 0 : 나누지 않고 한꺼번에 적분했어요. / ${_num(half)} : 한쪽 부분만 구했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': -root, 'b': root},
    );
  }

  static IntegralItem? _interCoeff(Random r) {
    const pairs = <(int, int)>[
      (1, 6),
      (2, 3),
      (2, 6),
      (3, 2),
      (3, 4),
      (3, 6),
      (4, 3),
      (6, 1),
      (6, 2),
      (6, 3),
      (6, 4),
      (6, 5),
      (8, 3),
      (9, 2),
    ];
    final (m, end) = pairs[r.nextInt(pairs.length)];
    final k = m * end;
    final f = Poly([Rational(0), Rational(0), Rational(m)]);
    final g = Poly([Rational(0), Rational(k)]);
    final given = _absArea(_sub(f, g), 0, end);
    if (!_plain(given)) return null;
    final distractors = <int>{k + m, k - m, end, given.numerator, 2 * k, m};
    distractors.remove(k);
    if (distractors.length < 4) return null;
    final options = [_n(k), ...distractors.take(4).map(_n)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i10_intersect',
      'two_coeff',
      '양수 k에 대하여 곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=kx로 둘러싸인 도형의 넓이가 ${_num(given)}일 때, k의 값은?',
      options,
      '${IntegralGeneratorsP1.polyText(f)}=kx에서 x=0, (k)/($m)이에요. 넓이가 ${_num(given)}이므로 k=${_n(k)}예요.',
      {
        'f': _spec(f),
        'g': _spec(g),
        'unknown': k,
        'end': end,
        'given': given.numerator,
        'a': 0,
        'b': end,
      },
    );
  }

  static IntegralItem? _swapQuadLine(Random r) {
    final meet = 1 + r.nextInt(3);
    final b = meet + 1 + r.nextInt(3);
    final p = 1 + r.nextInt(8);
    final f = Poly([Rational(0), Rational(0), Rational(p)]);
    final g = Poly([Rational(0), Rational(p * meet)]);
    final val = _absArea(_sub(f, g), 0, b);
    if (!_plain(val)) return null;
    final raw = _def(_sub(f, g), 0, b);
    final left = _absArea(_sub(f, g), 0, meet);
    final right = _absArea(_sub(f, g), meet, b);
    final wrong = _uniqueRationals(val, [
      raw,
      left,
      right,
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_swap',
      'two_swap_ql',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)} 및 두 직선 x=0, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '교점 x=${_n(meet)}에서 나눠 각 구간마다 (위) − (아래)를 더하면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(raw)} : 나누지 않고 한꺼번에 적분한 값이에요. / ${_num(left)} : 한 구간의 넓이만 구했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': 0, 'b': b},
    );
  }

  static IntegralItem? _swapConst(Random r) {
    const pairs = <(int, int)>[
      (3, 1),
      (3, 2),
      (3, 3),
      (6, 1),
      (6, 2),
      (6, 3),
      (1, 6),
      (2, 3),
      (2, 6),
    ];
    final (m, root) = pairs[r.nextInt(pairs.length)];
    final c = m * root * root;
    final b = root + 1 + r.nextInt(3);
    final f = Poly([Rational(0), Rational(0), Rational(m)]);
    final g = Poly([Rational(c)]);
    final val = _absArea(_sub(f, g), 0, b);
    if (!_plain(val)) return null;
    final raw = _def(_sub(f, g), 0, b);
    final left = _absArea(_sub(f, g), 0, root);
    final right = _absArea(_sub(f, g), root, b);
    final wrong = _uniqueRationals(val, [
      raw,
      raw.numerator < 0 ? -raw : raw,
      left,
      right,
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_swap',
      'two_swap_const',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${_n(c)} 및 두 직선 x=0, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '${IntegralGeneratorsP1.polyText(f)}=${_n(c)}에서 x=${_n(root)} (x≥0)이에요. 나눠서 더하면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(right)} : 한 구간의 넓이만 구했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': 0, 'b': b},
    );
  }

  static IntegralItem? _swapCubic(Random r) {
    const triples = <(int, int, int)>[
      (2, 1, 2),
      (4, 1, 2),
      (6, 1, 2),
      (4, 1, 3),
      (4, 2, 3),
      (4, 2, 4),
      (8, 2, 3),
      (4, 3, 4),
      (4, 3, 5),
    ];
    final (n, root, b) = triples[r.nextInt(triples.length)];
    final k = n * root * root;
    final f = Poly([Rational(0), Rational(0), Rational(0), Rational(n)]);
    final g = Poly([Rational(0), Rational(k)]);
    final val = _absArea(_sub(f, g), 0, b);
    if (!_plain(val)) return null;
    final raw = _def(_sub(f, g), 0, b);
    final left = _absArea(_sub(f, g), 0, root);
    final right = _absArea(_sub(f, g), root, b);
    final wrong = _uniqueRationals(val, [
      raw,
      left,
      right,
      Rational(0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i10_swap',
      'two_swap_cubic',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)} 및 두 직선 x=0, x=${_n(b)}로 둘러싸인 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '교점 x=${_n(root)}에서 나누어 더하면 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(raw)} : 나누지 않고 한꺼번에 적분한 값이에요. / ${_num(left)} : 한 구간의 넓이만 구했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': 0, 'b': b},
    );
  }


  static IntegralItem? _positionFromV(Random r) {
    final modes = [_posEnd, _posDisp, _posStop];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _distanceFromV(Random r) {
    final modes = [_distLin, _distCubic, _distReturn];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _accelMotion(Random r) {
    final modes = [_accVel, _accPos, _accXa, _distFromX];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _posEnd(Random r) {
    final p = 3 * (1 + r.nextInt(3));
    final q = 2 * (r.nextInt(5) - 2);
    final c0 = r.nextInt(5) - 1;
    final x0 = r.nextInt(8) - 3;
    final b = 1 + r.nextInt(3);
    final v = Poly([Rational(c0), Rational(q), Rational(p)]);
    final val = Rational(x0) + _def(v, 0, b);
    if (!_plain(val)) return null;
    final onlyInt = _def(v, 0, b);
    final atB = _defPoint(v, b);
    final wrong = _uniqueRationals(val, [
      onlyInt,
      atB,
      val - Rational(x0),
      val + Rational(x0 == 0 ? 2 : x0),
      Rational(x0),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_position',
      'pos_end',
      '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}이고 t=0에서의 위치가 ${_n(x0)}일 때, t=${_n(b)}에서의 위치는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'x(${_n(b)})=${_n(x0)}+∫_{0}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(v)})dt=${_num(val)}이에요.  오답 분석 — ${_num(onlyInt)} : 출발 위치를 더하지 않았어요. / ${_num(atB)} : v(${_n(b)})의 값이에요 (적분하지 않았어요).',
      {'v': _spec(v), 'a': 0, 'b': b, 'x0': x0},
    );
  }

  static IntegralItem? _posDisp(Random r) {
    final p = 3 * (1 + r.nextInt(3));
    final q = 2 * (r.nextInt(5) - 2);
    final c0 = r.nextInt(5) - 2;
    final a = r.nextInt(3);
    final b = a + 1 + r.nextInt(3);
    final v = Poly([Rational(c0), Rational(q), Rational(p)]);
    final val = _def(v, a, b);
    if (!_plain(val)) return null;
    final fromZero = _def(v, 0, b);
    final atB = _defPoint(v, b);
    final wrong = _uniqueRationals(val, [
      fromZero,
      atB,
      -val,
      _absArea(v, a, b),
      val + Rational(1),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_position',
      'pos_disp',
      '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}일 때, t=${_n(a)}에서 t=${_n(b)}까지 점 P의 위치의 변화량은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '위치의 변화량은 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(v)})dt=${_num(val)}이에요.  오답 분석 — ${_num(fromZero)} : t=0에서 t=${_n(b)}까지의 변화량이에요. / ${_num(atB)} : v(${_n(b)})의 값이에요 (적분하지 않았어요).',
      {'v': _spec(v), 'a': a, 'b': b, 'x0': 0},
    );
  }

  static IntegralItem? _posStop(Random r) {
    final root = 1 + r.nextInt(4);
    final m = 3 * (1 + r.nextInt(3));
    final k = m * root * root;
    final v = Poly([Rational(k), Rational(0), Rational(-m)]);
    final val = _def(v, 0, root);
    if (!_plain(val)) return null;
    final onlyQuad = _def(Poly([Rational(0), Rational(0), Rational(-m)]), 0, root);
    final at0 = _defPoint(v, 0);
    final wrong = _uniqueRationals(val, [
      onlyQuad.numerator < 0 ? -onlyQuad : onlyQuad,
      at0,
      Rational(root),
      val + Rational(2),
      -val,
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_position',
      'pos_stop',
      '원점에서 출발하여 수직선 위를 움직이는 점 P의 시각 t (t≥0)에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}이다. 속도가 처음으로 0이 되는 시각에서의 점 P의 위치는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '${IntegralGeneratorsP1.polyText(v)}=0에서 t=${_n(root)} (t≥0)이에요. 위치는 ∫_{0}^{${_n(root)}} (${IntegralGeneratorsP1.polyText(v)})dt=${_num(val)}이에요.  오답 분석 — ${_num(at0)} : 출발할 때의 속도예요.',
      {'v': _spec(v), 'a': 0, 'b': root, 'x0': 0},
    );
  }

  static IntegralItem? _distLin(Random r) {
    final q = 2 * (1 + r.nextInt(3));
    final root = 1 + r.nextInt(4);
    final p = q * root;
    final b = root + 1 + r.nextInt(3);
    final flipped = r.nextBool();
    final v = flipped
        ? Poly([Rational(-p), Rational(q)])
        : Poly([Rational(p), Rational(-q)]);
    final val = _absArea(v, 0, b);
    if (!_plain(val)) return null;
    final raw = _def(v, 0, b);
    final left = _absArea(v, 0, root);
    final right = _absArea(v, root, b);
    final wrong = _uniqueRationals(val, [
      raw,
      raw.numerator < 0 ? -raw : raw,
      left,
      right,
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_distance',
      'dist_lin',
      '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}일 때, t=0에서 t=${_n(b)}까지 점 P가 움직인 거리는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'v(t)=0에서 t=${_n(root)}이에요. 나눠서 |v(t)|를 적분하면 움직인 거리는 ${_num(val)}이에요.  오답 분석 — ${_num(raw.numerator < 0 ? -raw : raw)} : 위치의 변화량의 크기예요 (방향이 바뀐 것을 고려하지 않았어요). / ${_num(left)} : 한 구간만 계산했어요.',
      {'v': _spec(v), 'a': 0, 'b': b},
    );
  }

  static IntegralItem? _distCubic(Random r) {
    const triples = <(int, int, int)>[
      (2, 1, 2),
      (4, 1, 2),
      (6, 1, 2),
      (4, 1, 3),
      (4, 2, 3),
      (4, 2, 4),
      (8, 2, 3),
      (6, 2, 3),
      (4, 3, 4),
    ];
    final (m, root, b) = triples[r.nextInt(triples.length)];
    final v = Poly([Rational(0), Rational(-m * root * root), Rational(0), Rational(m)]);
    final val = _absArea(v, 0, b);
    if (!_plain(val)) return null;
    final raw = _def(v, 0, b);
    final left = _absArea(v, 0, root);
    final right = _absArea(v, root, b);
    final wrong = _uniqueRationals(val, [
      raw,
      raw.numerator < 0 ? -raw : raw,
      left,
      right,
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_distance',
      'dist_cubic',
      '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}일 때, t=0에서 t=${_n(b)}까지 점 P가 움직인 거리는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'v(t)=0에서 t=${_n(root)} (0<t<${_n(b)})이에요. |v(t)|를 구간마다 적분하면 거리는 ${_num(val)}이에요.  오답 분석 — ${_num(raw.numerator < 0 ? -raw : raw)} : 위치의 변화량의 크기예요. / ${_num(left)} : 한 구간만 계산했어요.',
      {'v': _spec(v), 'a': 0, 'b': b},
    );
  }

  static IntegralItem? _distReturn(Random r) {
    final q = 2 * (1 + r.nextInt(3));
    final root = 2 + r.nextInt(4);
    final p = q * root;
    // x(t)=p t - q t²/2 = (q t / 2)(2 root - t), return at t=2 root
    final tRet = 2 * root;
    final v = Poly([Rational(p), Rational(-q)]);
    final distractors = <int>{root, tRet + 1, tRet - 1, p, q, 2 * tRet};
    distractors.remove(tRet);
    if (distractors.length < 4) return null;
    final options = [_n(tRet), ...distractors.take(4).map(_n)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i11_distance',
      'dist_return',
      '원점에서 출발하여 수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}일 때, 출발한 뒤 점 P가 다시 원점으로 돌아오는 시각은?',
      options,
      '위치는 x(t)=∫_{0}^{t} (${IntegralGeneratorsP1.polyText(v)})ds예요. x(t)=0에서 t=0 또는 t=${_n(tRet)}이므로 돌아오는 시각은 t=${_n(tRet)}이에요.  오답 분석 — ${_n(root)} : 방향이 바뀌는 시각이에요 (v=0).',
      {'v': _spec(v), 'unknown': tRet, 'a': 0, 'b': tRet},
    );
  }

  static IntegralItem? _accVel(Random r) {
    final p = 2 * (1 + r.nextInt(4));
    final q = r.nextInt(5) - 1;
    final v0 = r.nextInt(9) - 4;
    final b = 1 + r.nextInt(3);
    final a = Poly([Rational(q), Rational(p)]);
    final val = Rational(v0) + _def(a, 0, b);
    if (!_plain(val)) return null;
    final onlyInt = _def(a, 0, b);
    final atB = _defPoint(a, b);
    final wrong = _uniqueRationals(val, [
      onlyInt,
      atB,
      Rational(v0),
      val - Rational(v0),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_accel',
      'acc_vel',
      '수직선 위를 움직이는 점 P의 시각 t에서의 가속도가 a(t)=${IntegralGeneratorsP1.polyText(a)}이고 t=0에서의 속도가 ${_n(v0)}일 때, t=${_n(b)}에서의 속도는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'v(${_n(b)})=${_n(v0)}+∫_{0}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(a)})ds=${_num(val)}이에요.  오답 분석 — ${_num(onlyInt)} : 처음 속도를 더하지 않았어요. / ${_num(atB)} : a(${_n(b)})의 값이에요 (적분하지 않았어요).',
      {'a': _spec(a), 'v0': v0, 'b': b},
    );
  }

  static IntegralItem? _accPos(Random r) {
    final p = 6 * (1 + r.nextInt(3));
    final v0 = r.nextInt(7) - 3;
    final x0 = r.nextInt(7) - 3;
    final b = 1 + r.nextInt(3);
    final a = Poly([Rational(0), Rational(p)]);
    final vel = Rational(v0) + _def(a, 0, b);
    // v(t)=v0 + (p/2) t², x(t)=x0 + v0 t + (p/6) t³
    final val = Rational(x0) + Rational(v0) * Rational(b) + Rational(p) / Rational(6) * Rational(b * b * b);
    if (!_plain(val)) return null;
    final wrong = _uniqueRationals(val, [
      vel,
      val - Rational(x0),
      _defPoint(a, b),
      Rational(x0),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_accel',
      'acc_pos',
      '수직선 위를 움직이는 점 P의 시각 t에서의 가속도가 a(t)=${IntegralGeneratorsP1.polyText(a)}이고, t=0에서의 속도가 ${_n(v0)}, 위치가 ${_n(x0)}일 때, t=${_n(b)}에서의 위치는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '속도를 구한 뒤 한 번 더 적분하고 처음 위치를 더하면 x(${_n(b)})=${_num(val)}이에요.  오답 분석 — ${_num(vel)} : t=${_n(b)}에서의 속도예요 (한 번 더 적분하지 않았어요). / ${_num(val - Rational(x0))} : 출발 위치를 더하지 않았어요. / ${_num(_defPoint(a, b))} : a(${_n(b)})의 값이에요.',
      {'a': _spec(a), 'v0': v0, 'x0': x0, 'b': b},
    );
  }

  static IntegralItem? _accXa(Random r) {
    final t0 = 1 + r.nextInt(3);
    final c = -3 * t0; // a=6t+2c = 6(t-t0)
    final d = r.nextInt(7) - 3;
    final e = r.nextInt(5);
    final x = Poly([Rational(e), Rational(d), Rational(c), Rational(1)]);
    final val = x.evaluate(Rational(t0));
    if (!_plain(val)) return null;
    final at0 = x.evaluate(Rational(0));
    final vAt = Poly([
      Rational(d),
      Rational(2 * c),
      Rational(3),
    ]).evaluate(Rational(t0));
    final wrong = _uniqueRationals(val, [
      at0,
      vAt,
      Rational(t0),
      val + Rational(1),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_accel',
      'acc_xa',
      '수직선 위를 움직이는 점 P의 시각 t에서의 위치가 x(t)=${IntegralGeneratorsP1.polyText(x)}일 때, 가속도가 0이 되는 시각에서의 점 P의 위치는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '가속도는 a(t)=${IntegralGeneratorsP1.polyText(Poly([Rational(2 * c), Rational(6)]))}이고 a(t)=0에서 t=${_n(t0)}예요. x(${_n(t0)})=${_num(val)}예요.',
      {'x': _spec(x), 't0': t0},
    );
  }

  static IntegralItem? _distFromX(Random r) {
    final r1 = 1 + r.nextInt(2);
    final r2 = r1 + 1 + r.nextInt(2);
    final b = r2 + 1 + r.nextInt(2);
    final m = 6 * (1 + r.nextInt(2));
    // v = m (t-r1)(t-r2) = m t² - m(r1+r2)t + m r1 r2
    // x = m t³/3 - m(r1+r2)t²/2 + m r1 r2 t   (x(0)=0)
    final x = Poly([
      Rational(0),
      Rational(m * r1 * r2),
      Rational(-m * (r1 + r2) ~/ 2),
      Rational(m ~/ 3),
    ]);
    final v = Poly([
      Rational(m * r1 * r2),
      Rational(-m * (r1 + r2)),
      Rational(m),
    ]);
    final val = _absArea(v, 0, b);
    if (!_plain(val)) return null;
    final raw = _def(v, 0, b);
    final one = (x.evaluate(Rational(r1)) - x.evaluate(Rational(0)));
    final absOne = one.numerator < 0 ? -one : one;
    final wrong = _uniqueRationals(val, [
      raw,
      raw.numerator < 0 ? -raw : raw,
      absOne,
      x.evaluate(Rational(b)),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i11_accel',
      'dist_from_x',
      '수직선 위를 움직이는 점 P의 시각 t에서의 위치가 x(t)=${IntegralGeneratorsP1.polyText(x)}일 때, t=0에서 t=${_n(b)}까지 점 P가 움직인 거리는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'v(t)=0인 t=${_n(r1)}, ${_n(r2)}에서 방향이 바뀌어요. 각 구간에서 위치의 차이를 절댓값으로 더하면 거리는 ${_num(val)}이에요.  오답 분석 — ${_num(raw.numerator < 0 ? -raw : raw)} : 위치의 변화량의 크기예요 (방향이 바뀐 것을 고려하지 않았어요).',
      {'v': _spec(v), 'a': 0, 'b': b, 'x': _spec(x)},
    );
  }



  static IntegralItem? _computeMix(Random r) {
    final modes = [_compAnti, _compDef, _compRev];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _definedMix(Random r) {
    final modes = [_i12DefPlus, _defIdA, _defIdBound];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _areaMotion(Random r) {
    final modes = [_areaAxis, _areaTwo, _motDist, _motK];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _compAnti(Random r) {
    final p = 3 * (1 + r.nextInt(3));
    final q = 2 * (r.nextInt(5) - 2);
    final c0 = r.nextInt(5) - 2;
    final a = r.nextInt(2);
    final b = a + 1 + r.nextInt(2);
    final fa = r.nextInt(6) - 1;
    final fp = Poly([Rational(c0), Rational(q), Rational(p)]);
    final val = Rational(fa) + _def(fp, a, b);
    if (!_plain(val)) return null;
    final onlyInt = _def(fp, a, b);
    final atB = _defPoint(fp, b);
    final wrong = _uniqueRationals(val, [
      onlyInt,
      atB,
      Rational(fa),
      val - Rational(fa),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_compute',
      'comp_anti',
      '함수 f(x)가 f′(x)=${IntegralGeneratorsP1.polyText(fp)}, f(${_n(a)})=${_n(fa)}를 만족시킬 때, f(${_n(b)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '부정적분에 f(${_n(a)})=${_n(fa)}로 상수를 정하면 f(${_n(b)})=${_num(val)}이에요.  오답 분석 — ${_num(onlyInt)} : 상수(처음 함숫값)를 더하지 않았어요. / ${_num(atB)} : f′(${_n(b)})의 값이에요 (적분하지 않았어요).',
      {'fp': _spec(fp), 'a': a, 'b': b, 'fa': fa},
    );
  }

  static IntegralItem? _compDef(Random r) {
    final p = 3 * (1 + r.nextInt(3));
    final q = 2 * (r.nextInt(5) - 2);
    final c0 = 1 + r.nextInt(6);
    final a = r.nextInt(2);
    final b = a + 1 + r.nextInt(3);
    final f = Poly([Rational(c0), Rational(q), Rational(p)]);
    final val = _def(f, a, b);
    if (!_plain(val)) return null;
    final lead = _def(Poly([Rational(0), Rational(0), Rational(p)]), a, b);
    final atB = _defPoint(f, b);
    final wrong = _uniqueRationals(val, [
      lead,
      atB,
      _def(f, 0, b),
      val + Rational(c0),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_compute',
      'comp_def',
      '정적분 ∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '∫_{${_n(a)}}^{${_n(b)}} (${IntegralGeneratorsP1.polyText(f)})dx=${_num(val)}이에요.',
      {'f': _spec(f), 'a': a, 'b': b},
    );
  }

  static IntegralItem? _compRev(Random r) {
    final p = 3 * (1 + r.nextInt(3));
    final q = 2 * (r.nextInt(4) - 1);
    final c0 = r.nextInt(4);
    final lo = r.nextInt(2);
    final hi = lo + 2 + r.nextInt(2);
    final f = Poly([Rational(c0), Rational(q), Rational(p)]);
    final val = _def(f, hi, lo); // reversed
    if (!_plain(val)) return null;
    final forward = _def(f, lo, hi);
    final wrong = _uniqueRationals(val, [
      forward,
      -val,
      _defPoint(f, hi),
      Rational(0),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_compute',
      'comp_rev',
      '∫_{${_n(hi)}}^{${_n(lo)}} (${IntegralGeneratorsP1.polyText(f)})dx의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      '위끝과 아래끝의 순서가 바뀌었으므로 ∫_{${_n(hi)}}^{${_n(lo)}} = −∫_{${_n(lo)}}^{${_n(hi)}} = ${_num(val)}이에요.  오답 분석 — ${_num(forward)} : 위끝과 아래끝의 순서를 무시했어요.',
      {'f': _spec(f), 'a': hi, 'b': lo},
    );
  }

  static IntegralItem? _i12DefPlus(Random r) {
    final p = 3 * (1 + r.nextInt(3));
    final q = 2 * (r.nextInt(4) - 1);
    final lower = r.nextInt(2);
    final c = lower + 1 + r.nextInt(2);
    final f = Poly([Rational(0), Rational(q), Rational(p)]);
    final fpc = f.evaluate(Rational(c));
    final fc = _def(f, lower, c);
    final val = fpc + fc;
    if (!_plain(val)) return null;
    final wrong = _uniqueRationals(val, [
      fpc,
      fc,
      fpc - fc,
      _defPoint(f, lower),
      val + Rational(1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_defined',
      'def_plus',
      'F(x)=∫_{${_n(lower)}}^{x} (${IntegralGeneratorsP1.polyText(f).replaceAll('x', 't')})dt일 때, F′(${_n(c)})+F(${_n(c)})의 값은?',
      [_num(val), ...wrong.take(4).map(_num)],
      'F′(x)=${IntegralGeneratorsP1.polyText(f)}이므로 F′(${_n(c)})=${_num(fpc)}이고, F(${_n(c)})=${_num(fc)}예요. 합은 ${_num(val)}이에요.  오답 분석 — ${_num(fpc)} : F′(${_n(c)})만 계산했어요. / ${_num(fc)} : F(${_n(c)})만 계산했어요.',
      {'f': _spec(f), 'p': lower, 'c': c},
    );
  }

  static IntegralItem? _defIdA(Random r) {
    final b = 2 + r.nextInt(2);
    final n = 1 + r.nextInt(4);
    final useConst = r.nextBool();
    if (useConst) {
      final lo = 1;
      // g(x)=x³ - n x² + a, g(1)=1-n+a=0 => a=n-1
      final aa = n - 1;
      final f = Poly([Rational(0), Rational(-2 * n), Rational(3)]);
      final fb = f.evaluate(Rational(b <= 1 ? 2 : b));
      final end = b <= 1 ? 2 : b;
      final val = Rational(aa) + fb;
      if (!_plain(val) || !_plain(fb)) return null;
      final wrong = _uniqueRationals(val, [
        Rational(aa),
        fb,
        f.evaluate(Rational(lo)),
        Poly([Rational(0), Rational(0), Rational(0), Rational(1), Rational(-n)]).evaluate(Rational(end)),
        val + Rational(1),
      ]);
      if (wrong.length < 4) return null;
      return _item(
        'i12_defined',
        'def_ident',
        '함수 f(x)와 상수 a가 ∫_{1}^{x} f(t)dt=x³−${_n(n)}x²+a를 만족시킬 때, a+f(${_n(end)})의 값은?',
        [_num(val), ...wrong.take(4).map(_num)],
        'x=1을 넣으면 a=${_n(aa)}이고, 양변을 미분하면 f(${_n(end)})=${_num(fb)}예요. 합은 ${_num(val)}이에요.  오답 분석 — ${_n(aa)} : a만 계산했어요. / ${_num(fb)} : f(${_n(end)})만 계산했어요.',
        {'unknown': val.numerator},
      );
    }
    final f = Poly([Rational(0), Rational(-2 * n), Rational(3)]);
    final end = 2 + r.nextInt(3);
    final fb = f.evaluate(Rational(end));
    if (!_plain(fb)) return null;
    final plug = Rational(end * end * end - n * end * end);
    final wrong = _uniqueRationals(fb, [
      plug,
      Rational(3 * end * end),
      Rational(2 * n * end),
      fb + Rational(1),
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_defined',
      'def_ident',
      '함수 f(x)가 ∫_{0}^{x} f(t)dt=x³−${_n(n)}x²을 만족시킬 때, f(${_n(end)})의 값은?',
      [_num(fb), ...wrong.take(4).map(_num)],
      '양변을 x로 미분하면 f(x)=3x²−${_n(2 * n)}x예요. 따라서 f(${_n(end)})=${_num(fb)}예요.  오답 분석 — ${_num(plug)} : x=${_n(end)}를 오른쪽 식에 바로 넣은 값이에요 (미분하지 않았어요).',
      {'unknown': fb.numerator},
    );
  }

  static IntegralItem? _defIdBound(Random r) {
    // ∫_a^x f = x² - s x + p, roots r1, r2, a is the one < mid
    final r1 = 1 + r.nextInt(2);
    final r2 = r1 + 2 + r.nextInt(2);
    final s = r1 + r2;
    final p = r1 * r2;
    final a = r1; // a < r2, and a < (r1+r2)/2 usually if we say a < r2
    final c = r2 + 1 + r.nextInt(2);
    final fAt = 2 * c - s;
    final val = Rational(fAt + a);
    if (!_plain(val)) return null;
    final other = r2;
    final wrongInts = <int>{fAt, a, fAt + other, other, val.numerator + 1, 0};
    wrongInts.remove(val.numerator);
    if (wrongInts.length < 4) return null;
    final options = [_n(val.numerator), ...wrongInts.take(4).map(_n)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i12_defined',
      'def_bound',
      '함수 f(x)와 a<${_n(r2)}인 상수 a가 ∫_{a}^{x} f(t)dt=x²−${_n(s)}x+${_n(p)}을 만족시킬 때, f(${_n(c)})+a의 값은?',
      options,
      'x=a를 넣으면 a=${_n(a)} 또는 a=${_n(other)}이고 a<${_n(r2)}이므로 a=${_n(a)}예요. 양변을 미분하면 f(${_n(c)})=${_n(fAt)}이므로 합은 ${_num(val)}이에요.  오답 분석 — ${_n(fAt)} : f(${_n(c)})만 계산했어요.',
      {'unknown': val.numerator},
    );
  }

  static IntegralItem? _areaAxis(Random r) {
    final wChoices = <(int, List<int>)>[
      (2, [3, 6, 9]),
      (3, [2, 4, 6]),
      (4, [3, 6, 9]),
    ];
    final (w, ms) = wChoices[r.nextInt(wChoices.length)];
    final a0 = r.nextInt(3); // 0,1,2
    final b = a0 + w;
    final m = ms[r.nextInt(ms.length)] * (r.nextBool() ? 1 : -1);
    final f = Poly([
      Rational(m * a0 * b),
      Rational(-m * (a0 + b)),
      Rational(m),
    ]);
    final val = _absArea(f, a0, b);
    if (!_plain(val) || val.numerator == 0) return null;
    final raw = _def(f, a0, b);
    final wrong = _uniqueRationals(val, [
      raw,
      -val,
      _def(Poly([Rational(0), Rational(0), Rational(m)]), a0, b),
      Rational(0),
      val + Rational(2),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_area_motion',
      'area_axis',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}와 x축으로 둘러싸인 도형의 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '${IntegralGeneratorsP1.polyText(f)}=0에서 x=${_n(a0)}, ${_n(b)}이에요. 이 구간의 넓이는 ${_num(val)}이에요.',
      {'f': _spec(f), 'a': a0, 'b': b},
    );
  }

  static IntegralItem? _areaTwo(Random r) {
    const pairs = <(int, int)>[
      (1, 6),
      (2, 3),
      (2, 6),
      (3, 2),
      (3, 4),
      (3, 6),
      (4, 3),
      (6, 2),
      (6, 3),
      (9, 2),
    ];
    final (p, end) = pairs[r.nextInt(pairs.length)];
    final k = p * end;
    final f = Poly([Rational(0), Rational(0), Rational(p)]);
    final g = Poly([Rational(0), Rational(k)]);
    final val = _absArea(_sub(f, g), 0, end);
    if (!_plain(val)) return null;
    final raw = _def(_sub(f, g), 0, end);
    final onlyF = _def(f, 0, end);
    final onlyG = _def(g, 0, end);
    final wrong = _uniqueRationals(val, [
      raw,
      -val,
      onlyF,
      onlyG,
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_area_motion',
      'area_two',
      '곡선 y=${IntegralGeneratorsP1.polyText(f)}과 직선 y=${IntegralGeneratorsP1.polyText(g)}로 둘러싸인 도형의 넓이는?',
      [_num(val), ...wrong.take(4).map(_num)],
      '교점은 x=0, ${_n(end)}이고 넓이는 ${_num(val)}이에요.  오답 분석 — ${_num(-val)} : 위아래를 거꾸로 빼서 계산했어요.',
      {'f': _spec(f), 'g': _spec(g), 'a': 0, 'b': end},
    );
  }

  static IntegralItem? _motDist(Random r) {
    final q = 2 * (1 + r.nextInt(3));
    final root = 1 + r.nextInt(4);
    final p = q * root;
    final b = root + 1 + r.nextInt(3);
    final v = r.nextBool()
        ? Poly([Rational(-p), Rational(q)])
        : Poly([Rational(p), Rational(-q)]);
    final val = _absArea(v, 0, b);
    if (!_plain(val)) return null;
    final raw = _def(v, 0, b);
    final left = _absArea(v, 0, root);
    final right = _absArea(v, root, b);
    final wrong = _uniqueRationals(val, [
      raw,
      raw.numerator < 0 ? -raw : raw,
      left,
      right,
      Rational(0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i12_area_motion',
      'mot_dist',
      '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=${IntegralGeneratorsP1.polyText(v)}일 때, t=0에서 t=${_n(b)}까지 점 P가 움직인 거리는?',
      [_num(val), ...wrong.take(4).map(_num)],
      'v(t)=0에서 t=${_n(root)}이에요. |v(t)|를 적분하면 거리는 ${_num(val)}이에요.  오답 분석 — ${_num(raw.numerator < 0 ? -raw : raw)} : 위치의 변화량의 크기예요.',
      {'v': _spec(v), 'a': 0, 'b': b},
    );
  }

  static IntegralItem? _motK(Random r) {
    final b = 2 + r.nextInt(3);
    final k = r.nextInt(6) - 1;
    final given = _def(Poly([Rational(k), Rational(2)]), 0, b); // 2t+k
    if (!_plain(given)) return null;
    final distractors = <int>{k + 1, k - 1, given.numerator, b, 2 * k, 0};
    distractors.remove(k);
    if (distractors.length < 4) return null;
    final options = [_n(k), ...distractors.take(4).map(_n)];
    if (options.toSet().length < 5) return null;
    return _item(
      'i12_area_motion',
      'mot_k',
      '수직선 위를 움직이는 점 P의 시각 t에서의 속도가 v(t)=2t+k이다. t=0에서 t=${_n(b)}까지 점 P의 위치의 변화량이 ${_num(given)}일 때, 상수 k의 값은?',
      options,
      '∫_{0}^{${_n(b)}} (2t+k)dt=${_num(given)}이므로 k=${_n(k)}이에요.',
      {'unknown': k, 'b': b, 'given': given.numerator},
    );
  }



  static IntegralItem? _recoverPointMix(Random r) {
    final modes = [_rec13Val, _rec13Fx, _rec13C];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _rec13Val(Random r) {
    final a = 1 + r.nextInt(3);
    final b = (1 + r.nextInt(4)) * (r.nextBool() ? 1 : -1);
    final p = r.nextInt(3) - 1; // -1,0,1
    var q = p + (1 + r.nextInt(3)) * (r.nextBool() ? 1 : -1);
    if (q == p) q = p + 2;
    final given = r.nextInt(7) - 3;
    // f' = 2a x + b, f = a x² + b x + C, f(p)=given
    final c0 = given - (a * p * p + b * p);
    final val = a * q * q + b * q + c0;
    if (!_plain(Rational(val)) || val == given) return null;
    final fp = Poly([Rational(b), Rational(2 * a)]);
    final f = Poly([Rational(c0), Rational(b), Rational(a)]);
    final wrong = _uniqueRationals(Rational(val), [
      Rational(given),
      Rational(a * q * q + b * q),
      _defPoint(fp, q),
      Rational(val + 1),
      Rational(c0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i13_point',
      'rec13_val',
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}, f(${_n(p)})=${_n(given)}일 때 f(${_n(q)})의 값은?',
      [_n(val), ...wrong.take(4).map(_num)],
      'f(x)=${IntegralGeneratorsP1.polyText(f)}이고 f(${_n(p)})=${_n(given)}이므로 f(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _rec13Fx(Random r) {
    final a = 1 + r.nextInt(3);
    final b = (1 + r.nextInt(3)) * (r.nextBool() ? 1 : -1);
    final p = r.nextInt(3);
    final given = r.nextInt(5) - 2;
    final c0 = given - (a * p * p + b * p);
    if (c0 == 0) return null;
    final fp = Poly([Rational(b), Rational(2 * a)]);
    final f = Poly([Rational(c0), Rational(b), Rational(a)]);
    final expr = IntegralGeneratorsP1.polyText(f);
    final noC = IntegralGeneratorsP1.polyText(Poly([Rational(0), Rational(b), Rational(a)]));
    final asFp = IntegralGeneratorsP1.polyText(fp);
    final wrongC = IntegralGeneratorsP1.polyText(Poly([Rational(given), Rational(b), Rational(a)]));
    final signFlip = IntegralGeneratorsP1.polyText(Poly([Rational(-c0), Rational(b), Rational(a)]));
    final opts = [expr, noC, asFp, wrongC, signFlip];
    if (opts.toSet().length < 5) return null;
    return _item(
      'i13_point',
      'rec13_fx',
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}, f(${_n(p)})=${_n(given)}일 때 f(x)는?',
      opts,
      '적분하면 f(x)=$noC+C이고 f(${_n(p)})=${_n(given)}이므로 C=${_n(c0)}이에요. 따라서 f(x)=$expr예요.',
      {'unknown': c0, 'correctExpr': true},
    );
  }

  static IntegralItem? _rec13C(Random r) {
    final a = 1 + r.nextInt(3);
    final b = (r.nextInt(4) - 1);
    final p = r.nextBool() ? 0 : 1 + r.nextInt(2);
    final given = 1 + r.nextInt(6);
    final c0 = given - (a * p * p + b * p);
    if (!_plain(Rational(c0))) return null;
    final fp = Poly([Rational(b), Rational(2 * a)]);
    final wrong = <int>{given, a * p * p + b * p, -c0, c0 + 1, 0, b};
    wrong.remove(c0);
    if (wrong.length < 4) return null;
    return _item(
      'i13_point',
      'rec13_c',
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}, f(${_n(p)})=${_n(given)}일 때 적분상수 C의 값은?',
      [_n(c0), ...[for (final v in wrong.take(4)) _n(v)]],
      'f(x)=${IntegralGeneratorsP1.polyText(Poly([Rational(0), Rational(b), Rational(a)]))}+C에 f(${_n(p)})=${_n(given)}을 넣으면 C=${_n(c0)}이에요.',
      {'unknown': c0},
    );
  }

  static IntegralItem? _tangentMix(Random r) {
    final modes = [_tan13Val, _tan13Fx, _tan13Which];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _tan13Val(Random r) {
    final a = 1 + r.nextInt(3);
    final b = (1 + r.nextInt(3)) * (r.nextBool() ? 1 : -1);
    final p = r.nextInt(2);
    var q = p + 1 + r.nextInt(2);
    final y0 = r.nextInt(5) + 1;
    final c0 = y0 - (a * p * p + b * p);
    final val = a * q * q + b * q + c0;
    if (!_plain(Rational(val)) || val == y0) return null;
    final fp = Poly([Rational(b), Rational(2 * a)]);
    final wrong = _uniqueRationals(Rational(val), [
      Rational(y0),
      Rational(a * q * q + b * q),
      _defPoint(fp, q),
      Rational(val + y0),
      Rational(c0),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i13_tangent',
      'tan13_val',
      '곡선 y=f(x) 위의 임의의 점 (x,f(x))에서 접선의 기울기가 ${IntegralGeneratorsP1.polyText(fp)}이고, 곡선이 점 (${_n(p)},${_n(y0)})을 지날 때 f(${_n(q)})의 값은?',
      [_n(val), ...wrong.take(4).map(_num)],
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}이므로 적분한 뒤 점 (${_n(p)},${_n(y0)})을 대입하면 f(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _tan13Fx(Random r) {
    final a = 1 + r.nextInt(3);
    final b = (1 + r.nextInt(3)) * (r.nextBool() ? 1 : -1);
    final y0 = 1 + r.nextInt(4);
    // through (0,y0) so C=y0
    final c0 = y0;
    final fp = Poly([Rational(b), Rational(2 * a)]);
    final f = Poly([Rational(c0), Rational(b), Rational(a)]);
    final expr = IntegralGeneratorsP1.polyText(f);
    final noC = IntegralGeneratorsP1.polyText(Poly([Rational(0), Rational(b), Rational(a)]));
    final asFp = IntegralGeneratorsP1.polyText(fp);
    final flip = IntegralGeneratorsP1.polyText(Poly([Rational(-c0), Rational(b), Rational(a)]));
    final withC = '$noC+C';
    final opts = [expr, asFp, noC, flip, withC];
    if (opts.toSet().length < 5) return null;
    return _item(
      'i13_tangent',
      'tan13_fx',
      '곡선 y=f(x) 위의 임의의 점 (x,f(x))에서 접선의 기울기가 ${IntegralGeneratorsP1.polyText(fp)}이고, 곡선이 점 (0,${_n(y0)})을 지날 때 f(x)는?',
      opts,
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}이므로 f(x)=$noC+C이고 f(0)=C=${_n(y0)}이에요. 따라서 f(x)=$expr예요.',
      {'unknown': c0, 'correctExpr': true},
    );
  }

  static IntegralItem? _tan13Which(Random r) {
    final a = 1 + r.nextInt(3);
    final m = 2 * a;
    final b = (r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1);
    final y0 = 1 + r.nextInt(5);
    final fp = '${_linCoeff(m)}x${_signNum(b)}';
    final correct = 'f′(x)=$fp이고 f(0)=${_n(y0)}이다';
    final opts = [
      correct,
      'f′(x)=$fp이다',
      'f′(1)=${_n(m + b)}이고 f(0)=${_n(y0)}이다',
      '점 (1,${_n(y0)})에서 접선의 기울기가 ${_n(m + b)}이다',
      'f′(x)=$fp이고 f′(0)=${_n(b)}이다',
    ];
    if (opts.toSet().length < 5) return null;
    return _item(
      'i13_tangent',
      'tan13_which',
      '곡선 y=f(x) 위의 임의의 점 (x,f(x))에서 접선의 기울기가 $fp이다. 다음 중 함수 f를 하나로 정할 수 있는 것은?',
      opts,
      '도함수의 식과 한 점의 함숫값이 모두 있어야 적분상수 C가 정해져요.',
      {'unknown': 0, 'correctExpr': true},
    );
  }

  static String _linCoeff(int m) => m == 1 ? '' : m == -1 ? '−' : _n(m);
  static String _signNum(int b) => b > 0 ? '+$b' : '−${-b}';

  static IntegralItem? _extremaMix(Random r) {
    final modes = [_ext13Other, _ext13At, _ext13F0];
    return modes[r.nextInt(modes.length)](r);
  }

  // f'(x)=3x²-3a²=3(x-a)(x+a), max at -a, min at a, f=x³-3a²x+C
  // max - min = 4a³
  static IntegralItem? _ext13Other(Random r) {
    final a = 1 + r.nextInt(3);
    final askMax = r.nextBool();
    final known = (r.nextInt(9) - 4) * 2; // even-ish
    final delta = 4 * a * a * a;
    final other = askMax ? known + delta : known - delta;
    if (!_plain(Rational(other)) || other == known) return null;
    final fp = Poly([Rational(0), Rational(-3 * a * a), Rational(3)]);
    final stem = askMax
        ? 'f′(x)=${IntegralGeneratorsP1.polyText(fp)}이고 f의 극솟값은 ${_n(known)}이다. 극댓값은?'
        : 'f′(x)=${IntegralGeneratorsP1.polyText(fp)}이고 f의 극댓값은 ${_n(known)}이다. 극솟값은?';
    final wrong = <int>{known, other + delta, -other, known - delta, 0, a};
    wrong.remove(other);
    if (wrong.length < 4) return null;
    return _item(
      'i13_extrema',
      'ext13_other',
      stem,
      [_n(other), ...[for (final v in wrong.take(4)) _n(v)]],
      'f′의 부호는 양·음·양이라서 x=${_n(-a)}에서 극대, x=${_n(a)}에서 극소예요. 두 극값의 차는 ${_n(delta)}이므로 구하는 값은 ${_n(other)}이에요.',
      {'unknown': other},
    );
  }

  static IntegralItem? _ext13At(Random r) {
    final a = 1 + r.nextInt(4);
    final minV = r.nextInt(7) - 2;
    final fp = Poly([Rational(-6 * a), Rational(6)]);
    final c1 = minV + 3 * a * a;
    final f0 = c1;
    if (!_plain(Rational(f0)) || f0 == minV) return null;
    final wrong = <int>{minV, c1 - 3 * a * a, a, 3 * a * a, 0, minV + a};
    wrong.remove(f0);
    if (wrong.length < 4) return null;
    return _item(
      'i13_extrema',
      'ext13_at',
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}이고 f의 극솟값은 ${_n(minV)}이다. f(0)의 값은?',
      [_n(f0), ...[for (final v in wrong.take(4)) _n(v)]],
      'x=${_n(a)}에서 극소예요. f(x)=3x²−${_n(6 * a)}x+C에 f(${_n(a)})=${_n(minV)}을 넣으면 C=${_n(c1)}이므로 f(0)=${_n(f0)}이에요.',
      {'unknown': f0},
    );
  }

  static IntegralItem? _ext13F0(Random r) {
    // f'=6x-6c, ask f(t) after min given
    final c = 1 + r.nextInt(3);
    final minV = r.nextInt(5) - 1;
    final c0 = minV + 3 * c * c; // as above
    final t = c + 1 + r.nextInt(2);
    final val = 3 * t * t - 6 * c * t + c0;
    if (!_plain(Rational(val)) || val == minV) return null;
    final fp = Poly([Rational(-6 * c), Rational(6)]);
    final wrong = _uniqueRationals(Rational(val), [
      Rational(minV),
      Rational(3 * t * t - 6 * c * t),
      _defPoint(fp, t),
      Rational(c0),
      Rational(val + 1),
    ]);
    if (wrong.length < 4) return null;
    return _item(
      'i13_extrema',
      'ext13_f0',
      'f′(x)=${IntegralGeneratorsP1.polyText(fp)}이고 f의 극솟값은 ${_n(minV)}이다. f(${_n(t)})의 값은?',
      [_n(val), ...wrong.take(4).map(_num)],
      'x=${_n(c)}에서 극소이고 C=${_n(c0)}이므로 f(${_n(t)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _relationMix(Random r) {
    final modes = [_rel14Val, _rel14Cubic, _rel14Lin];
    return modes[r.nextInt(modes.length)](r);
  }

  // F=x f - (k/3)x³, f'=k x, f=(k/2)x²+C, C=f(0)
  static IntegralItem? _rel14Val(Random r) {
    final half = 1 + r.nextInt(4); // k/2
    final k = 2 * half;
    final c0 = 1 + r.nextInt(5);
    final q = 2 + r.nextInt(2);
    final val = half * q * q + c0;
    if (!_plain(Rational(val)) || val == c0) return null;
    final wrong = <int>{c0, half * q * q, k * q, val + c0, 2 * val};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_relation',
      'rel14_val',
      '다항함수 f의 한 부정적분 F가 F(x)=xf(x)−(${_n(k)}/3)x³을 만족하고 f(0)=${_n(c0)}일 때, f(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '양변을 미분하면 f′(x)=${_n(k)}x예요. f(0)=${_n(c0)}을 쓰면 f(x)=${_n(half)}x²+${_n(c0)}이고, f(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _rel14Cubic(Random r) {
    // F=x f - (k/4)x^4 + ..., f'=k x², need k divisible by 3: k=3,6,9, f=x³ or 2x³ or 3x³
    final m = 1 + r.nextInt(3);
    final k = 3 * m;
    final c0 = 1 + r.nextInt(4);
    final q = 2;
    final val = m * q * q * q + c0;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{c0, m * 8, val - c0, k, 2 * val};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_relation',
      'rel14_cubic',
      '다항함수 f의 한 부정적분 F가 F(x)=xf(x)−(${_n(k)}/4)x⁴을 만족하고 f(0)=${_n(c0)}일 때, f(2)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '양변을 미분하면 f′(x)=${_n(k)}x²예요. f(0)=${_n(c0)}을 쓰면 f(x)=${_n(m)}x³+${_n(c0)}이고, f(2)=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _rel14Lin(Random r) {
    // F=x f - (k/2)x², f'=k, f=k x+C
    final k = (1 + r.nextInt(5)) * (r.nextBool() ? 1 : -1);
    final c0 = 1 + r.nextInt(5);
    final q = 2 + r.nextInt(3);
    final val = k * q + c0;
    if (!_plain(Rational(val)) || val == c0) return null;
    final wrong = <int>{c0, k * q, k, val + k, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_relation',
      'rel14_lin',
      '다항함수 f의 한 부정적분 F가 F(x)=xf(x)−(${_n(k)}/2)x²을 만족하고 f(0)=${_n(c0)}일 때, f(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '양변을 미분하면 f′(x)=${_n(k)}예요. f(x)=${_n(k)}x+${_n(c0)}이므로 f(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _sumdiffMix(Random r) {
    final modes = [_sd14F, _sd14Sum, _sd14G];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _sd14F(Random r) {
    // S′=2a x+b, D′=2a x-b 이면 2f′=4a x, f=a x²+C
    final a = 1 + r.nextInt(3);
    final b = (r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1);
    final c0 = 1 + r.nextInt(4);
    final q = 2 + r.nextInt(2);
    final val = a * q * q + c0;
    if (!_plain(Rational(val))) return null;
    final sP = Poly([Rational(b), Rational(2 * a)]);
    final dP = Poly([Rational(-b), Rational(2 * a)]);
    final wrong = <int>{c0, a * q * q, val + b, 2 * val, _defPoint(sP, q).numerator};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_sumdiff',
      'sd14_f',
      '(f+g)′(x)=${IntegralGeneratorsP1.polyText(sP)}, (f−g)′(x)=${IntegralGeneratorsP1.polyText(dP)}, f(0)=${_n(c0)}일 때 f(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '두 식을 더하면 2f′(x)=${IntegralGeneratorsP1.polyText(Poly([Rational(0), Rational(4 * a)])) }이므로 f′(x)=${IntegralGeneratorsP1.polyText(Poly([Rational(0), Rational(2 * a)])) }예요. f(x)=${_n(a)}x²+${_n(c0)}이므로 f(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _sd14Sum(Random r) {
    final a = 1 + r.nextInt(3);
    final s0 = 2 + r.nextInt(5);
    final q = 2 + r.nextInt(2);
    final val = a * q * q + s0;
    if (!_plain(Rational(val))) return null;
    final sP = Poly([Rational(0), Rational(2 * a)]);
    final wrong = <int>{s0, a * q * q, 2 * val, val - s0, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final f0 = r.nextInt(s0 + 1);
    final g0 = s0 - f0;
    return _item(
      'i14_sumdiff',
      'sd14_sum',
      '(f+g)′(x)=${IntegralGeneratorsP1.polyText(sP)}, (f−g)′(x)=${IntegralGeneratorsP1.polyText(Poly([Rational(r.nextBool() ? 1 : -1), Rational(a)]))}, f(0)=${_n(f0)}, g(0)=${_n(g0)}일 때 f(${_n(q)})+g(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '합 S=f+g는 S′(x)=${IntegralGeneratorsP1.polyText(sP)}이고 S(0)=${_n(s0)}이므로 S(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _sd14G(Random r) {
    final a = 1 + r.nextInt(3);
    final c0 = 1 + r.nextInt(4);
    final q = 2 + r.nextInt(2);
    final val = a * q * q + c0;
    if (!_plain(Rational(val))) return null;
    // 2g' = S' - D' = (2a x + b) - (2a x - b) = 2b, so this is constant g. Better:
    // S'=2ax+b, D'=-2ax+b, then 2g'=S'-D'=4ax, g'=2ax, g=ax²+C
    final b = 1 + r.nextInt(3);
    final sP = Poly([Rational(b), Rational(2 * a)]);
    final dP = Poly([Rational(b), Rational(-2 * a)]);
    final wrong = <int>{c0, a * q * q, 2 * val, 0, b};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_sumdiff',
      'sd14_g',
      '(f+g)′(x)=${IntegralGeneratorsP1.polyText(sP)}, (f−g)′(x)=${IntegralGeneratorsP1.polyText(dP)}, g(0)=${_n(c0)}일 때 g(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '두 식을 빼면 2g′(x)=${IntegralGeneratorsP1.polyText(Poly([Rational(0), Rational(4 * a)])) }이므로 g(x)=${_n(a)}x²+${_n(c0)}이고 g(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pieceMix(Random r) {
    final modes = [_pc14Right, _pc14Far, _pc14Mid];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _pc14Right(Random r) {
    // left f'=2a x, f(0)=c, bound t=1, right f'=3b x²
    final a = 1 + r.nextInt(4);
    final b = 1 + r.nextInt(3);
    final c0 = 1 + r.nextInt(5);
    final t = 1;
    final leftAtT = a * t * t + c0;
    final c2 = leftAtT - b * t * t * t;
    final q = 2;
    final val = b * q * q * q + c2;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{c0, b * 8, leftAtT, val - c2, c0 + b * 8};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_piece',
      'pc14_right',
      '실수 전체에서 연속인 함수 f에 대하여 f(0)=${_n(c0)}이고, x<${_n(t)}에서 f′(x)=${_n(2 * a)}x, x>${_n(t)}에서 f′(x)=${_n(3 * b)}x²이다. f(2)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'x≤${_n(t)}에서 f(x)=${_n(a)}x²+${_n(c0)}이므로 f(${_n(t)})=${_n(leftAtT)}이에요. 오른쪽에서 연속 조건으로 C를 정하면 f(2)=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pc14Far(Random r) {
    final a = 1 + r.nextInt(3);
    final b = 1 + r.nextInt(3);
    final c0 = r.nextInt(4) + 1;
    final t = 2;
    final leftAtT = a * t * t + c0;
    // right f'=2b x, f=b x²+C2, C2=leftAtT-b t²
    final c2 = leftAtT - b * t * t;
    final q = 4;
    final val = b * q * q + c2;
    if (!_plain(Rational(val)) || val == c0) return null;
    final wrong = <int>{c0, b * 16, leftAtT, c0 + b * 16, val - c2};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_piece',
      'pc14_far',
      '실수 전체에서 연속인 함수 f에 대하여 f(0)=${_n(c0)}이고, x<${_n(t)}에서 f′(x)=${_n(2 * a)}x, x>${_n(t)}에서 f′(x)=${_n(2 * b)}x이다. f(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '왼쪽에서 f(${_n(t)})=${_n(leftAtT)}이고, 오른쪽 연속 조건으로 f(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pc14Mid(Random r) {
    final a = 2 + r.nextInt(3);
    final c0 = 1 + r.nextInt(4);
    final t = 1;
    final leftAtT = a * t * t + c0;
    // right f'=3x² => f=x³+C2, C2=leftAtT-1
    final c2 = leftAtT - 1;
    final val = 8 + c2; // f(2)
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{c0, 8, leftAtT, c0 + 8, val - 1};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14_piece',
      'pc14_mid',
      '실수 전체에서 연속인 함수 f에 대하여 f(0)=${_n(c0)}이고, x<1에서 f′(x)=${_n(2 * a)}x, x>1에서 f′(x)=3x²이다. f(2)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'f(1)=${_n(leftAtT)}이고, 오른쪽에서 C=${_n(c2)}이므로 f(2)=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _productMix(Random r) {
    final modes = [_pr14P, _pr14Sum, _pr14Swap];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _pr14P(Random r) {
    final a = 1 + r.nextInt(3);
    final b = r.nextInt(4) - 1;
    final c0 = 1 + r.nextInt(4);
    final q = 2 + r.nextInt(2);
    // P'=2a x + b, P=a x² + b x + c0
    final val = a * q * q + b * q + c0;
    if (!_plain(Rational(val)) || val == c0) return null;
    final pP = Poly([Rational(b), Rational(2 * a)]);
    final wrong = <int>{c0, a * q * q + b * q, _defPoint(pP, q).numerator, val + 1, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_product',
      'pr14_p',
      '(fg)′(x)=${IntegralGeneratorsP1.polyText(pP)}, (fg)(0)=${_n(c0)}일 때 (fg)(${_n(q)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'P(x)=fg를 적분하면 P(${_n(q)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pr14Sum(Random r) {
    // f=x+p, g=x², S'=1+2x, P'=3x²+2p x, f(0)=p, g(0)=0
    final p0 = 1 + r.nextInt(3);
    final qf = 2 + r.nextInt(2);
    final qg = 1 + r.nextInt(2);
    final val = (qf + p0) + (qg * qg);
    if (!_plain(Rational(val))) return null;
    final sP = Poly([Rational(1), Rational(2)]);
    final pP = Poly([Rational(0), Rational(2 * p0), Rational(3)]);
    final swapped = (qf * qf) + (qg + p0);
    final wrong = <int>{p0, qf + p0, swapped, val - p0, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_product',
      'pr14_sum',
      '(f+g)′(x)=${IntegralGeneratorsP1.polyText(sP)}, (fg)′(x)=${IntegralGeneratorsP1.polyText(pP)}, f(0)=${_n(p0)}, g(0)=0일 때 f(${_n(qf)})+g(${_n(qg)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'S(x)=x²+x+${_n(p0)}, P(x)=x³+${_n(p0)}x²이고 f(0)=${_n(p0)}이므로 f(x)=x+${_n(p0)}, g(x)=x²예요. 따라서 합은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pr14Swap(Random r) {
    final p0 = 1 + r.nextInt(3);
    final qf = 3;
    final qg = 1;
    final val = (qf + p0) + (qg * qg);
    final swapped = (qf * qf) + (qg + p0);
    if (val == swapped) return null;
    final sP = Poly([Rational(1), Rational(2)]);
    final pP = Poly([Rational(0), Rational(2 * p0), Rational(3)]);
    final wrong = <int>{p0, qf + p0, swapped, 0, qf * qf};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_product',
      'pr14_swap',
      '(f+g)′(x)=${IntegralGeneratorsP1.polyText(sP)}, (fg)′(x)=${IntegralGeneratorsP1.polyText(pP)}, f(0)=${_n(p0)}, g(0)=0일 때 f(3)+g(1)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'f(x)=x+${_n(p0)}, g(x)=x²이므로 f(3)+g(1)=${_n(val)}이에요.  오답 분석 — ${_n(swapped)} : f와 g를 뒤바꿔 구한 값이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _eqnMix(Random r) {
    final modes = [_fe14K, _fe14Add, _fe14Pt];
    return modes[r.nextInt(modes.length)](r);
  }

  // f(x+y)=f(x)+f(y)+k xy, f'(0)=m, f=(k/2)x² + m x, ask f(a)
  static IntegralItem? _fe14K(Random r) {
    final half = 1 + r.nextInt(4);
    final k = 2 * half;
    final m = 1 + r.nextInt(5);
    final a = 2;
    final val = half * a * a + m * a;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{m * a, half * a * a, 2 * val, m, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_eqn',
      'fe14_k',
      '미분가능한 함수 f가 f(x+y)=f(x)+f(y)+${_n(k)}xy를 만족하고 f′(0)=${_n(m)}일 때, f(2)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'x=y=0을 넣으면 f(0)=0이에요. f′(x)=${_n(m)}+${_n(k)}x이므로 f(x)=${_n(half)}x²+${_n(m)}x이고, f(2)=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _fe14Add(Random r) {
    final m = 1 + r.nextInt(6);
    final a = 2 + r.nextInt(2);
    final val = m * a;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{0, m, a, m * a * a, 2 * val};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_eqn',
      'fe14_add',
      '미분가능한 함수 f가 f(x+y)=f(x)+f(y)를 만족하고 f′(0)=${_n(m)}일 때, f(${_n(a)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'f(0)=0이고 f′(x)=${_n(m)}이므로 f(x)=${_n(m)}x예요. 따라서 f(${_n(a)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _fe14Pt(Random r) {
    final half = 1 + r.nextInt(3);
    final k = 2 * half;
    final m = 1 + r.nextInt(4);
    final a = 1 + r.nextInt(3);
    final val = half * a * a + m * a;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{m * a, half * a * a, m, 0, 2 * half * a * a};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_eqn',
      'fe14_pt',
      '미분가능한 함수 f가 f(x+y)=f(x)+f(y)+${_n(k)}xy를 만족하고 f′(0)=${_n(m)}일 때, f(${_n(a)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'f′(x)=${_n(m)}+${_n(k)}x이므로 f(${_n(a)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _nestedMix(Random r) {
    final modes = [_nk14F1, _nk14F0, _nk14AskK];
    return modes[r.nextInt(modes.length)](r);
  }

  // f'=p x + q k, k=f(1), f(0)=c, p even
  static IntegralItem? _nk14F1(Random r) {
    final half = 1 + r.nextInt(3); // p/2
    final p = 2 * half;
    final q = 2;
    final c0 = r.nextInt(4) + 1;
    // f= half x² + q k x + c0, f(1)=half+q k+c0=k => half+c0=k(1-q)= -k => k=-(half+c0)
    final k = -(half + c0);
    final val = half * 4 + q * k * 2 + c0;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{c0, k, half * 4 + c0, val - c0, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_nested',
      'nk14_f1',
      'f′(x)=${_n(p)}x+${_n(q)}f(1), f(0)=${_n(c0)}일 때 f(2)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'k=f(1)로 놓고 적분한 뒤 x=1을 넣으면 k=${_n(k)}이에요. 따라서 f(2)=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _nk14F0(Random r) {
    // f'=6x + f(0), f(1)=given
    final given = 3 + 2 * r.nextInt(8); // odd so (given-3) even
    // f=3x² + c x + c, f(1)=3+2c=given, c=(given-3)/2 need even given-3
    if ((given - 3) % 2 != 0) return null;
    final c = (given - 3) ~/ 2;
    final val = 3 * 4 + c * 2 + c; // f(2)
    if (!_plain(Rational(val)) || val == given) return null;
    final wrong = <int>{given, 12, 12 + c, given * 2, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_nested',
      'nk14_f0',
      '다항함수 f가 f′(x)=6x+f(0), f(1)=${_n(given)}를 만족할 때, f(2)의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'c=f(0)으로 놓으면 f(x)=3x²+cx+c이고 f(1)=3+2c=${_n(given)}에서 c=${_n(c)}이에요. 따라서 f(2)=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _nk14AskK(Random r) {
    final half = 1 + r.nextInt(3);
    final p = 2 * half;
    final q = 2;
    final c0 = 1 + r.nextInt(4);
    final k = -(half + c0);
    if (!_plain(Rational(k))) return null;
    final wrong = <int>{c0, -c0, half + c0, 0, k + 1};
    wrong.remove(k);
    if (wrong.length < 4) return null;
    return _item(
      'i14a_nested',
      'nk14_askk',
      'f′(x)=${_n(p)}x+${_n(q)}f(1), f(0)=${_n(c0)}일 때 f(1)의 값은?',
      [_n(k), ...[for (final v in wrong.take(4)) _n(v)]],
      'k=f(1)로 놓고 적분한 뒤 x=1을 대입하면 k=${_n(k)}이에요.',
      {'unknown': k},
    );
  }

  static IntegralItem? _pw15Mix(Random r) {
    final modes = [_pw15Two, _pw15Const, _pw15Triple];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _pw15Two(Random r) {
    final a = 1 + r.nextInt(6);
    final b = 1 + r.nextInt(6);
    final t = 1 + r.nextInt(4);
    // ∫_0^t a + ∫_t^{2t} b = a t + b t
    final val = (a + b) * t;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{a * t, b * t, (a + b) * 2 * t, a + b, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_piece',
      'pw15_two',
      '함수 f가 0≤x<${_n(t)}에서 f(x)=${_n(a)}, ${_n(t)}≤x≤${_n(2 * t)}에서 f(x)=${_n(b)}일 때, ∫₀^{${_n(2 * t)}} f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '구간을 나눠 더하면 ${_n(a)}·${_n(t)}+${_n(b)}·${_n(t)}=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pw15Const(Random r) {
    final a = 2 + r.nextInt(5);
    final p = 1 + r.nextInt(3);
    final t = 2;
    // 0..t : p x, t..2t : a, val = p t²/2 + a t
    if (p % 2 != 0) {
      // keep p even so t²/2 integer when t=2: p*2 is always int
    }
    final val = p * t * t ~/ 2 + a * t;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{p * t * t ~/ 2, a * t, p * t + a * t, a * 2 * t, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_piece',
      'pw15_const',
      '함수 f가 0≤x<${_n(t)}에서 f(x)=${_n(p)}x, ${_n(t)}≤x≤${_n(2 * t)}에서 f(x)=${_n(a)}일 때, ∫₀^{${_n(2 * t)}} f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '∫₀^{${_n(t)}} ${_n(p)}x dx + ${_n(a)}·${_n(t)}=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pw15Triple(Random r) {
    final a = 1 + r.nextInt(4);
    final b = 2 + r.nextInt(4);
    final c = 1 + r.nextInt(4);
    // 0-1 a, 1-2 b, 2-3 c
    final val = a + b + c;
    final wrong = <int>{a + b, b + c, 3 * a, a * b * c, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_piece',
      'pw15_triple',
      '함수 f가 0≤x<1에서 f(x)=${_n(a)}, 1≤x<2에서 f(x)=${_n(b)}, 2≤x≤3에서 f(x)=${_n(c)}일 때, ∫₀³ f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '세 구간의 넓이를 더하면 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ab15Mix(Random r) {
    final modes = [_ab15Lin, _ab15Wide, _ab15Quad];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _ab15Lin(Random r) {
    final m = 1 + r.nextInt(5);
    final a = 1 + r.nextInt(8);
    final val = m * a * a;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{0, 2 * a, 2 * val, a, m * a, val + m};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final body = m == 1 ? '|x|' : '|${_n(m)}x|';
    final inner = m == 1 ? 'x' : '${_n(m)}x';
    return _item(
      'i15_abs',
      'ab15_lin',
      '∫_{−${_n(a)}}^{${_n(a)}} $body dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '원점을 기준으로 나눠 더하면 2∫₀^{${_n(a)}} $inner dx=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ab15Wide(Random r) {
    final a = 1 + r.nextInt(8);
    final b = a + 1 + r.nextInt(8);
    // ∫_{-a}^{b} |x| dx = (a²+b²)/2
    if ((a * a + b * b) % 2 != 0) return null;
    final val = (a * a + b * b) ~/ 2;
    if (!_plain(Rational(val))) return null;
    final mid = (b * b - a * a) % 2 == 0 ? (b * b - a * a) ~/ 2 : (b * b - a * a);
    final wrong = <int>{0, a * a, b * b, mid, a + b};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_abs',
      'ab15_wide',
      '∫_{−${_n(a)}}^{${_n(b)}} |x| dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '0을 기준으로 나눠 ∫_{−${_n(a)}}^{0} (−x) dx + ∫₀^{${_n(b)}} x dx=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ab15Quad(Random r) {
    final c = 1 + r.nextInt(8);
    final left = r.nextInt(3); // 0,1,2
    final right = c + 1 + r.nextInt(6);
    // ∫_{left}^{right} |x-c| dx = (c-left)²/2 + (right-c)²/2
    if (((c - left) * (c - left) + (right - c) * (right - c)) % 2 != 0) return null;
    final val = ((c - left) * (c - left) + (right - c) * (right - c)) ~/ 2;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{0, (right - left) * c, right - left, (c - left) * (c - left), val + c};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final lower = left == 0 ? '∫₀' : '∫_{${_n(left)}}';
    return _item(
      'i15_abs',
      'ab15_quad',
      '$lower^{${_n(right)}} |x−${_n(c)}| dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'x=${_n(c)}에서 꺾이므로 두 넓이 ${_n(c - left)}²/2+${_n(right - c)}²/2=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _eo15Mix(Random r) {
    final modes = [_eo15Poly, _eo15OddPlus, _eo15EvenPlus];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _eo15Poly(Random r) {
    // even kx²+c; 2(k a³/3 + c a) integer when k*a³ % 3 == 0
    final a = 1 + r.nextInt(5);
    final k = (a % 3 == 0) ? (1 + r.nextInt(4)) : 3 * (1 + r.nextInt(2));
    final c = 1 + r.nextInt(6);
    final val = 2 * (k * a * a * a ~/ 3 + c * a);
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{0, val ~/ 2, 2 * c * a, a * a, 2 * val};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_evenodd',
      'eo15_poly',
      '∫_{−${_n(a)}}^{${_n(a)}} (${_n(k)}x²+${_n(c)}) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '${_n(k)}x²+${_n(c)}는 짝함수이므로 2∫₀^{${_n(a)}} (${_n(k)}x²+${_n(c)}) dx=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _eo15OddPlus(Random r) {
    final a = 2 + r.nextInt(3);
    final c = 1 + r.nextInt(5);
    // odd + even: x³ + c, from -a to a = 2 c a
    final val = 2 * c * a;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{0, c * a, 2 * a * a * a, val + a * a * a, a};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_evenodd',
      'eo15_oddplus',
      '∫_{−${_n(a)}}^{${_n(a)}} (x³+${_n(c)}) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'x³은 홀함수, 상수는 짝함수이므로 홀함수 부분은 0이고 2∫₀^{${_n(a)}} ${_n(c)} dx=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _eo15EvenPlus(Random r) {
    final a = 1 + r.nextInt(6);
    final k = 1 + r.nextInt(8);
    // 2x + k (odd + even) on [-a,a] = 2 k a
    final val = 2 * k * a;
    final wrong = <int>{0, 2 * a * a, k * a, val + 2 * a * a, k};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_evenodd',
      'eo15_evenplus',
      '∫_{−${_n(a)}}^{${_n(a)}} (2x+${_n(k)}) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '2x는 홀함수이므로 적분은 0이고, 상수항만 남아 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pd15Mix(Random r) {
    final modes = [_pd15Mult, _pd15Shift, _pd15One];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _pd15Mult(Random r) {
    final one = 3 + r.nextInt(6);
    final n = 2 + r.nextInt(3);
    final val = n * one;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{one, n, val + one, 0, n * n};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_period',
      'pd15_mult',
      '주기가 2인 함수 f가 ∫₀² f(x) dx=${_n(one)}을 만족할 때, ∫₀^{${_n(2 * n)}} f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '한 주기 적분이 ${_n(one)}이므로 ${_n(n)}주기분은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pd15Shift(Random r) {
    final one = 4 + r.nextInt(8);
    final start = 1 + r.nextInt(4);
    final val = one;
    final wrong = <int>{0, 2 * one, start * one, one + start, 2 * start};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_period',
      'pd15_shift',
      '주기가 3인 함수 f가 ∫₀³ f(x) dx=${_n(one)}을 만족할 때, ∫_{${_n(start)}}^{${_n(start + 3)}} f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '한 주기 길이의 적분은 어디서 시작해도 ${_n(one)}으로 같아요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _pd15One(Random r) {
    final one = 2 + r.nextInt(12);
    final n = 2 + r.nextInt(6);
    final val = n * one;
    final wrong = <int>{one, n, 2 * one, 0, n + one};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15_period',
      'pd15_one',
      '주기가 1인 함수 f가 ∫₀¹ f(x) dx=${_n(one)}을 만족할 때, ∫₀^{${_n(n)}} f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '한 주기 적분이 ${_n(one)}이므로 ${_n(n)}주기분은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }


  static IntegralItem? _abskMix(Random r) {
    final modes = [_ak15MinK, _ak15MinV, _ak15BigK];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _ak15MinK(Random r) {
    final half = 2 + r.nextInt(6);
    final L = 2 * half;
    final val = half;
    final wrong = <int>{0, 1, L, L - 1, half ~/ 2, half + 1, 2 * half};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_absk',
      'ak15_mink',
      '0≤k≤${_n(L)}일 때 ∫_{0}^{${_n(L)}}|x−k| dx의 값을 최소로 하는 k의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '적분값은 (k−${_n(half)})²+${_n(half * half)}이므로, k=${_n(val)}에서 최소예요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ak15MinV(Random r) {
    final half = 2 + r.nextInt(6);
    final L = 2 * half;
    final val = half * half;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{half, L, 2 * val, L * L, 0, val + half};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_absk',
      'ak15_minv',
      '0≤k≤${_n(L)}일 때 ∫_{0}^{${_n(L)}}|x−k| dx의 최솟값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '적분값은 (k−${_n(half)})²+${_n(val)}이므로 최솟값은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ak15BigK(Random r) {
    final half = 3 + r.nextInt(5);
    final d = 1 + r.nextInt(half - 1);
    final L = 2 * half;
    final given = half * half + d * d;
    final val = half + d;
    if (!_plain(Rational(val)) || val == L) return null;
    final small = half - d;
    final wrong = <int>{small, half, L, given, 0, val + d};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_absk',
      'ak15_bigk',
      '0≤k≤${_n(L)}이고 ∫_{0}^{${_n(L)}}|x−k| dx=${_n(given)}일 때, 가능한 k의 값 중 큰 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '적분값은 (k−${_n(half)})²+${_n(half * half)}이에요. 이것이 ${_n(given)}이면 k=${_n(val)} 또는 k=${_n(small)}이고, 큰 값은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _symperMix(Random r) {
    final modes = [_ep15Even, _ep15Odd, _ep15Lin];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _ep15Even(Random r) {
    final half = 2 + r.nextInt(5);
    final T = 2 * half;
    final s = 2 + r.nextInt(8);
    final nPer = 2 + r.nextInt(3);
    final one = 2 * s;
    final val = nPer * one;
    if (!_plain(Rational(val))) return null;
    final a = r.nextInt(half + 1);
    final b = a + nPer * T;
    final wrong = <int>{s, one, nPer * s, b - a, 2 * val};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_symper',
      'ep15_even',
      '연속함수 f가 f(−x)=f(x), f(x+${_n(T)})=f(x)를 만족하고 ∫_{0}^{${_n(half)}}f(x) dx=${_n(s)}일 때, ∫_{${_n(a)}}^{${_n(b)}}f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '짝함수이므로 한 주기 적분값은 ${_n(one)}이에요. 구하는 구간의 길이는 ${_n(nPer * T)}이므로 ${_n(nPer)}주기이고, 값은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ep15Odd(Random r) {
    final half = 2 + r.nextInt(5);
    final T = 2 * half;
    final s = 1 + r.nextInt(9);
    final nPer = 1 + r.nextInt(4);
    final a = 1 + r.nextInt(half);
    final b = a + nPer * T;
    const val = 0;
    final wrong = <int>{s, 2 * s, nPer * s, 2 * nPer * s, b - a, T};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_symper',
      'ep15_odd',
      '연속함수 f가 f(−x)=−f(x), f(x+${_n(T)})=f(x)를 만족하고 ∫_{0}^{${_n(half)}}f(x) dx=${_n(s)}일 때, ∫_{${_n(a)}}^{${_n(b)}}f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '홀함수이므로 한 주기 적분값은 0이에요. 구하는 구간은 ${_n(nPer)}주기이므로 값은 0이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ep15Lin(Random r) {
    final g = 1 + r.nextInt(6);
    final b = 2 + r.nextInt(4);
    final val = g * b * b;
    if (!_plain(Rational(val)) || val == g) return null;
    final c = 2 * g;
    final wrong = <int>{g, g * b, c, b * b, c * b};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_symper',
      'ep15_lin',
      '미분가능한 함수 f가 f(x+y)=f(x)+f(y)를 만족하고 ∫_{0}^{1}f(x) dx=${_n(g)}일 때, ∫_{0}^{${_n(b)}}f(x) dx의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'f(x)=cx이고 ∫_{0}^{1}cx dx=(c)/(2)=${_n(g)}이므로 c=${_n(c)}예요. 따라서 ∫_{0}^{${_n(b)}}${_n(c)}x dx=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _minfnMix(Random r) {
    final modes = [_mn15Right, _mn15Both, _mn15Part];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _mn15Right(Random r) {
    final a = 1 + r.nextInt(5);
    final q = 3 * (1 + r.nextInt(3)); // 3,6,9 so q³/3 integer, cap value
    final val = q * q * q ~/ 3;
    if (!_plain(Rational(val))) return null;
    final end = a + q;
    final wrong = <int>{a, q, 2 * val, q * q, a * q};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_minfn',
      'mn15_right',
      'g(t)=min_{0≤x≤${_n(a)}}(x−t)²일 때, ∫_{0}^{${_n(end)}}g(t) dt의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '0≤t≤${_n(a)}에서 g=0, t≥${_n(a)}에서 g=(t−${_n(a)})²이에요. ∫_{${_n(a)}}^{${_n(end)}}(t−${_n(a)})² dt=∫_{0}^{${_n(q)}}u² du=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _mn15Both(Random r) {
    final a = 1 + r.nextInt(5);
    var p = 1 + r.nextInt(6);
    var q = 1 + r.nextInt(6);
    if ((p * p * p + q * q * q) % 3 != 0) return null;
    final val = (p * p * p + q * q * q) ~/ 3;
    if (!_plain(Rational(val))) return null;
    final lo = -p;
    final hi = a + q;
    final wrong = <int>{a, p + q, 2 * val, p * p, q * q};
    if ((p * p * p) % 3 == 0) wrong.add(p * p * p ~/ 3);
    if ((q * q * q) % 3 == 0) wrong.add(q * q * q ~/ 3);
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_minfn',
      'mn15_both',
      'g(t)=min_{0≤x≤${_n(a)}}(x−t)²일 때, ∫_{${_n(lo)}}^{${_n(hi)}}g(t) dt의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '왼쪽에서 ∫_{${_n(lo)}}^{0}t² dt, 오른쪽에서 ∫_{${_n(a)}}^{${_n(hi)}}(t−${_n(a)})² dt를 더하면 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _mn15Part(Random r) {
    final a = 2 + r.nextInt(4);
    final p = 1 + r.nextInt(5);
    final q = 1 + r.nextInt(5);
    if ((p * p * p + q * q * q) % 3 != 0) return null;
    final val = (p * p * p + q * q * q) ~/ 3;
    if (!_plain(Rational(val))) return null;
    final lo = -p;
    final hi = a + q;
    final wrong = <int>{a, p, q, 2 * val, p + q};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i15a_minfn',
      'mn15_part',
      'g(t)=min_{0≤x≤${_n(a)}}(x−t)²일 때, ∫_{${_n(lo)}}^{${_n(hi)}}g(t) dt의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '구간 안에서는 g=0이고, 왼쪽 길이 ${_n(p)}와 오른쪽 길이 ${_n(q)}의 u² 적분을 더하면 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _fixedMix(Random r) {
    final modes = [_fx16Val, _fx16K, _fx16Quad];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _fx16Val(Random r) {
    final a = r.nextInt(3);
    const length = 2;
    final b = a + length;
    final p = 1 + r.nextInt(6);
    var q = r.nextInt(9) - 4;
    if (q == 0) q = 1;
    final ig = 2 * p * (a + 1) + 2 * q;
    final k = -ig;
    final cChoices = <int>[for (final c in [0, 1, 2, 3, 4]) if (c != a) c];
    final c = cChoices[r.nextInt(cChoices.length)];
    final val = p * c + q + k;
    if (!_plain(Rational(k)) || !_plain(Rational(val))) return null;
    final zeroVal = p * c + q;
    final wrong = <int>{zeroVal, k, -val, val + p, val - p, 2 * val, p + q, 0};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final g = _lin('${_linCoeff(p)}x', q);
    return _item(
      'i16_fixed',
      'fx16_val',
      '연속함수 f가 f(x)=$g+∫_{${_n(a)}}^{${_n(b)}} f(t) dt를 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'k=∫_{${_n(a)}}^{${_n(b)}} f(t) dt로 놓으면 f(x)=$g+k예요. 같은 구간에 다시 적분하면 k=${_n(k)}이고, f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _fx16K(Random r) {
    final a = r.nextInt(3);
    const length = 2;
    final b = a + length;
    final p = 1 + r.nextInt(6);
    var q = r.nextInt(9) - 4;
    if (q == 0) q = -1;
    final ig = 2 * p * (a + 1) + 2 * q;
    final k = -ig;
    if (!_plain(Rational(k))) return null;
    final wrong = <int>{-k, k + p, k - p, ig, 0, 2 * k, q, p};
    wrong.remove(k);
    if (wrong.length < 4) return null;
    final g = _lin('${_linCoeff(p)}x', q);
    return _item(
      'i16_fixed',
      'fx16_k',
      '연속함수 f가 f(x)=$g+∫_{${_n(a)}}^{${_n(b)}} f(t) dt를 만족할 때, ∫_{${_n(a)}}^{${_n(b)}} f(t) dt의 값은?',
      [_n(k), ...[for (final v in wrong.take(4)) _n(v)]],
      '적분값을 상수 k로 놓고 같은 구간에 다시 적분하면 k=${_n(k)}이에요.',
      {'unknown': k},
    );
  }

  static IntegralItem? _fx16Quad(Random r) {
    final a = r.nextBool() ? 0 : 1;
    const length = 2;
    final b = a + length;
    final p = 3 * (1 + r.nextInt(2));
    var q = r.nextInt(7) - 3;
    if (q == 0) q = 2;
    final ig = (2 * p * (a * a + 2 * a) + (8 * p) ~/ 3) + q * length;
    final k = -ig;
    final c = a == 0 ? 2 : 0;
    final val = p * c * c + q + k;
    if (!_plain(Rational(k)) || !_plain(Rational(val))) return null;
    final zeroVal = p * c * c + q;
    final wrong = <int>{zeroVal, k, -val, val + p, 0, 2 * val, p + q};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final g = _lin('${_linCoeff(p)}x²', q);
    return _item(
      'i16_fixed',
      'fx16_quad',
      '연속함수 f가 f(x)=$g+∫_{${_n(a)}}^{${_n(b)}} f(t) dt를 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'k로 놓고 같은 구간에 다시 적분하면 k=${_n(k)}이고, f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _coeffMix(Random r) {
    final modes = [_cf16X, _cf16X2, _cf16Lin];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _cf16X(Random r) {
    final p = 1 + r.nextInt(6);
    final wide = r.nextBool();
    late final int k, c, val, b;
    if (wide) {
      b = 2;
      k = -2 * p;
      c = r.nextBool() ? 1 : 0;
      val = p + k * c;
    } else {
      b = 1;
      k = 2 * p;
      c = r.nextBool() ? 1 : 2;
      val = p + k * c;
    }
    if (!_plain(Rational(k)) || !_plain(Rational(val))) return null;
    final wrong = <int>{p, k, -val, val + p, 0, 2 * p, p * (c == 0 ? 1 : c)};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i16_coeff',
      'cf16_x',
      '연속함수 f가 f(x)=${_n(p)}+x∫_{0}^{${_n(b)}} f(t) dt를 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'k=∫_{0}^{${_n(b)}} f(t) dt로 놓으면 f(x)=${_n(p)}+kx예요. 다시 적분하면 k=${_n(k)}이고, f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _cf16X2(Random r) {
    final m = 1 + r.nextInt(4);
    final p = 4 * m;
    final k = 3 * m;
    final c = 2;
    final val = p * c + k * c * c;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{p * c, k, val - k, 2 * val, p, 0, k * c};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i16_coeff',
      'cf16_x2',
      '연속함수 f가 f(x)=${_linCoeff(p)}x+x²∫_{0}^{1} f(t) dt를 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'k로 놓으면 f(x)=${_linCoeff(p)}x+kx²예요. ∫_{0}^{1} (${_linCoeff(p)}t+kt²) dt=(${_n(p)})/(2)+(k)/(3)이므로 k=${_n(k)}이고, f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _cf16Lin(Random r) {
    final p = 2 * (1 + r.nextInt(5));
    final k = -p ~/ 2;
    final c = 1 + r.nextInt(2);
    final val = p * c + (2 * c + 1) * k;
    if (!_plain(Rational(k)) || !_plain(Rational(val))) return null;
    final wrong = <int>{p * c, k, -val, p, 0, 2 * k, val - k};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i16_coeff',
      'cf16_lin',
      '연속함수 f가 f(x)=${_linCoeff(p)}x+(2x+1)∫_{0}^{1} f(t) dt를 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'k로 놓으면 f(x)=${_linCoeff(p)}x+(2x+1)k예요. 다시 적분하면 k=${_n(k)}이고, f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _boundMix(Random r) {
    final modes = [_bd16G0, _bd16Coeff, _bd16Flip];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _bd16G0(Random r) {
    final a = r.nextInt(3);
    final p = 1 + r.nextInt(3);
    var q = r.nextInt(7) - 3;
    if (q == 0) q = 1;
    var s = r.nextInt(7) - 3;
    if (s == 0) s = -1;
    final cChoices = <int>[for (final c in [-1, 0, 1, 2, 3, 4]) if (c != a) c];
    final c = cChoices[r.nextInt(cChoices.length)];
    final val = 3 * p * c * c + 2 * q * c + s;
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{-val, val + 2 * q, 3 * p * c * c, s, 0, 2 * val, val - s};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final constV = -p * a * a * a - q * a * a - s * a;
    final g = _poly3(p, q, s, constV);
    return _item(
      'i16_bound',
      'bd16_g0',
      '연속함수 f가 ∫_{${_n(a)}}^{x} f(t) dt=$g를 모든 실수 x에서 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'G(${_n(a)})=0은 이미 성립해요. 양변을 미분하면 f(x)=${_poly2(3 * p, 2 * q, s)}이고, f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _bd16Coeff(Random r) {
    final a = <int>[1, 2, -1][r.nextInt(3)];
    final m = 1 + r.nextInt(4);
    final d = a * m;
    final alpha = a + m;
    final cChoices = <int>[for (final c in [0, 1, 2, 3, -1]) if (c != a) c];
    final c = cChoices[r.nextInt(cChoices.length)];
    final val = 3 * c * c - 2 * alpha * c + d;
    if (!_plain(Rational(val)) || !_plain(Rational(alpha))) return null;
    final wrong = <int>{-val, val + 2 * alpha, 3 * c * c, d, 0, 2 * val};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final g = _poly3(1, -alpha, d, 0);
    return _item(
      'i16_bound',
      'bd16_coeff',
      '연속함수 f가 ∫_{${_n(a)}}^{x} f(t) dt=$g를 모든 실수 x에서 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'x=${_n(a)}를 넣으면 미정계수는 ${_n(alpha)}예요. 양변을 미분하면 f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _bd16Flip(Random r) {
    // ∫_x^b f = G, G(b)=0, f=-G'
    final b = 1 + r.nextInt(3);
    final p = 1 + r.nextInt(3);
    var q = r.nextInt(7) - 3;
    if (q == 0) q = 2;
    var s = r.nextInt(7) - 3;
    if (s == 0) s = 1;
    final constV = -p * b * b * b - q * b * b - s * b;
    final cChoices = <int>[for (final c in [0, 1, 2, 3, -1]) if (c != b) c];
    final c = cChoices[r.nextInt(cChoices.length)];
    // G'=3p x²+2q x+s, f=-G'
    final val = -(3 * p * c * c + 2 * q * c + s);
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{-val, val + s, 3 * p * c * c, 0, 2 * val, s};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    final g = _poly3(p, q, s, constV);
    return _item(
      'i16_bound',
      'bd16_flip',
      '연속함수 f가 ∫_{x}^{${_n(b)}} f(t) dt=$g를 모든 실수 x에서 만족할 때, f(${_n(c)})의 값은?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '아래끝이 x이므로 양변을 미분하면 −f=G′이에요. x=${_n(b)}를 넣으면 오른쪽이 0이 되어 조건과 맞아요. f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ext17Mix(Random r) {
    final modes = [_ex17Sum, _ex17Max, _ex17Min];
    return modes[r.nextInt(modes.length)](r);
  }

  static int? _fx17At(int x, int a, int c, int p, int q) {
    int g6(int u) =>
        2 * c * u * u * u - 3 * c * (p + q) * u * u + 6 * c * p * q * u;
    final d = g6(x) - g6(a);
    if (d % 6 != 0) return null;
    return d ~/ 6;
  }

  static IntegralItem? _ex17Build(Random r, String modeId, String ask, int Function(int fp, int fq, int mx, int mn) pick) {
    final c = <int>[-3, -2, -1, 1, 2, 3][r.nextInt(6)];
    final roots = <int>[-2, -1, 0, 1, 2, 3, 4, 5, 6];
    final p0 = roots[r.nextInt(roots.length)];
    var q0 = roots[r.nextInt(roots.length)];
    if (q0 == p0) q0 = p0 + (p0 >= 4 ? -2 : 2);
    final p = p0 < q0 ? p0 : q0;
    final q = p0 < q0 ? q0 : p0;
    final a = <int>[-1, 0, 1, 2][r.nextInt(4)];
    final fp = _fx17At(p, a, c, p, q);
    final fq = _fx17At(q, a, c, p, q);
    if (fp == null || fq == null) return null;
    if (!_plain(Rational(fp)) || !_plain(Rational(fq)) || fp == fq) return null;
    final mx = c > 0 ? fp : fq;
    final mn = c > 0 ? fq : fp;
    final val = pick(fp, fq, mx, mn);
    if (!_plain(Rational(val))) return null;
    final g = _poly2(c, -c * (p + q), c * p * q).replaceAll('x', 't');
    final wrong = <int>{0, -val, fp, fq, mx, mn, val + p, val - q, 2 * val, -mx, -mn, a, p, q};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i17_ext',
      modeId,
      'F(x)=∫_{${_n(a)}}^{x}($g) dt의 $ask?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      'F′(x)=${_poly2(c, -c * (p + q), c * p * q)}이고, 극댓값은 ${_n(mx)}, 극솟값은 ${_n(mn)}이에요. 묻는 값은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _ex17Sum(Random r) =>
      _ex17Build(r, 'ex17_sum', '극댓값과 극솟값의 합은', (fp, fq, mx, mn) => fp + fq);

  static IntegralItem? _ex17Max(Random r) =>
      _ex17Build(r, 'ex17_max', '극댓값은', (fp, fq, mx, mn) => mx);

  static IntegralItem? _ex17Min(Random r) =>
      _ex17Build(r, 'ex17_min', '극솟값은', (fp, fq, mx, mn) => mn);

  static IntegralItem? _mm17Mix(Random r) {
    final modes = [_mm17Max, _mm17Min, _mm17Sum];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _mm17Build(Random r, String modeId, String ask, int Function(int mx, int mn) pick) {
    final s = 1 + r.nextInt(5);
    final R = s + 1 + r.nextInt(4);
    final k = <int>[-4, -2, 2, 4][r.nextInt(4)];
    // F(x)=k(sx−x²/2), k even so values are integers.
    int fAt(int x) => k * s * x - k * x * x ~/ 2;
    final f0 = fAt(0);
    final fs = fAt(s);
    final fR = fAt(R);
    final mx = [f0, fs, fR].reduce((a, b) => a > b ? a : b);
    final mn = [f0, fs, fR].reduce((a, b) => a < b ? a : b);
    final val = pick(mx, mn);
    if (!_plain(Rational(val))) return null;
    final g = _poly2(0, -k, k * s).replaceAll('x', 't');
    final wrong = <int>{0, -val, f0, fs, fR, mx, mn, val + s, 2 * val, R, s, -mx};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i17_mm',
      modeId,
      'F(x)=∫_{0}^{x}($g) dt의 구간 [0,${_n(R)}]에서 $ask?',
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '내부 후보는 x=${_n(s)}이에요. F(0)=${_n(f0)}, F(${_n(s)})=${_n(fs)}, F(${_n(R)})=${_n(fR)}을 비교하면 묻는 값은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _mm17Max(Random r) =>
      _mm17Build(r, 'mm17_max', '최댓값은', (mx, mn) => mx);

  static IntegralItem? _mm17Min(Random r) =>
      _mm17Build(r, 'mm17_min', '최솟값은', (mx, mn) => mn);

  static IntegralItem? _mm17Sum(Random r) =>
      _mm17Build(r, 'mm17_sum', '최댓값과 최솟값의 합은', (mx, mn) => mx + mn);

  static IntegralItem? _lim17Mix(Random r) {
    final modes = [_lm17Lin, _lm17H, _lm17Den];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _lm17FromG(Random r, String modeId, String stem, int val, List<int> extraWrong) {
    if (!_plain(Rational(val))) return null;
    final wrong = <int>{0, -val, val + 1, val - 1, 2 * val, 1, 2, 3, ...extraWrong};
    wrong.remove(val);
    if (wrong.length < 4) return null;
    return _item(
      'i17_lim',
      modeId,
      stem,
      [_n(val), ...[for (final v in wrong.take(4)) _n(v)]],
      '평균 꼴로 정리하면 극한값은 ${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _lm17Lin(Random r) {
    final a = <int>[-2, -1, 1, 2, 3, 4][r.nextInt(6)];
    var p = r.nextInt(7) - 3;
    if (p == 0) p = 2;
    var q = r.nextInt(9) - 4;
    if (q == 0) q = 1;
    final val = p * a + q;
    final g = _lin('${_linCoeff(p)}t', q);
    final xa = a > 0 ? 'x−${_n(a)}' : 'x+${_n(-a)}';
    return _lm17FromG(
      r,
      'lm17_lin',
      'lim_{x→${_n(a)}}(1)/($xa)∫_{${_n(a)}}^{x}($g) dt의 값은?',
      val,
      [p, q, a, p + q],
    );
  }

  static IntegralItem? _lm17H(Random r) {
    final a = <int>[-2, -1, 1, 2, 3, 4][r.nextInt(6)];
    var p = r.nextInt(7) - 3;
    if (p == 0) p = 1;
    var q = r.nextInt(9) - 4;
    if (q == 0) q = 3;
    final val = p * a + q;
    final g = _lin('${_linCoeff(p)}t', q);
    return _lm17FromG(
      r,
      'lm17_h',
      'lim_{h→0}(1)/(h)∫_{${_n(a)}}^{${_n(a)}+h}($g) dt의 값은?',
      val,
      [p, q, a, p + q],
    );
  }

  static IntegralItem? _lm17Den(Random r) {
    final cube = r.nextBool();
    final a = <int>[-2, -1, 1, 2, 3][r.nextInt(5)];
    var p = r.nextInt(6) - 2;
    if (p == 0) p = 1;
    var q = r.nextInt(9) - 4;
    if (q == 0) q = 2;
    final ga = p * a + q;
    final den = cube ? 3 * a * a : 2 * a;
    if (den == 0 || ga % den != 0) return null;
    final val = ga ~/ den;
    final g = _lin('${_linCoeff(p)}t', q);
    final denomText = cube
        ? (a >= 0 ? 'x³−${_n(a * a * a)}' : 'x³+${_n(-a * a * a)}')
        : 'x²−${_n(a * a)}';
    return _lm17FromG(
      r,
      'lm17_den',
      'lim_{x→${_n(a)}}(1)/($denomText)∫_{${_n(a)}}^{x}($g) dt의 값은?',
      val,
      [ga, p, q, a, den],
    );
  }

  static String _constTerm(int c) {
    if (c == 0) return '';
    return c > 0 ? '+${_n(c)}' : _n(c);
  }

  static String _poly2(int a2, int a1, int a0) {
    final parts = <String>[];
    if (a2 != 0) parts.add('${_linCoeff(a2)}x²');
    if (a1 != 0) {
      final t = a1.abs() == 1 ? 'x' : '${a1.abs()}x';
      parts.add(a1 > 0 && parts.isNotEmpty ? '+$t' : '${_linCoeff(a1)}x');
    }
    if (a0 != 0) parts.add(parts.isEmpty ? _n(a0) : _constTerm(a0).replaceFirst('+', '+'));
    return parts.isEmpty ? '0' : parts.join();
  }

  static String _poly3(int a3, int a2, int a1, int a0) {
    final parts = <String>[];
    void add(int c, String mon) {
      if (c == 0) return;
      if (parts.isEmpty) {
        if (mon.isEmpty) {
          parts.add(_n(c));
        } else {
          parts.add('${_linCoeff(c)}$mon');
        }
        return;
      }
      if (mon.isEmpty) {
        parts.add(_constTerm(c));
        return;
      }
      final t = c.abs() == 1 ? mon : '${c.abs()}$mon';
      parts.add(c > 0 ? '+$t' : '−$t');
    }

    add(a3, 'x³');
    add(a2, 'x²');
    add(a1, 'x');
    add(a0, '');
    return parts.isEmpty ? '0' : parts.join();
  }

  static Poly? _cleanPoly(Random r) {
    // 상수항이 있는 2차 또는 3차, 보기 다섯 개가 서로 달라지게.
    final kind = r.nextInt(3);
    late final Poly f;
    if (kind == 0) {
      f = Poly([
        Rational((r.nextInt(4) + 2) * (r.nextBool() ? 1 : -1)),
        Rational((r.nextInt(4) + 1) * (r.nextBool() ? 1 : -1)),
        Rational(1 + r.nextInt(3)),
      ]);
    } else if (kind == 1) {
      f = Poly([
        Rational(r.nextInt(5) + 2),
        Rational((r.nextInt(3) + 1) * (r.nextBool() ? 1 : -1)),
        Rational(0),
        Rational(1),
      ]);
    } else {
      f = Poly([
        Rational(r.nextInt(4) + 1),
        Rational(r.nextInt(5) - 2),
        Rational(2 + r.nextInt(2)),
      ]);
    }
    return f;
  }

  static String _dropConst(Poly f) {
    if (f.coefficients.isEmpty || f.coefficients.first.numerator == 0) {
      // drop last (highest) instead? shouldn't happen
      if (f.coefficients.length < 2) return IntegralGeneratorsP1.polyText(f);
      final cut = Poly(f.coefficients.sublist(0, f.coefficients.length - 1));
      return IntegralGeneratorsP1.polyText(cut);
    }
    return IntegralGeneratorsP1.polyText(Poly([Rational(0), ...f.coefficients.skip(1)]));
  }

  static Poly _diff(Poly p) {
    if (p.coefficients.length <= 1) return Poly([Rational(0)]);
    return Poly([
      for (var k = 1; k < p.coefficients.length; k++)
        p.coefficients[k] * Rational(k),
    ]);
  }


  static String _lin(String lead, int c) {
    if (c == 0) return lead;
    return c > 0 ? '$lead+$c' : '$lead−${-c}';
  }

  static String _quadFromRoots(int p, int q) {
    // (x−p)(x−q)=x²−(p+q)x+pq
    final s = p + q;
    final pr = p * q;
    final mid = switch (s) {
      0 => '',
      1 => '−x',
      -1 => '+x',
      _ => s > 0 ? '−${s}x' : '+${-s}x',
    };
    final last = pr == 0
        ? ''
        : pr > 0
        ? '+$pr'
        : '−${-pr}';
    if (mid.isEmpty && last.isEmpty) return 'x²';
    return 'x²$mid$last';
  }

  static IntegralItem _item(
    String typeId,
    String modeId,
    String stem,
    List<String> options,
    String explanation,
    Map<String, Object> spec, {
    GeometryDiagramExtras? diagram,
  }) {
    assert(options.length == 5);
    final cleanStem = IntegralGeneratorsP1.fixJosa(stem);
    final cleanOpts = [for (final o in options) o];
    return IntegralItem(
      problem: MathProblem(
        question:
            '$cleanStem\n${[for (var i = 0; i < cleanOpts.length; i++) '${i + 1}. ${cleanOpts[i]}'].join('\n')}',
        answer: '1',
        explanation: IntegralGeneratorsP1.fixJosa(
          IntegralGeneratorsP1.cleanExplanation(explanation, cleanOpts),
        ),
        multipleChoiceGridLayout: true,
        practiceTypeId: typeId,
        geometryExtras: diagram,
      ),
      modeId: modeId,
      spec: {...spec, 'mode': modeId, 'correct': cleanOpts.first},
    );
  }

  static GeometryDiagramExtras _lineDiagram(
    int m,
    int c,
    int a,
    int b,
    String caption,
  ) => GeometryDiagramExtras(
    kind: GeometryDiagramKind.calcCurve,
    labels: ['signedLine', caption],
    markedSides: ['$m', '$c', '$a', '$b'],
  );

  static Poly _smallPoly(Random r) {
    final deg = 1 + r.nextInt(2);
    if (deg == 1) {
      return Poly([
        Rational(r.nextInt(5) - 2),
        Rational((r.nextInt(4) + 1) * (r.nextBool() ? 1 : -1)),
      ]);
    }
    return Poly([
      Rational(r.nextInt(3) - 1),
      Rational(r.nextInt(5) - 2),
      Rational([1, 2, 3][r.nextInt(3)]),
    ]);
  }

  static Poly _integrate(Poly p) => Poly([
    Rational(0),
    for (var k = 0; k < p.coefficients.length; k++)
      p.coefficients[k] / Rational(k + 1),
  ]);

  static Rational _def(Poly f, int a, int b) {
    final F = _integrate(f);
    return F.evaluate(Rational(b)) - F.evaluate(Rational(a));
  }

  static Rational _defPoint(Poly f, int x) => f.evaluate(Rational(x));

  static Rational _posArea(int m, int c, int a, int b) =>
      _signedParts(m, c, a, b, positive: true);

  static Rational _negArea(int m, int c, int a, int b) =>
      _signedParts(m, c, a, b, positive: false);

  static Rational _signedParts(
    int m,
    int c,
    int a,
    int b, {
    required bool positive,
  }) {
    final f = Poly([Rational(c), Rational(m)]);
    final root = _root(m, c);
    if (root == null || root <= a || root >= b) {
      final v = _def(f, a, b);
      if (positive) return v.numerator > 0 ? v : Rational(0);
      return v.numerator < 0 ? -v : Rational(0);
    }
    final r = root.round(); // root is integer in our generator
    final left = _def(f, a, r);
    final right = _def(f, r, b);
    var s = Rational(0);
    if (positive) {
      if (left.numerator > 0) s += left;
      if (right.numerator > 0) s += right;
    } else {
      if (left.numerator < 0) s += -left;
      if (right.numerator < 0) s += -right;
    }
    return s;
  }

  static double? _root(int m, int c) {
    if (m == 0) return null;
    return -c / m;
  }

  static List<Object> _spec(Poly p) => [
    for (final c in p.coefficients)
      c.denominator == 1 ? c.numerator : '${c.numerator}/${c.denominator}',
  ];

  static List<Rational> _uniqueRationals(Rational correct, List<Rational> raw) {
    final out = <Rational>[];
    final seen = <String>{_key(correct)};
    for (final v in raw) {
      if (seen.add(_key(v))) out.add(v);
    }
    return out;
  }

  static String _key(Rational v) => '${v.numerator}/${v.denominator}';

  static bool _plain(Rational v) =>
      v.denominator == 1 && v.numerator.abs() <= 80 && v.numerator != 0;

  static String _n(int v) => v < 0 ? '−${-v}' : '$v';


  static String _sum(String left, Rational right) {
    final r = _num(right);
    if (right.numerator < 0) return '$left$r';
    return '$left+$r';
  }

  static String _num(Rational v) {
    if (v.denominator == 1) return _n(v.numerator);
    final body = '(${v.numerator.abs()})/(${v.denominator})';
    return v.numerator < 0 ? '−$body' : body;
  }

  // ── Word 16 → H-INT-17-1 [심화] ──
  /// 정답과 오답 후보로 보기 5개를 만든다. 후보가 모자라면 정답 근처 값으로 채운다.
  static List<String>? _opts5(int val, Iterable<int> wrongRaw) {
    final wrong = <int>{for (final v in wrongRaw) if (v != val && v.abs() <= 400) v};
    for (final d in const [1, -1, 2, -2, 3, -3, 4, 5]) {
      if (wrong.length >= 4) break;
      if (val + d != val) wrong.add(val + d);
    }
    if (wrong.length < 4) return null;
    return [_n(val), ...[for (final v in wrong.take(4)) _n(v)]];
  }

  static List<String>? _opts5R(Rational val, Iterable<Rational> wrongRaw) {
    final seen = <String>{_key(val)};
    final out = <String>[_num(val)];
    for (final v in [
      ...wrongRaw,
      val + Rational(1),
      val - Rational(1),
      val + Rational(2),
      -val,
    ]) {
      if (out.length >= 5) break;
      if (seen.add(_key(v))) out.add(_num(v));
    }
    return out.length == 5 ? out : null;
  }

  /// 높은 차수부터 계수를 받아 다항식을 쓴다(변수 문자 지정 가능).
  static String _polyHi(List<int> coeffs, [String v = 'x']) {
    const sup = ['', '', '²', '³', '⁴', '⁵', '⁶'];
    final parts = <String>[];
    final deg = coeffs.length - 1;
    for (var i = 0; i < coeffs.length; i++) {
      final c = coeffs[i];
      if (c == 0) continue;
      final e = deg - i;
      final mon = e == 0 ? '' : (e == 1 ? v : '$v${sup[e]}');
      final absC = c.abs();
      final body = mon.isEmpty ? '$absC' : (absC == 1 ? mon : '$absC$mon');
      if (parts.isEmpty) {
        parts.add(c < 0 ? '−$body' : body);
      } else {
        parts.add(c < 0 ? '−$body' : '+$body');
      }
    }
    return parts.isEmpty ? '0' : parts.join();
  }

  static int _evalHi(List<int> coeffs, int x) {
    var s = 0;
    for (final c in coeffs) {
      s = s * x + c;
    }
    return s;
  }

  static IntegralItem? _xt17aMix(Random r) {
    final modes = [_xt17aVal, _xt17aInt, _xt17aCoef];
    return modes[r.nextInt(modes.length)](r);
  }

  /// ∫_0^x (x−t)f(t)dt = px⁴+qx³+sx² 에서 f(c) (두 번 미분).
  static IntegralItem? _xt17aVal(Random r) {
    final p = 1 + r.nextInt(2);
    final q = r.nextInt(9) - 4;
    final s = r.nextInt(7) - 3;
    final c = const [1, 2, -1][r.nextInt(3)];
    final g = [p, q, s, 0, 0];
    final g1 = [4 * p, 3 * q, 2 * s, 0];
    final f = [12 * p, 6 * q, 2 * s];
    final val = _evalHi(f, c);
    if (!_plain(Rational(val))) return null;
    final opts = _opts5(val, [
      _evalHi(g1, c),
      _evalHi(g, c),
      12 * p * c * c,
      -val,
      _evalHi([12 * p, -6 * q, 2 * s], c),
    ]);
    if (opts == null) return null;
    return _item(
      'i17a_xt',
      'xt17a_val',
      '연속함수 f가 ∫_{0}^{x}(x−t)f(t) dt=${_polyHi(g)}를 모든 실수 x에서 만족할 때, f(${_n(c)})의 값은?',
      opts,
      'x를 밖으로 빼서 두 번 미분하면 f(x)=${_polyHi(f)}예요. 따라서 f(${_n(c)})=${_n(val)}이에요. 한 번만 미분한 ${_polyHi(g1)}에 대입하면 f가 아니라 ∫_{0}^{x}f(t) dt의 값이 나와요.',
      {'unknown': val},
    );
  }

  /// 같은 등식에서 ∫_0^c f(t)dt (한 번 미분).
  static IntegralItem? _xt17aInt(Random r) {
    final p = 1 + r.nextInt(3);
    final q = r.nextInt(9) - 4;
    final s = r.nextInt(7) - 3;
    final c = const [1, 2, -1][r.nextInt(3)];
    final g = [p, q, s, 0, 0];
    final g1 = [4 * p, 3 * q, 2 * s, 0];
    final f = [12 * p, 6 * q, 2 * s];
    final val = _evalHi(g1, c);
    if (!_plain(Rational(val))) return null;
    final opts = _opts5(val, [
      _evalHi(f, c),
      _evalHi(g, c),
      -val,
      4 * p * c * c * c,
    ]);
    if (opts == null) return null;
    return _item(
      'i17a_xt',
      'xt17a_int',
      '연속함수 f가 ∫_{0}^{x}(x−t)f(t) dt=${_polyHi(g)}를 모든 실수 x에서 만족할 때, ∫_{0}^{${_n(c)}}f(t) dt의 값은?',
      opts,
      '양변을 한 번 미분하면 ∫_{0}^{x}f(t) dt=${_polyHi(g1)}예요. x=${_n(c)}를 넣으면 ${_n(val)}이에요. 두 번 미분해서 f(${_n(c)})를 구하면 묻는 값이 아니에요.',
      {'unknown': val},
    );
  }

  /// ∫_0^x (x−t)f(t)dt = px⁴+qx³+ax+b 에서 a+b+f(c). 아래끝 조건으로 a=b=0.
  static IntegralItem? _xt17aCoef(Random r) {
    final p = 1 + r.nextInt(2);
    final q = r.nextInt(7) - 3;
    final c = const [1, 2, -1][r.nextInt(3)];
    final f = [12 * p, 6 * q, 0];
    final val = _evalHi(f, c);
    if (!_plain(Rational(val))) return null;
    final g1 = [4 * p, 3 * q, 0, 0];
    final head = _polyHi([p, q, 0, 0, 0]);
    final opts = _opts5(val, [
      0,
      val + 1,
      _evalHi(g1, c),
      2 * val,
      12 * p * c * c,
    ]);
    if (opts == null) return null;
    return _item(
      'i17a_xt',
      'xt17a_coef',
      '연속함수 f가 ∫_{0}^{x}(x−t)f(t) dt=$head+ax+b를 모든 실수 x에서 만족할 때, a+b+f(${_n(c)})의 값은? (단, a, b는 상수)',
      opts,
      'x=0을 넣으면 b=0이고, 한 번 미분한 식에 x=0을 넣으면 a=0이에요. 두 번 미분하면 f(x)=${_polyHi(f)}이므로 a+b+f(${_n(c)})=${_n(val)}이에요.',
      {'unknown': val},
    );
  }

  static IntegralItem? _mv17aMix(Random r) {
    final modes = [_mv17aMin, _mv17aDval, _mv17aArg];
    return modes[r.nextInt(modes.length)](r);
  }

  /// g(t)=mt²+nt, F(x)=∫_x^{x+a} g. 극소점 x₀를 정수로 두고 n을 정한다.
  static (int m, int n, int a, int x0)? _mv17aSetup(Random r, {bool nonzeroX0 = false}) {
    final m = 1 + r.nextInt(3);
    final a = 1 + r.nextInt(2);
    final x0 = r.nextInt(5) - 2;
    if (nonzeroX0 && x0 == 0) return null;
    final n = -2 * m * x0 - m * a;
    if (n == 0) return null;
    return (m, n, a, x0);
  }

  static Rational _mv17aF(int m, int n, int lo, int hi) {
    final f = Poly([Rational(0), Rational(n), Rational(m)]);
    return _def(f, lo, hi);
  }

  static IntegralItem? _mv17aMin(Random r) {
    final setup = _mv17aSetup(r);
    if (setup == null) return null;
    final (m, n, a, x0) = setup;
    final val = _mv17aF(m, n, x0, x0 + a);
    if (val.numerator == 0 || !(val.denominator == 1 || val.denominator == 3)) {
      return null;
    }
    if (val.numerator.abs() > 120) return null;
    final g = _polyHi([m, n, 0], 't');
    final ga = Rational((m * x0 * x0 + n * x0) * a);
    final opts = _opts5R(val, [
      Rational(0),
      -val,
      ga,
      _mv17aF(m, n, x0 + 1, x0 + 1 + a),
      _mv17aF(m, n, x0 - 1, x0 - 1 + a),
    ]);
    if (opts == null) return null;
    final upper = a == 1 ? 'x+1' : 'x+$a';
    return _item(
      'i17a_move',
      'mv17a_min',
      'F(x)=∫_{x}^{$upper}($g) dt의 실수 전체에서 최솟값은?',
      opts,
      'F′(x)=g(x+$a)−g(x)=${_polyHi([2 * m * a, m * a * a + n * a])}이므로 x=${_n(x0)}에서 극소이면서 최소예요. F(${_n(x0)})=∫_{${_n(x0)}}^{${_n(x0 + a)}}($g) dt=${_num(val)}이에요. F′(${_n(x0)})=0을 최솟값으로 적으면 안 돼요.',
      {'value': '${val.numerator}/${val.denominator}'},
    );
  }

  /// (d/dx)∫_x^{x+a} g(t)dt 의 x=c에서의 값 = g(c+a)−g(c).
  static IntegralItem? _mv17aDval(Random r) {
    final m = 1 + r.nextInt(3);
    final n = r.nextInt(9) - 4;
    final k = r.nextInt(7) - 3;
    final a = 1 + r.nextInt(2);
    final c = r.nextInt(5) - 2;
    final gco = [m, n, k];
    final gHi = _evalHi(gco, c + a);
    final gLo = _evalHi(gco, c);
    final val = gHi - gLo;
    if (!_plain(Rational(val))) return null;
    final opts = _opts5(val, [gHi + gLo, gHi, gLo, -val, m * ((c + a) * (c + a) - c * c)]);
    if (opts == null) return null;
    final g = _polyHi(gco, 't');
    final upper = a == 1 ? 'x+1' : 'x+$a';
    return _item(
      'i17a_move',
      'mv17a_dval',
      '(d)/(dx)∫_{x}^{$upper}($g) dt의 x=${_n(c)}에서의 값은?',
      opts,
      '양끝이 함께 움직이므로 미분하면 g(x+$a)−g(x)예요. x=${_n(c)}에서 ${_n(gHi)}−(${_n(gLo)})=${_n(val)}이에요. 두 값을 더하면 안 돼요.',
      {'unknown': val},
    );
  }

  /// 최솟값을 갖는 x의 값.
  static IntegralItem? _mv17aArg(Random r) {
    final setup = _mv17aSetup(r, nonzeroX0: true);
    if (setup == null) return null;
    final (m, n, a, x0) = setup;
    final g = _polyHi([m, n, 0], 't');
    final vertex = Rational(-n, 2 * m);
    final opts = _opts5(x0, [x0 + a, -x0, x0 - 1, x0 + 1]);
    if (opts == null) return null;
    final upper = a == 1 ? 'x+1' : 'x+$a';
    final note = vertex.denominator == 1 && vertex.numerator != x0
        ? ' 피적분함수의 꼭짓점 t=${_num(vertex)}와 헷갈리면 안 돼요.'
        : '';
    return _item(
      'i17a_move',
      'mv17a_arg',
      'F(x)=∫_{x}^{$upper}($g) dt가 최솟값을 갖는 x의 값은?',
      opts,
      'F′(x)=g(x+$a)−g(x)=${_polyHi([2 * m * a, m * a * a + n * a])}이에요. F′(x)=0인 x=${_n(x0)}에서 부호가 음에서 양으로 바뀌므로 최소예요.$note',
      {'unknown': x0},
    );
  }

  static IntegralItem? _ox17aMix(Random r) {
    final modes = [_ox17aXk, _ox17aSq, _ox17aLin];
    return modes[r.nextInt(modes.length)](r);
  }

  /// F(x)=∫_0^x x^k(pt+q)dt, F′(c).
  static IntegralItem? _ox17aXk(Random r) {
    final k = 1 + r.nextInt(2);
    final p = 2 * (1 + r.nextInt(3));
    var q = r.nextInt(7) - 3;
    if (q == 0) q = 1;
    final c = const [1, 2, -1][r.nextInt(3)];
    final h = p ~/ 2;
    // F = h x^{k+2} + q x^{k+1}
    final fCo = k == 1 ? [h, q, 0, 0] : [h, q, 0, 0, 0];
    final dCo = k == 1 ? [3 * h, 2 * q, 0] : [4 * h, 3 * q, 0, 0];
    final val = _evalHi(dCo, c);
    if (!_plain(Rational(val))) return null;
    final ck = k == 1 ? c : c * c;
    final opts = _opts5(val, [
      _evalHi(fCo, c),
      ck * (p * c + q),
      dCo.first * (k == 1 ? c * c : c * c * c),
      -val,
    ]);
    if (opts == null) return null;
    final outer = k == 1 ? 'x' : 'x²';
    final inner = _polyHi([p, q], 't');
    return _item(
      'i17a_outx',
      'ox17a_xk',
      'F(x)=∫_{0}^{x}$outer($inner) dt일 때 F′(${_n(c)})의 값은?',
      opts,
      '$outer를 밖으로 빼면 F(x)=$outer∫_{0}^{x}($inner) dt=${_polyHi(fCo)}예요. F′(x)=${_polyHi(dCo)}이므로 F′(${_n(c)})=${_n(val)}이에요. 위끝만 미분해 $outer($inner)에 t=x를 넣으면 곱의 미분을 빠뜨린 거예요.',
      {'unknown': val},
    );
  }

  /// F(x)=∫_0^L (x+mt)² dt, F′(c)=2Lc+mL².
  static IntegralItem? _ox17aSq(Random r) {
    final len = 1 + r.nextInt(2);
    final m = const [1, 2, 3, -1, -2][r.nextInt(5)];
    final c = const [1, 2, 3, -1][r.nextInt(4)];
    final val = 2 * len * c + m * len * len;
    if (!_plain(Rational(val))) return null;
    final fc = Rational(len * c * c + m * len * len * c) + Rational(m * m * len * len * len, 3);
    final opts = _opts5R(Rational(val), [
      Rational((c + m * len) * (c + m * len)),
      Rational(2 * len * c),
      fc,
      Rational(-val),
      Rational(2 * c + m),
    ]);
    if (opts == null) return null;
    final inner = switch (m) {
      1 => 'x+t',
      -1 => 'x−t',
      _ => m > 0 ? 'x+${m}t' : 'x−${-m}t',
    };
    final mid = m * len * len;
    final fx = '${len == 1 ? '' : '$len'}x²${mid > 0 ? '+' : '−'}${mid.abs() == 1 ? '' : mid.abs()}x+${_num(Rational(m * m * len * len * len, 3))}';
    return _item(
      'i17a_outx',
      'ox17a_sq',
      'F(x)=∫_{0}^{$len}($inner)² dt일 때 F′(${_n(c)})의 값은?',
      opts,
      '전개해서 t에 대해 적분하면 F(x)=$fx예요. F′(x)=${_polyHi([2 * len, mid])}이므로 F′(${_n(c)})=${_n(val)}이에요. 구간이 고정이어도 안의 x는 변수로 미분해야 해요.',
      {'unknown': val},
    );
  }

  /// F(x)=∫_0^x (px−qt)dt=(p−q/2)x², F′(c)=(2p−q)c.
  static IntegralItem? _ox17aLin(Random r) {
    final p = 1 + r.nextInt(4);
    final q = 1 + r.nextInt(4);
    if (2 * p == q) return null;
    final c = 1 + r.nextInt(3);
    final val = (2 * p - q) * c;
    if (!_plain(Rational(val))) return null;
    final opts = _opts5(val, [(p - q) * c, 2 * p * c, (2 * p + q) * c, -val, p * c]);
    if (opts == null) return null;
    final px = p == 1 ? 'x' : '${p}x';
    final qt = q == 1 ? 't' : '${q}t';
    final coef = Rational(2 * p - q, 2);
    final coefText = (coef.numerator == 1 && coef.denominator == 1)
        ? ''
        : (coef.numerator == -1 && coef.denominator == 1)
        ? '−'
        : _num(coef);
    final slope = 2 * p - q;
    final slopeText = slope == 1 ? '' : (slope == -1 ? '−' : _n(slope));
    final qx2 = q == 1 ? 'x²' : '${q}x²';
    return _item(
      'i17a_outx',
      'ox17a_lin',
      'F(x)=∫_{0}^{x}($px−$qt) dt일 때 F′(${_n(c)})의 값은?',
      opts,
      'x를 상수처럼 보고 t에 대해 적분하면 F(x)=$px⋅x−($qx2)/(2)=${coefText}x²예요. F′(x)=${slopeText}x이므로 F′(${_n(c)})=${_n(val)}이에요. 피적분식에 t=x만 넣으면 안 돼요.',
      {'unknown': val},
    );
  }

  // ── Word 19 → H-INT-18 ──
  static String _factor(int root) {
    if (root == 0) return 'x';
    return root > 0 ? '(x−$root)' : '(x+${-root})';
  }

  /// 근 목록으로 인수 곱을 쓴다. x 인수는 맨 앞에 둔다.
  static String _factors(List<int> roots, [String? letter]) {
    final xs = [for (final v in roots) if (v == 0) 'x'];
    final rest = [for (final v in roots) if (v != 0) _factor(v)];
    return [...xs, ...rest, if (letter != null) '(x−$letter)'].join();
  }

  static String _pt(int x, int y) => '(${_n(x)},${_n(y)})';

  static IntegralItem? _tn18Mix(Random r) {
    final modes = [_tn18Area, _tn18Other, _tn18Axis];
    return modes[r.nextInt(modes.length)](r);
  }

  /// y=x³+px²+qx 위 x=s에서의 접선. 다른 교점 u=−p−2s, 넓이 (u−s)⁴/12.
  static (int p, int q, int s, int u)? _tn18Setup(Random r) {
    final p = r.nextInt(7) - 3;
    final q = r.nextInt(7) - 3;
    final s = r.nextInt(4) - 1;
    final u = -p - 2 * s;
    final d = (u - s).abs();
    if (d == 0 || d == 5 || d > 6) return null;
    return (p, q, s, u);
  }

  static String _tn18Curve(int p, int q) => _polyHi([1, p, q, 0]);

  static IntegralItem? _tn18Area(Random r) {
    final setup = _tn18Setup(r);
    if (setup == null) return null;
    final (p, q, s, u) = setup;
    final d = (u - s).abs();
    final area = Rational(d * d * d * d, 12);
    final ys = _evalHi([1, p, q, 0], s);
    final slope = 3 * s * s + 2 * p * s + q;
    final tanC = ys - slope * s;
    final opts = _opts5R(area, [
      Rational(0),
      -area,
      area * Rational(2),
      Rational(d * d * d * d, 4),
      Rational(d * d),
    ]);
    if (opts == null) return null;
    final lo = s < u ? s : u;
    final hi = s < u ? u : s;
    return _item(
      'i18_tan',
      'tn18_area',
      '곡선 y=${_tn18Curve(p, q)} 위의 점 ${_pt(s, ys)}에서의 접선과 곡선으로 둘러싸인 도형의 넓이는?',
      opts,
      '접선은 y=${_polyHi([slope, tanC])}이에요. 두 식의 차는 ${u == 0 ? 'x${_factor(s)}²' : '${_factor(s)}²${_factor(u)}'} 꼴이라 접점 x=${_n(s)}는 중근이고, 다른 교점은 x=${_n(u)}예요. 구간 [${_n(lo)},${_n(hi)}]에서 (위)−(아래)를 적분하면 넓이는 ${_num(area)}예요.',
      {'value': '${area.numerator}/${area.denominator}'},
    );
  }

  static IntegralItem? _tn18Other(Random r) {
    final setup = _tn18Setup(r);
    if (setup == null) return null;
    final (p, q, s, u) = setup;
    if (u == 0) return null;
    final ys = _evalHi([1, p, q, 0], s);
    final slope = 3 * s * s + 2 * p * s + q;
    final tanC = ys - slope * s;
    final opts = _opts5(u, [s, -u, -p, 2 * s, u + 1]);
    if (opts == null) return null;
    return _item(
      'i18_tan',
      'tn18_other',
      '곡선 y=${_tn18Curve(p, q)} 위의 점 ${_pt(s, ys)}에서의 접선이 곡선과 다시 만나는 점의 x좌표는?',
      opts,
      '접선은 y=${_polyHi([slope, tanC])}이에요. 곡선의 식에서 접선의 식을 빼면 접점 x=${_n(s)}가 중근인 삼차식이 되고, 세 근의 합이 ${_n(-p)}이므로 다른 근은 ${_n(-p)}−2×(${_n(s)})=${_n(u)}예요.',
      {'unknown': u},
    );
  }

  /// y=x³+ax² (또는 a를 음수로) 위의 점 (0,0): 접선은 x축, 넓이 a⁴/12.
  static IntegralItem? _tn18Axis(Random r) {
    final m = 1 + r.nextInt(3);
    final a = const [-4, -3, -2, 2, 3, 4][r.nextInt(6)];
    // y = m x²(x+a), 다른 교점 x=−a
    final area = Rational(m * a * a * a * a, 12);
    if (area.denominator > 12) return null;
    final opts = _opts5R(area, [
      Rational(0),
      -area,
      Rational(a.abs()),
      Rational(m * a * a * a * a, 4),
      area * Rational(2),
    ]);
    if (opts == null) return null;
    final curve = _polyHi([m, m * a, 0, 0]);
    return _item(
      'i18_tan',
      'tn18_axis',
      '곡선 y=$curve 위의 점 (0,0)에서의 접선과 곡선으로 둘러싸인 도형의 넓이는?',
      opts,
      'y′=${_polyHi([3 * m, 2 * m * a, 0])}이므로 원점에서의 접선은 x축이에요. 곡선은 x=${_n(-a)}에서도 x축과 만나므로, 그 사이의 넓이는 ${_num(area)}예요. 접점만 보고 0으로 두면 안 돼요.',
      {'value': '${area.numerator}/${area.denominator}'},
    );
  }

  static IntegralItem? _eq18Mix(Random r) {
    final modes = [_eq18K, _eq18One, _eq18Total];
    return modes[r.nextInt(modes.length)](r);
  }

  static (int a, int b, int k)? _eq18Setup(Random r) {
    final a = r.nextInt(7) - 4;
    final half = 1 + r.nextInt(4);
    final b = a + 2 * half;
    return (a, b, a + half);
  }

  static IntegralItem? _eq18K(Random r) {
    final setup = _eq18Setup(r);
    if (setup == null) return null;
    final (a, b, k) = setup;
    if (k == 0) return null;
    final opts = _opts5(k, [a, b, 0, k + 1, (b - a) ~/ 2]);
    if (opts == null) return null;
    final curve = 'y=${_factors([a, b], 'k')}';
    return _item(
      'i18_equal',
      'eq18_k',
      '${_n(a)}<k<${_n(b)}일 때 곡선 $curve와 x축으로 둘러싸인 두 도형의 넓이가 같다. k의 값은?',
      opts,
      '구간 (${_n(a)},k)와 (k,${_n(b)})에서 부호가 한 번씩 바뀌므로, 같은 넓이 조건은 ∫_{${_n(a)}}^{${_n(b)}}y dx=0이에요. 이 식을 풀면 k=${_n(k)}이고, 양쪽 끝 근 ${_n(a)}와 ${_n(b)}의 중점이에요.',
      {'unknown': k},
    );
  }

  static IntegralItem? _eq18One(Random r) {
    final setup = _eq18Setup(r);
    if (setup == null) return null;
    final (a, b, k) = setup;
    final h = (b - a) ~/ 2;
    final area = Rational(h * h * h * h, 4);
    final opts = _opts5R(area, [
      Rational(0),
      area * Rational(2),
      -area,
      Rational(h * h * h),
    ]);
    if (opts == null) return null;
    return _item(
      'i18_equal',
      'eq18_one',
      '곡선 y=${_factors([a, k, b])}와 x축으로 둘러싸인 두 도형의 넓이는 같다. 그중 한 도형의 넓이는?',
      opts,
      '가운데 근 ${_n(k)}가 양쪽 끝 근 ${_n(a)}와 ${_n(b)}의 중점이라 두 넓이가 같아요. 한 도형의 넓이는 |∫_{${_n(a)}}^{${_n(k)}}y dx|=${_num(area)}예요. 전체 구간의 정적분 0은 넓이가 아니에요.',
      {'value': '${area.numerator}/${area.denominator}'},
    );
  }

  static IntegralItem? _eq18Total(Random r) {
    final setup = _eq18Setup(r);
    if (setup == null) return null;
    final (a, b, k) = setup;
    final h = (b - a) ~/ 2;
    final total = Rational(h * h * h * h, 2);
    final opts = _opts5R(total, [
      Rational(0),
      Rational(h * h * h * h, 4),
      -total,
      total * Rational(2),
    ]);
    if (opts == null) return null;
    return _item(
      'i18_equal',
      'eq18_total',
      '곡선 y=${_factors([a, k, b])}와 x축으로 둘러싸인 두 도형의 넓이의 합은?',
      opts,
      '가운데 근 ${_n(k)}가 양쪽 끝 근의 중점이라 두 넓이가 같아요. 한 도형의 넓이는 ${_num(Rational(h * h * h * h, 4))}이므로 합은 ${_num(total)}예요. 정적분 ∫_{${_n(a)}}^{${_n(b)}}y dx=0과 구별해요.',
      {'value': '${total.numerator}/${total.denominator}'},
    );
  }

  static IntegralItem? _sy18Mix(Random r) {
    final modes = [_sy18Sum, _sy18One, _sy18Non];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _sy18Sum(Random r) {
    final m = 1 + r.nextInt(3);
    final a = 1 + r.nextInt(4);
    final one = Rational(m * a * a * a * a, 4);
    final total = one * Rational(2);
    final opts = _opts5R(total, [Rational(0), one, -total, total * Rational(2)]);
    if (opts == null) return null;
    final curve = _polyHi([m, 0, -m * a * a, 0]);
    return _item(
      'i18_sym',
      'sy18_sum',
      '곡선 y=$curve는 x축과 x=${_n(-a)}, 0, ${_n(a)}에서 만난다. 왼쪽 도형의 넓이를 A, 오른쪽 도형의 넓이를 B라 할 때 A+B의 값은?',
      opts,
      'f(−x)=−f(x)인 홀함수이므로 A=B예요. B=|∫_{0}^{${_n(a)}}y dx|=${_num(one)}이므로 A+B=${_num(total)}예요. 정적분 값 0과 구별해요.',
      {'value': '${total.numerator}/${total.denominator}'},
    );
  }

  static IntegralItem? _sy18One(Random r) {
    final m = 1 + r.nextInt(3);
    final a = 1 + r.nextInt(4);
    final one = Rational(m * a * a * a * a, 4);
    final opts = _opts5R(one, [Rational(0), one * Rational(2), -one, Rational(a * a)]);
    if (opts == null) return null;
    final curve = _polyHi([m, 0, -m * a * a, 0]);
    final side = r.nextBool();
    return _item(
      'i18_sym',
      'sy18_one',
      '곡선 y=$curve는 x축과 x=${_n(-a)}, 0, ${_n(a)}에서 만난다. ${side ? '오른쪽' : '왼쪽'} 도형의 넓이는?',
      opts,
      '홀함수라 양쪽 넓이가 같아요. 한쪽 넓이는 |∫_{0}^{${_n(a)}}y dx|=${_num(one)}예요. 두 배 하면 전체 넓이가 돼요.',
      {'value': '${one.numerator}/${one.denominator}'},
    );
  }

  /// y=x(x−p)(x−q), 0<p<q, 홀함수가 아니므로 따로 계산.
  static IntegralItem? _sy18Non(Random r) {
    final p = 1 + r.nextInt(3);
    final q = p + 1 + r.nextInt(3);
    if (2 * p == q) return null;
    final f = Poly([Rational(0), Rational(p * q), Rational(-(p + q)), Rational(1)]);
    final left = _def(f, 0, p);
    final right = _def(f, p, q);
    final total = (left.numerator < 0 ? -left : left) + (right.numerator < 0 ? -right : right);
    if (total.denominator > 12) return null;
    final signed = _def(f, 0, q);
    final opts = _opts5R(total, [
      signed,
      right.numerator < 0 ? -right : right,
      left.numerator < 0 ? -left : left,
      signed.numerator < 0 ? -signed : signed,
    ]);
    if (opts == null) return null;
    return _item(
      'i18_sym',
      'sy18_non',
      '곡선 y=x(x−$p)(x−$q)와 x축으로 둘러싸인 두 도형의 넓이의 합은?',
      opts,
      '홀함수가 아니고 가운데 근 $p도 중점이 아니므로 양쪽을 따로 계산해요. ∫_{0}^{$p}y dx=${_num(left)}, ∫_{$p}^{$q}y dx=${_num(right)}이므로 넓이의 합은 ${_num(total)}예요.',
      {'value': '${total.numerator}/${total.denominator}'},
    );
  }

  // ── Word 20 → H-INT-18-1 [심화] ──
  static String _val(Rational v) => '${v.numerator}/${v.denominator}';

  static IntegralItem? _ex18aMix(Random r) {
    final modes = [_ex18aArea, _ex18aU, _ex18aOther];
    return modes[r.nextInt(modes.length)](r);
  }

  /// y=mx³+c에 점 (0,p)에서 그은 접선. c−2mu³=p, 다른 교점 −2u, 넓이 27mu⁴/4.
  static (int m, int u, int p, int c)? _ex18aSetup(Random r) {
    final m = 1 + r.nextInt(3);
    final u = const [-2, -1, 1, 2, 3][r.nextInt(5)];
    final p = r.nextInt(7) - 3;
    if (m * u * u * u * u > 81) return null;
    return (m, u, p, p + 2 * m * u * u * u);
  }

  static String _ex18aFrom(int p) => p == 0 ? '원점' : '점 (0,${_n(p)})';

  static String _ex18aWhy(int m, int u, int p, int c) {
    final lhs = c == 0 ? '−${2 * m}u³' : '${_n(c)}−${2 * m}u³';
    return '접점을 (u,f(u))로 두면 접선 y=f′(u)(x−u)+f(u)가 ${_ex18aFrom(p)}을 지나므로 f(u)−uf′(u)=${_n(p)}, 즉 $lhs=${_n(p)}예요. u³=${_n(u * u * u)}이므로 u=${_n(u)}이고, 접선은 y=${_polyHi([3 * m * u * u, p])}예요. 곡선의 식에서 접선의 식을 빼면 ${m == 1 ? '' : '$m'}${_factor(u)}²${_factor(-2 * u)} 꼴이라 다른 교점은 x=${_n(-2 * u)}예요.';
  }

  static IntegralItem? _ex18aArea(Random r) {
    final s = _ex18aSetup(r);
    if (s == null) return null;
    final (m, u, p, c) = s;
    final area = Rational(27 * m * u * u * u * u, 4);
    final opts = _opts5R(area, [
      Rational(0),
      area * Rational(2),
      area * Rational(1, 2),
      Rational(3 * m * u * u),
      Rational(c),
    ]);
    if (opts == null) return null;
    return _item(
      'i18a_ext',
      'ex18a_area',
      '${_ex18aFrom(p)}에서 곡선 y=${_polyHi([m, 0, 0, c])}에 그은 접선과 곡선으로 둘러싸인 도형의 넓이는?',
      opts,
      '${_ex18aWhy(m, u, p, c)} 두 교점 사이에서 (위)−(아래)를 적분하면 넓이는 ${_num(area)}예요. 지나는 점을 접점으로 보면 안 돼요.',
      {'value': _val(area)},
    );
  }

  static IntegralItem? _ex18aU(Random r) {
    final s = _ex18aSetup(r);
    if (s == null) return null;
    final (m, u, p, c) = s;
    final opts = _opts5(u, [0, -u, -2 * u, 3 * m * u * u, u * u]);
    if (opts == null) return null;
    return _item(
      'i18a_ext',
      'ex18a_u',
      '${_ex18aFrom(p)}에서 곡선 y=${_polyHi([m, 0, 0, c])}에 그은 접선의 접점의 x좌표는?',
      opts,
      '${_ex18aWhy(m, u, p, c)} 따라서 접점의 x좌표는 ${_n(u)}예요.',
      {'unknown': u},
    );
  }

  static IntegralItem? _ex18aOther(Random r) {
    final s = _ex18aSetup(r);
    if (s == null) return null;
    final (m, u, p, c) = s;
    final opts = _opts5(-2 * u, [u, 2 * u, 0, -u, -3 * u]);
    if (opts == null) return null;
    return _item(
      'i18a_ext',
      'ex18a_other',
      '${_ex18aFrom(p)}에서 곡선 y=${_polyHi([m, 0, 0, c])}에 그은 접선이 곡선과 다시 만나는 점의 x좌표는?',
      opts,
      '${_ex18aWhy(m, u, p, c)} 접점 x=${_n(u)}와 헷갈리지 않아야 해요.',
      {'unknown': -2 * u},
    );
  }

  static IntegralItem? _ra18aMix(Random r) {
    final modes = [_ra18aK, _ra18aArea, _ra18aSmall];
    return modes[r.nextInt(modes.length)](r);
  }

  /// y=a(x²−Lx), 직선 y=kx. 비 1:(r³−1)이면 L+k/a=L/r.
  static (int a, int L, int rr)? _ra18aSetup(Random r) {
    final a = 1 + r.nextInt(3);
    final rr = 2 + r.nextInt(2);
    final L = 2 + r.nextInt(11);
    if (L % rr != 0) return null;
    return (a, L, rr);
  }

  static String _ra18aStem(int a, int L, int n) =>
      '곡선 y=${_polyHi([a, -a * L, 0])}와 x축 사이의 도형을 직선 y=kx (${_n(-a * L)}<k<0)가 나눈다. 곡선과 직선 사이의 작은 도형과 나머지 도형의 넓이의 비가 1:$n일 때,';

  static IntegralItem? _ra18aK(Random r) {
    final s = _ra18aSetup(r);
    if (s == null) return null;
    final (a, L, rr) = s;
    final n = rr * rr * rr - 1;
    final w = L ~/ rr;
    final k = a * (w - L);
    final opts = _opts5(k, [-a * L, 0, -a * w, k + a, k - a]);
    if (opts == null) return null;
    return _item(
      'i18a_ratio',
      'ra18a_k',
      '${_ra18aStem(a, L, n)} k의 값은?',
      opts,
      '교점은 x=0, x=$L+(k)/($a)이고, 작은 도형의 넓이는 $a⋅(($L+(k)/($a))³)/(6), 전체 넓이는 $a⋅($L³)/(6)이에요. 비가 1:$n이면 작은 쪽은 전체의 (1)/(${n + 1})이므로 $L+(k)/($a)=$w, k=${_n(k)}예요. 1:$n을 (1)/($n)로 읽으면 안 돼요.'
          .replaceAll('(k)/(1)', 'k')
          .replaceAll('1⋅', ''),
      {'unknown': k},
    );
  }

  static IntegralItem? _ra18aArea(Random r) {
    final L = 3 + r.nextInt(7);
    final k = -L + 1 + r.nextInt(L + 3);
    if (k == 0) return null;
    final d = k + L;
    final area = Rational(d * d * d, 6);
    final opts = _opts5R(area, [
      Rational(0),
      -area,
      area * Rational(2),
      Rational(L * L * L, 6),
      Rational(d * d, 2),
    ]);
    if (opts == null) return null;
    return _item(
      'i18a_ratio',
      'ra18a_area',
      '곡선 y=${_polyHi([1, -L, 0])}와 직선 y=${_polyHi([k, 0])}로 둘러싸인 도형의 넓이는?',
      opts,
      '교점은 x=0, x=$d이에요. 그 사이에서는 직선이 위에 있으므로 ∫_{0}^{$d}{(${_polyHi([k, 0])})−(${_polyHi([1, -L, 0])})} dx=∫_{0}^{$d}(${_polyHi([-1, d, 0])}) dx=${_num(area)}예요.',
      {'value': _val(area)},
    );
  }

  static IntegralItem? _ra18aSmall(Random r) {
    final s = _ra18aSetup(r);
    if (s == null) return null;
    final (a, L, rr) = s;
    final n = rr * rr * rr - 1;
    final total = Rational(a * L * L * L, 6);
    final small = total * Rational(1, n + 1);
    final opts = _opts5R(small, [
      total,
      total - small,
      total * Rational(1, n),
      Rational(0),
    ]);
    if (opts == null) return null;
    return _item(
      'i18a_ratio',
      'ra18a_small',
      '${_ra18aStem(a, L, n)} 작은 도형의 넓이는?',
      opts,
      '곡선과 x축 사이의 전체 넓이는 ${a == 1 ? '' : '$a⋅'}($L³)/(6)=${_num(total)}이에요. 비가 1:$n이면 작은 쪽은 전체의 (1)/(${n + 1})이므로 ${_num(small)}예요. 전체의 (1)/($n)로 계산하면 안 돼요.',
      {'value': _val(small)},
    );
  }

  static IntegralItem? _hz18aMix(Random r) {
    final modes = [_hz18aAxis, _hz18aLine, _hz18aInv];
    return modes[r.nextInt(modes.length)](r);
  }

  static IntegralItem? _hz18aAxis(Random r) {
    final a = 1 + r.nextInt(3);
    final sg = r.nextBool() ? 1 : -1;
    final L = 1 + r.nextInt(6);
    final area = Rational(a * L * L * L, 6);
    final opts = _opts5R(area, [
      Rational(0),
      -area,
      Rational(L),
      area * Rational(2),
      Rational(a * L * L),
    ]);
    if (opts == null) return null;
    final curve = _polyHi([sg * a, -sg * a * L, 0], 'y');
    final len = _polyHi([-sg * a, sg * a * L, 0], 'y');
    return _item(
      'i18a_horiz',
      'hz18a_axis',
      '곡선 x=$curve와 y축으로 둘러싸인 도형의 넓이는?',
      opts,
      '곡선은 y=0, y=$L에서 y축과 만나요. 0≤y≤$L에서 가로 길이는 (오른쪽 x)−(왼쪽 x)=${sg > 0 ? '0−($curve)=$len' : curve}이므로 ∫_{0}^{$L}(${sg > 0 ? len : curve}) dy=${_num(area)}예요.',
      {'value': _val(area)},
    );
  }

  static IntegralItem? _hz18aLine(Random r) {
    final p = r.nextInt(9) - 3;
    final q = r.nextInt(8) - 3;
    final d = p + q;
    if (q == 0 || d < 1 || d > 6) return null;
    final area = Rational(d * d * d, 6);
    final opts = _opts5R(area, [
      Rational(0),
      -area,
      Rational(d),
      area * Rational(2),
      Rational(d * d, 2),
    ]);
    if (opts == null) return null;
    final curve = _polyHi([1, -p, 0], 'y');
    final line = _polyHi([q, 0], 'y');
    return _item(
      'i18a_horiz',
      'hz18a_line',
      '곡선 x=$curve와 직선 x=$line으로 둘러싸인 도형의 넓이는?',
      opts,
      '$curve=$line에서 y=0, y=$d이에요. 그 사이에서 가로 길이는 ($line)−($curve)=${_polyHi([-1, d, 0], 'y')}이므로 ∫_{0}^{$d}(${_polyHi([-1, d, 0], 'y')}) dy=${_num(area)}예요.',
      {'value': _val(area)},
    );
  }

  /// f(x)=x³+px (증가), 역함수 g. ∫_{f(a)}^{f(b)}g = bf(b)−af(a)−∫_a^b f.
  static IntegralItem? _hz18aInv(Random r) {
    final p = 1 + r.nextInt(4);
    final b = 1 + r.nextInt(3);
    final a = r.nextInt(2);
    if (a >= b) return null;
    final coeffs = [1, 0, p, 0];
    final fa = _evalHi(coeffs, a);
    final fb = _evalHi(coeffs, b);
    final rect = Rational(b * fb - a * fa);
    final intF = Rational(b * b * b * b - a * a * a * a, 4) +
        Rational(p * (b * b - a * a), 2);
    final ans = rect - intF;
    final opts = _opts5R(ans, [rect, intF, Rational(fb), -ans]);
    if (opts == null) return null;
    final rectWhy = a == 0 ? '$b⋅$fb=${_num(rect)}' : '$b⋅$fb−$a⋅$fa=${_num(rect)}';
    return _item(
      'i18a_horiz',
      'hz18a_inv',
      '증가함수 f(x)=${_polyHi(coeffs)}의 역함수를 g라 하자. ∫_{$fa}^{$fb}g(y) dy의 값은?',
      opts,
      'f($a)=$fa, f($b)=$fb이므로 ∫_{$a}^{$b}f(x) dx+∫_{$fa}^{$fb}g(y) dy=$rectWhy이에요. ∫_{$a}^{$b}f(x) dx=${_num(intF)}이므로 구하는 값은 ${_num(rect)}−${_num(intF)}=${_num(ans)}예요. g의 식은 구하지 않아도 돼요.',
      {'value': _val(ans)},
    );
  }

  // ── Word 22 → H-INT-19 ──
  static String _tq(int a, int b) => _polyHi([a, b], 't');

  static IntegralItem? _tr19Mix(Random r) {
    final modes = [_tr19Lin, _tr19Quad, _tr19Time];
    return modes[r.nextInt(modes.length)](r);
  }

  /// v=a(t−s), 출발 위치 x0. 위치 x0−as²/2.
  static IntegralItem? _tr19Lin(Random r) {
    final a = const [-4, -3, -2, -1, 1, 2, 3, 4][r.nextInt(8)];
    final s = 1 + r.nextInt(5);
    final x0 = r.nextInt(11) - 5;
    if ((a * s * s).isOdd) return null;
    final disp = -a * s * s ~/ 2;
    final pos = x0 + disp;
    final opts = _opts5(pos, [disp, x0, s, 0, x0 - disp]);
    if (opts == null) return null;
    return _item(
      'i19_turn',
      'tr19_lin',
      '시각 t≥0에서 속도가 v(t)=${_tq(a, -a * s)}이고 출발 위치가 ${_n(x0)}인 점이 있다. 처음 운동 방향을 바꿀 때의 위치는?',
      opts,
      'v=0인 시각은 t=$s이고, 그 앞뒤에서 부호가 ${a > 0 ? '음에서 양' : '양에서 음'}으로 바뀌어요. 위치는 ${_n(x0)}+∫_{0}^{$s}(${_tq(a, -a * s)}) dt=${_n(x0)}${disp < 0 ? '' : '+'}${_n(disp)}=${_n(pos)}이에요. 변위만 적거나 출발 위치를 빠뜨리면 안 돼요.',
      {'unknown': pos},
    );
  }

  /// v=(t−p)(t−q), 0<p<q. 처음 전환은 t=p. 위치 x0+p²q/2−p³/6.
  static IntegralItem? _tr19Quad(Random r) {
    final p = 1 + r.nextInt(3);
    final q = p + 1 + r.nextInt(4);
    final x0 = r.nextInt(9) - 4;
    final disp = Rational(p * p * q, 2) - Rational(p * p * p, 6);
    final pos = Rational(x0) + disp;
    final opts = _opts5R(pos, [disp, Rational(x0), Rational(p), Rational(x0) - disp, Rational(q)]);
    if (opts == null) return null;
    final v = _polyHi([1, -(p + q), p * q], 't');
    return _item(
      'i19_turn',
      'tr19_quad',
      '시각 t≥0에서 속도가 v(t)=$v이고 출발 위치가 ${_n(x0)}인 점이 있다. 처음 운동 방향을 바꿀 때의 위치는?',
      opts,
      'v(t)=(t−$p)(t−$q)이므로 t=$p에서 처음으로 부호가 양에서 음으로 바뀌어요. 위치는 ${_n(x0)}+∫_{0}^{$p}($v) dt=${_n(x0)}+${_num(disp)}=${_num(pos)}이에요.',
      {'value': _val(pos)},
    );
  }

  /// v=(t−p)²(t−q): t=p는 부호가 그대로라 방향 전환은 t=q뿐.
  static IntegralItem? _tr19Time(Random r) {
    final p = 1 + r.nextInt(5);
    final q = 1 + r.nextInt(6);
    if (p == q) return null;
    final m = r.nextBool() ? 1 : -1;
    final coeffs = [m, -m * (2 * p + q), m * (p * p + 2 * p * q), -m * p * p * q];
    final opts = _opts5(q, [p, 0, p + q, (q - p).abs(), 2 * p]);
    if (opts == null) return null;
    final v = _polyHi(coeffs, 't');
    final fac = '${m < 0 ? '−' : ''}(t−$p)²(t−$q)';
    return _item(
      'i19_turn',
      'tr19_time',
      '시각 t>0에서 속도가 v(t)=$v인 점이 운동 방향을 바꾸는 시각은?',
      opts,
      'v(t)=$fac예요. t=$p에서도 v=0이지만 (t−$p)²≥0이라 앞뒤 부호가 같으므로 방향을 바꾸지 않아요. 부호가 바뀌는 것은 t=$q뿐이에요.',
      {'unknown': q},
    );
  }

  static IntegralItem? _rt19Mix(Random r) {
    final modes = [_rt19Dist, _rt19Time, _rt19Upto];
    return modes[r.nextInt(modes.length)](r);
  }

  /// v=a(t−s): 복귀 T=2s, 거리 |a|s².
  static IntegralItem? _rt19Dist(Random r) {
    final a = const [-3, -2, -1, 1, 2, 3, 4][r.nextInt(7)];
    final s = 1 + r.nextInt(6);
    final dist = Rational(a.abs() * s * s);
    final opts = _opts5R(dist, [
      Rational(0),
      Rational(a.abs() * s * s, 2),
      Rational(2 * s),
      Rational(s),
      -dist,
    ]);
    if (opts == null) return null;
    final v = _tq(a, -a * s);
    return _item(
      'i19_return',
      'rt19_dist',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 출발한 뒤 처음 원점으로 돌아올 때까지 움직인 거리는?',
      opts,
      '변위 ∫_{0}^{T}($v) dt=0에서 복귀 시각은 T=${2 * s}예요. 방향은 t=$s에서 바뀌므로 거리는 ∫_{0}^{${2 * s}}|$v| dt=${_num(dist)}이에요. 변위 0과 구별해요.',
      {'value': _val(dist)},
    );
  }

  /// 복귀 시각. 일차: T=2s. 이차: 변위 m(t³−ct²) → T=c, 방향 전환 2c/3.
  static IntegralItem? _rt19Time(Random r) {
    if (r.nextBool()) {
      final a = const [-3, -2, -1, 1, 2, 3][r.nextInt(6)];
      final s = 1 + r.nextInt(7);
      final opts = _opts5R(Rational(2 * s), [Rational(s), Rational(0), Rational(4 * s), Rational(a.abs() * s * s)]);
      if (opts == null) return null;
      final v = _tq(a, -a * s);
      return _item(
        'i19_return',
        'rt19_time',
        '원점에서 출발하고 속도가 v(t)=$v인 점이 출발한 뒤 처음 원점으로 돌아오는 시각은?',
        opts,
        '복귀는 변위가 0인 때예요. ∫_{0}^{T}($v) dt=0을 정리하면 T(T−${2 * s})=0이므로 T=${2 * s}예요. t=$s는 방향을 바꾸는 시각이에요.',
        {'value': _val(Rational(2 * s))},
      );
    }
    final m = 1 + r.nextInt(2);
    final c = 2 + r.nextInt(6);
    final v = _polyHi([3 * m, -2 * m * c, 0], 't');
    final turn = Rational(2 * c, 3);
    final opts = _opts5R(Rational(c), [turn, Rational(0), Rational(2 * c), Rational(c, 2)]);
    if (opts == null) return null;
    return _item(
      'i19_return',
      'rt19_time',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 출발한 뒤 처음 원점으로 돌아오는 시각은?',
      opts,
      '변위는 ∫_{0}^{T}($v) dt=${_polyHi([m, -m * c, 0, 0], 'T')}=${m == 1 ? '' : '$m'}T²(T−$c)이므로 T>0인 복귀 시각은 $c이에요. v=0인 t=${_num(turn)}는 방향을 바꾸는 시각이에요.',
      {'value': _val(Rational(c))},
    );
  }

  /// v=a(t−s), 0부터 k(>s)까지 거리 |a|(s²+(k−s)²)/2.
  static IntegralItem? _rt19Upto(Random r) {
    final a = const [-2, -1, 1, 2, 3][r.nextInt(5)];
    final s = 1 + r.nextInt(4);
    final k = s + 1 + r.nextInt(s + 2);
    final first = Rational(a.abs() * s * s, 2);
    final second = Rational(a.abs() * (k - s) * (k - s), 2);
    final dist = first + second;
    final disp = Rational(a * (k * k - 2 * s * k), 2);
    final opts = _opts5R(dist, [disp, -disp, first, second, Rational(0)]);
    if (opts == null) return null;
    final v = _tq(a, -a * s);
    return _item(
      'i19_return',
      'rt19_upto',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 시각 t=0부터 t=$k까지 움직인 거리는?',
      opts,
      't=$s에서 방향이 바뀌므로 구간을 나눠요. ∫_{0}^{$s}|v| dt=${_num(first)}, ∫_{$s}^{$k}|v| dt=${_num(second)}이므로 거리는 ${_num(dist)}예요. 변위 ∫_{0}^{$k}v dt=${_num(disp)}와 구별해요.',
      {'value': _val(dist)},
    );
  }

  static IntegralItem? _th19Mix(Random r) {
    final modes = [_th19Max, _th19Back, _th19Graph];
    return modes[r.nextInt(modes.length)](r);
  }

  static const _th19Unit = '(단, 높이의 단위는 m, 시간의 단위는 초)';

  /// v=bs−bt, 높이 h0. 최고 높이 h0+bs²/2 (t=s).
  static IntegralItem? _th19Max(Random r) {
    final b = const [2, 4, 10][r.nextInt(3)];
    final s = 1 + r.nextInt(4);
    final h0 = r.nextInt(11);
    final rise = b * s * s ~/ 2;
    final top = h0 + rise;
    final opts = _opts5(top, [h0, rise, s, b * s, h0 + 2 * rise]);
    if (opts == null) return null;
    final v = _tq(-b, b * s);
    final where = h0 == 0 ? '지면에서' : '지면으로부터 높이 ${h0}m인 곳에서';
    return _item(
      'i19_throw',
      'th19_max',
      '$where 물체를 위로 던졌다. t초 후의 속도가 v(t)=$v (m/s)일 때, 물체의 최고 높이는? $_th19Unit',
      opts,
      'v=0인 t=$s에서 부호가 양에서 음으로 바뀌므로 이때가 최고점이에요. 최고 높이는 $h0+∫_{0}^{$s}($v) dt=$h0+$rise=$top이에요.',
      {'unknown': top},
    );
  }

  /// 처음 높이로 돌아오는 시각 2s 또는 지면에 닿는 시각.
  static IntegralItem? _th19Back(Random r) {
    final b = const [2, 4, 10][r.nextInt(3)];
    final s = 1 + r.nextInt(5);
    final h0 = 1 + r.nextInt(12);
    final opts = _opts5(2 * s, [s, h0, b * s, 4 * s, 0]);
    if (opts == null) return null;
    final v = _tq(-b, b * s);
    return _item(
      'i19_throw',
      'th19_back',
      '지면으로부터 높이 ${h0}m인 곳에서 물체를 위로 던졌다. t초 후의 속도가 v(t)=$v (m/s)일 때, 물체가 다시 처음 높이로 돌아오는 시각은? $_th19Unit',
      opts,
      '처음 높이로 돌아온다는 것은 변위가 0이라는 뜻이에요. ∫_{0}^{T}($v) dt=${b * s}T−${b ~/ 2 == 1 ? '' : '${b ~/ 2}'}T²=0에서 T=${2 * s}이에요. t=$s는 최고점에 이르는 시각이에요.',
      {'unknown': 2 * s},
    );
  }

  /// 선분 (0,p)–(T,p−mT), t0=p/m. 거리 또는 변위.
  static IntegralItem? _th19Graph(Random r) {
    final m = 1 + r.nextInt(2);
    final t0 = 1 + r.nextInt(5);
    final T = t0 + 1 + r.nextInt(4);
    final p = m * t0;
    final q = p - m * T;
    final up = Rational(p * t0, 2);
    final down = Rational(-q * (T - t0), 2);
    final askDist = r.nextBool();
    final ans = askDist ? up + down : up - down;
    if (!askDist && ans.numerator == 0) return null;
    final opts = _opts5R(ans, [askDist ? up - down : up + down, up, down, Rational(t0)]);
    if (opts == null) return null;
    return _item(
      'i19_throw',
      'th19_graph',
      '속도-시간 그래프가 두 점 (0,$p), ($T,${_n(q)})를 잇는 선분이다. 시각 0부터 $T까지 ${askDist ? '움직인 거리는?' : '위치의 변화량(변위)은?'}',
      opts,
      '선분은 t=$t0에서 시간축과 만나요. 위쪽 삼각형의 넓이는 ${_num(up)}, 아래쪽은 ${_num(down)}이므로 ${askDist ? '거리는 두 넓이의 합 ${_num(ans)}' : '변위는 (위)−(아래)=${_num(ans)}'}예요.',
      {'value': _val(ans)},
    );
  }

  // ── Word 23 → H-INT-19-1 [심화] ──
  static const _mt19aPair = '두 점 P, Q의 속도 v₁(t), v₂(t)의 차가 v₁(t)−v₂(t)=';

  static IntegralItem? _mt19aMix(Random r) {
    final modes = [_mt19aSum, _mt19aDiff, _mt19aFirst];
    return modes[r.nextInt(modes.length)](r);
  }

  /// 같은 출발점, 상대 위치 T(T−a)(T−b): 상대 속도 3t²−2(a+b)t+ab.
  static IntegralItem? _mt19aSum(Random r) {
    final a = 1 + r.nextInt(6);
    final b = a + 1 + r.nextInt(6);
    final rel = _polyHi([3, -2 * (a + b), a * b], 't');
    final ans = Rational(a + b);
    final opts = _opts5R(ans, [Rational(0), Rational(a), Rational(b), Rational(2 * (a + b), 3), Rational(a * b)]);
    if (opts == null) return null;
    return _item(
      'i19a_meet',
      'mt19a_sum',
      '원점에서 동시에 출발한 $_mt19aPair$rel이다. 출발한 뒤 두 점이 만나는 모든 시각의 합은?',
      opts,
      '같은 곳에서 출발했으므로 위치의 차는 ∫_{0}^{T}($rel) dt=${_polyHi([1, -(a + b), a * b, 0], 'T')}=T(T−$a)(T−$b)예요. T>0인 만나는 시각은 $a, $b이고 합은 ${a + b}예요. 속도의 차가 0인 시각의 합 ${_num(Rational(2 * (a + b), 3))}과 헷갈리면 안 돼요.',
      {'value': _val(ans)},
    );
  }

  /// P는 위치 ab, Q는 원점. 상대 속도 2t−(a+b) → 위치의 차 (T−a)(T−b).
  static IntegralItem? _mt19aDiff(Random r) {
    final a = 1 + r.nextInt(5);
    final b = a + 1 + r.nextInt(6);
    final m = 1 + r.nextInt(2);
    final rel = _polyHi([2 * m, -m * (a + b)], 't');
    final d = m * a * b;
    final ans = a + b;
    final opts = _opts5(ans, [a, b, d, 0, (a + b).isEven ? (a + b) ~/ 2 : a + b + 2]);
    if (opts == null) return null;
    return _item(
      'i19a_meet',
      'mt19a_diff',
      '점 P는 위치 $d, 점 Q는 원점에서 동시에 출발하고, $_mt19aPair$rel이다. 두 점이 만나는 모든 시각의 합은?',
      opts,
      '위치의 차는 $d+∫_{0}^{T}($rel) dt=${_polyHi([m, -m * (a + b), d], 'T')}=${m == 1 ? '' : '$m'}(T−$a)(T−$b)예요. 이 값이 0인 시각은 $a, $b이고 합은 $ans이에요. 처음 위치의 차를 빠뜨리면 안 돼요.',
      {'unknown': ans},
    );
  }

  /// 처음 만나는 시각. m(ct−t²) → 3c/2, 또는 3t²−2(a+b)t+ab → a.
  static IntegralItem? _mt19aFirst(Random r) {
    if (r.nextBool()) {
      final c = const [2, 4, 6, 8, 10][r.nextInt(5)];
      final m = 1 + r.nextInt(3);
      final rel = _polyHi([-m, m * c, 0], 't');
      final ans = 3 * c ~/ 2;
      final opts = _opts5(ans, [c, 0, c ~/ 2, 3 * c]);
      if (opts == null) return null;
      return _item(
        'i19a_meet',
        'mt19a_first',
        '원점에서 동시에 출발한 $_mt19aPair$rel이다. 출발한 뒤 처음 만나는 시각은?',
        opts,
        '위치의 차는 ∫_{0}^{T}($rel) dt=${m == 1 ? '' : '$m'}T²(${c ~/ 2}−(T)/(3))예요. T>0에서 0이 되는 시각은 $ans이에요. t=$c일 때는 속도의 차가 0일 뿐 만남이 아니에요.',
        {'unknown': ans},
      );
    }
    final a = 1 + r.nextInt(5);
    final b = a + 1 + r.nextInt(5);
    final rel = _polyHi([3, -2 * (a + b), a * b], 't');
    final opts = _opts5(a, [b, a + b, 0, a * b]);
    if (opts == null) return null;
    return _item(
      'i19a_meet',
      'mt19a_first',
      '원점에서 동시에 출발한 $_mt19aPair$rel이다. 출발한 뒤 처음 만나는 시각은?',
      opts,
      '위치의 차는 ∫_{0}^{T}($rel) dt=T(T−$a)(T−$b)예요. T>0에서 처음 0이 되는 시각은 $a이에요.',
      {'unknown': a},
    );
  }

  static IntegralItem? _sp19aMix(Random r) {
    final modes = [_sp19aTotal, _sp19aBefore, _sp19aRange];
    return modes[r.nextInt(modes.length)](r);
  }

  /// v=m(3t²−6ht), x=m(t³−3ht²). 전환 2h, 복귀 3h.
  static int _sp19aX(int m, int h, int t) => m * (t * t * t - 3 * h * t * t);

  static String _sp19aV(int m, int h) => _polyHi([3 * m, -6 * m * h, 0], 't');

  static IntegralItem? _sp19aTotal(Random r) {
    final h = 1 + r.nextInt(2);
    final m = 1 + r.nextInt(3);
    final T = 2 * h + 1 + r.nextInt(h + 2);
    final turn = -_sp19aX(m, h, 2 * h);
    final xT = _sp19aX(m, h, T);
    final dist = 2 * turn + xT;
    final opts = _opts5(dist, [xT, turn, 0, turn + xT, 2 * dist]);
    if (opts == null) return null;
    final v = _sp19aV(m, h);
    return _item(
      'i19a_split',
      'sp19a_total',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 t=0부터 t=$T까지 움직인 거리는?',
      opts,
      'v=${3 * m}t(t−${2 * h})이므로 t=${2 * h}에서 방향이 바뀌어요. ∫_{0}^{${2 * h}}|v| dt=$turn, ∫_{${2 * h}}^{$T}|v| dt=${xT + turn}이므로 거리는 $dist이에요. 변위 x($T)=${_n(xT)}와 구별해요.',
      {'unknown': dist},
    );
  }

  static IntegralItem? _sp19aBefore(Random r) {
    final h = 1 + r.nextInt(2);
    final m = 1 + r.nextInt(3);
    final T = 1 + r.nextInt(2 * h - 1);
    final pos = _sp19aX(m, h, T);
    final dist = -pos;
    final turn = -_sp19aX(m, h, 2 * h);
    final opts = _opts5(dist, [pos, T, 2 * h, turn, 2 * dist]);
    if (opts == null) return null;
    final v = _sp19aV(m, h);
    return _item(
      'i19a_split',
      'sp19a_before',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 0<T<${2 * h}인 시각 T에 위치 ${_n(pos)}에 있다. t=0부터 t=T까지 움직인 거리는?',
      opts,
      'x(T)=${_polyHi([m, -3 * m * h, 0, 0], 'T')}=${_n(pos)}에서 0<T<${2 * h}인 해는 T=$T이에요. 이 구간에서는 v≤0이라 한 방향으로만 움직였으므로 거리는 |${_n(pos)}|=$dist이에요.',
      {'unknown': dist},
    );
  }

  static IntegralItem? _sp19aRange(Random r) {
    final h = 1 + r.nextInt(2);
    final m = 1 + r.nextInt(3);
    final a = 1 + r.nextInt(2 * h - 1);
    final b = 2 * h + 1 + r.nextInt(h + 2);
    final xa = _sp19aX(m, h, a);
    final xb = _sp19aX(m, h, b);
    final xt = _sp19aX(m, h, 2 * h);
    final dist = (xa - xt) + (xb - xt);
    final opts = _opts5(dist, [xb - xa, xa - xb, xb - xt, xa - xt, 0]);
    if (opts == null) return null;
    final v = _sp19aV(m, h);
    return _item(
      'i19a_split',
      'sp19a_range',
      '속도가 v(t)=$v인 점이 t=$a부터 t=$b까지 움직인 거리는?',
      opts,
      't=${2 * h}에서 방향이 바뀌므로 구간을 나눠요. ∫_{$a}^{${2 * h}}|v| dt=${xa - xt}, ∫_{${2 * h}}^{$b}|v| dt=${xb - xt}이므로 거리는 $dist이에요. 변위 ∫_{$a}^{$b}v dt=${_n(xb - xa)}와 구별해요.',
      {'unknown': dist},
    );
  }

  static IntegralItem? _kc19aMix(Random r) {
    final modes = [_kc19aLin, _kc19aQuad, _kc19aNext];
    return modes[r.nextInt(modes.length)](r);
  }

  static String _kc19aFrom(int x0) => x0 == 0 ? '원점에서 출발하고' : '출발 위치가 ${_n(x0)}이고';

  /// v=at−k, x(T)=x0+aT²/2−kT.
  static IntegralItem? _kc19aLin(Random r) {
    final a = 1 + r.nextInt(4);
    final T = 1 + r.nextInt(5);
    final k = r.nextInt(10) - 3;
    final x0 = r.nextBool() ? 0 : r.nextInt(9) - 3;
    if ((a * T * T).isOdd || k == 0) return null;
    final half = a * T * T ~/ 2;
    final X = x0 + half - k * T;
    final opts = _opts5(k, [X, T, x0, a, half]);
    if (opts == null) return null;
    final v = '${_polyHi([a, 0], 't')}−k';
    return _item(
      'i19a_const',
      'kc19a_lin',
      '${_kc19aFrom(x0)} 속도가 v(t)=$v인 점이 t=$T에서 위치 ${_n(X)}에 있다. 상수 k의 값은?',
      opts,
      '${x0 == 0 ? '' : '${_n(x0)}+'}∫_{0}^{$T}($v) dt=${x0 == 0 ? '' : '${_n(x0)}+'}$half−${T == 1 ? '' : '$T'}k=${_n(X)}이므로 k=${_n(k)}예요. 출발 위치를 빠뜨리거나 거리로 계산하면 안 돼요.',
      {'unknown': k},
    );
  }

  /// v=3t²−k 또는 t²−k (T=3,6).
  static IntegralItem? _kc19aQuad(Random r) {
    final three = r.nextBool();
    final T = three ? 1 + r.nextInt(4) : (r.nextBool() ? 3 : 6);
    final k = r.nextInt(12) - 3;
    if (k == 0) return null;
    final cube = three ? T * T * T : T * T * T ~/ 3;
    final X = cube - k * T;
    final opts = _opts5(k, [T, X, cube, -k]);
    if (opts == null) return null;
    final v = '${three ? '3t²' : 't²'}−k';
    return _item(
      'i19a_const',
      'kc19a_quad',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 t=$T에서 위치 ${_n(X)}에 있다. 상수 k의 값은?',
      opts,
      'x($T)=∫_{0}^{$T}($v) dt=$cube−${T == 1 ? '' : '$T'}k=${_n(X)}이므로 k=${_n(k)}예요.',
      {'unknown': k},
    );
  }

  /// v=at−k, x(T1)=X1로 k를 정한 뒤 x(T2).
  static IntegralItem? _kc19aNext(Random r) {
    final a = const [2, 4][r.nextInt(2)];
    final k = 1 + r.nextInt(6);
    final t1 = 1 + r.nextInt(4);
    final t2 = t1 + 1 + r.nextInt(4);
    int x(int t) => a * t * t ~/ 2 - k * t;
    final x1 = x(t1);
    final ans = x(t2);
    final opts = _opts5(ans, [x1, k, a * t2 * t2 ~/ 2, a * t2 - k, 2 * ans]);
    if (opts == null) return null;
    final v = '${_polyHi([a, 0], 't')}−k';
    return _item(
      'i19a_const',
      'kc19a_next',
      '원점에서 출발하고 속도가 v(t)=$v인 점이 t=$t1에서 위치 ${_n(x1)}에 있다. t=$t2에서 이 점의 위치는?',
      opts,
      'x($t1)=${a * t1 * t1 ~/ 2}−${t1 == 1 ? '' : '$t1'}k=${_n(x1)}이므로 k=$k예요. x($t2)=∫_{0}^{$t2}(${_polyHi([a, -k], 't')}) dt=${_n(ans)}예요. 속도 v($t2)=${_n(a * t2 - k)}를 위치로 적으면 안 돼요.',
      {'unknown': ans},
    );
  }

  // ── Word 25 → H-INT-20 (통합 모의 · 기본) ──
  /// 통합 모의 유형은 앞 단원 생성기에서 하나를 골라 만든 뒤 모의 유형으로 다시 단다.
  static IntegralItem? _mockFrom(String mockType, List<String> sources, Random r) {
    final src = sources[r.nextInt(sources.length)];
    final item = _one(src, r);
    if (item == null) return null;
    final p = item.problem;
    return IntegralItem(
      problem: MathProblem(
        question: p.question,
        answer: p.answer,
        explanation: p.explanation,
        multipleChoiceGridLayout: p.multipleChoiceGridLayout,
        practiceTypeId: mockType,
        geometryExtras: p.geometryExtras,
      ),
      modeId: item.modeId,
      spec: {...item.spec, 'source': src},
    );
  }

  static const mockSources = <String, List<String>>{
    'i20_anti': [
      'i13_point',
      'i13_tangent',
      'i13_extrema',
      'i14_relation',
      'i14_sumdiff',
      'i14_piece',
    ],
    'i20_defint': [
      'i05_poly_value',
      'i05_expand_cancel',
      'i15_piece',
      'i15_abs',
      'i15_evenodd',
      'i15_period',
      'i16_fixed',
      'i16_coeff',
    ],
    'i20_motion': [
      'i17_ext',
      'i17_mm',
      'i17_lim',
      'i11_distance',
      'i19_turn',
      'i19_return',
      'i19_throw',
    ],
    'i20_area': [
      'i09_enclosed',
      'i10_intersect',
      'i10_swap',
      'i18_tan',
      'i18_equal',
      'i18_sym',
    ],
  };

  static IntegralItem? _m20Anti(Random r) =>
      _mockFrom('i20_anti', mockSources['i20_anti']!, r);
  static IntegralItem? _m20Defint(Random r) =>
      _mockFrom('i20_defint', mockSources['i20_defint']!, r);
  static IntegralItem? _m20Motion(Random r) =>
      _mockFrom('i20_motion', mockSources['i20_motion']!, r);
  static IntegralItem? _m20Area(Random r) =>
      _mockFrom('i20_area', mockSources['i20_area']!, r);

  // ── Word 26 → H-INT-20-1 (통합 모의 · 심화) ──
  static const mockSourcesAdvanced = <String, List<String>>{
    'i20a_func': [
      'i14a_product',
      'i14a_eqn',
      'i14a_nested',
      'i17a_xt',
      'i17a_outx',
      'i16_bound',
    ],
    'i20a_calc': [
      'i15a_absk',
      'i15a_symper',
      'i15a_minfn',
      'i17a_move',
      'i17_mm',
    ],
    'i20a_area': [
      'i18a_ext',
      'i18a_ratio',
      'i18a_horiz',
      'i19a_meet',
      'i19a_split',
      'i19a_const',
    ],
  };

  static IntegralItem? _m20aFunc(Random r) =>
      _mockFrom('i20a_func', mockSourcesAdvanced['i20a_func']!, r);
  static IntegralItem? _m20aCalc(Random r) =>
      _mockFrom('i20a_calc', mockSourcesAdvanced['i20a_calc']!, r);
  static IntegralItem? _m20aArea(Random r) =>
      _mockFrom('i20a_area', mockSourcesAdvanced['i20a_area']!, r);
}
