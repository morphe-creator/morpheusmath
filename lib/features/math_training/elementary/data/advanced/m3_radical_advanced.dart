/// 중3 「근호를 포함한 식의 계산」(대단원 `m3-radical`, 저장 기준 `중3-근호계산-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 근호의 곱셈 · 나눗셈, 분모의 유리화, 근호의 덧셈 · 뺄셈, 〈보기〉(계산 규칙), 풀이 비교(근호 안끼리 더하는 실수).
/// - Lv 3 심화: 곱셈 공식으로 전개, 유리수가 될 조건, 식의 값, 〈보기〉(전개 · 유리화 · 대소), 풀이 비교(분모가 두 항인 유리화).
/// - Lv 4 최상위: 소수 부분이 들어간 식, 켤레인 두 수의 식, 정사각형을 이어 붙인 도형의 둘레, 〈보기〉(여러 성질), 풀이 비교(x + 1/x).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_radical_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const List<int> _sf = [2, 3, 5, 6, 7, 10, 11];

Sd _r(int k, int s) => Sd(qn(0), qn(k), s);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Mul(Random r) {
  if (r.nextBool()) {
    final (a, b) = retry(() => (rnd(r, 2, 30), rnd(r, 2, 30)), ((int, int) v) {
      final (k, s) = m3SqParts(v.$1 * v.$2);
      return v.$1 != v.$2 && k > 1 && s > 1 && !m3IsSq(v.$1) && !m3IsSq(v.$2);
    });
    final (k, s) = m3SqParts(a * b);
    return m1Num('${m3Eul('√{$a} × √{$b}')} a√{b} 꼴로 나타낼 때 a + b의 값은? (a, b는 자연수이고, 그중 b가 가장 작도록)', k + s,
        trig('√{$a} × √{$b} = √{${a * b}}이고 ${a * b} = $k² × ${m3Raseo(s)} ${m3Yo('$k√{$s}')}. a + b = $k + $s = ${m3Yo(k + s)}.', '근호끼리 곱한 뒤 근호 안의 제곱인수를 밖으로 꺼내요.', '(√{a} × √{b})² = ab이고 둘 다 양수라서 √{a} × √{b} = √{ab}예요. 제곱인 인수는 근호 밖으로 꺼내 가장 간단히 해요.', '근호 안에 제곱인 인수가 남지 않았는지, 분모에 근호가 없는지 확인해요.'));
  }
  final (b, q) = retry(() => (rnd(r, 2, 7), rnd(r, 8, 50)), ((int, int) v) {
    final (k, s) = m3SqParts(v.$2);
    return k > 1 && s > 1 && !m3IsSq(v.$1);
  });
  final a = b * q;
  final (k, s) = m3SqParts(q);
  return m1Num('${m3Eul('√{$a} ÷ √{$b}')} a√{b} 꼴로 나타낼 때 a + b의 값은? (a, b는 자연수이고, 그중 b가 가장 작도록)', k + s,
      trig('√{$a} ÷ √{$b} = √{$a ÷ $b} = √{$q}이고 $q = $k² × ${m3Raseo(s)} ${m3Yo('$k√{$s}')}. a + b = ${m3Yo(k + s)}.', '근호끼리 나눈 뒤 근호 안의 제곱인수를 밖으로 꺼내요.', '{√{a}/√{b}}를 제곱하면 {a/b}라서 근호끼리 나눈 값은 근호 안의 몫과 같아요.', '근호 안에 제곱인 인수가 남지 않았는지, 분모에 근호가 없는지 확인해요.'));
}

ElemAdvancedItem _lv2Rat(Random r) {
  if (r.nextBool()) {
    final b = pick(r, const [2, 3, 5, 6, 7, 8, 12, 18, 20, 27]), a = rnd(r, 1, 12);
    final v = Sd(qn(0), qn(a, b), b);
    return m3SdChoice(r, '${m3Eun('{$a/√{$b}}')} 분모를 유리화하면?', v, [_r(a, b), Sd(qn(0), qn(1, b), b), Sd(qn(0), qn(b, a), b)],
        trig('분모와 분자에 ${m3Eul('√{$b}')} 곱하면 {${a == 1 ? '' : a}√{$b}/$b}이고, 간단히 하면 ${m3Yo(m3Sd(v))}.', '분모의 근호를 없애려면 분모와 같은 근호를 위아래에 곱해요.', '분모와 분자에 같은 수를 곱해도 분수의 값은 그대로이고, √{b} × √{b} = b라서 분모가 유리수가 돼요.', '근호 안에 제곱인 인수가 남지 않았는지, 분모에 근호가 없는지 확인해요.'));
  }
  final (a, b) = retry(() => (rnd(r, 2, 15), pick(r, const [2, 3, 5, 6, 7, 10])), ((int, int) v) => !m3IsSq(v.$1) && v.$1 != v.$2);
  final v = Sd(qn(0), qn(1, b), a * b);
  return m3SdChoice(r, '${m3Eun('{√{$a}/√{$b}}')} 분모를 유리화하면?', v, [Sd(qn(0), qn(1, a), a * b), _r(1, a * b), Sd(qn(0), qn(a, b), b)],
      trig('분모와 분자에 ${m3Eul('√{$b}')} 곱하면 {√{${a * b}}/$b}이고, 간단히 하면 ${m3Yo(m3Sd(v))}.', '분모와 같은 근호를 위아래에 곱해요.', '같은 근호를 곱하면 분모가 그 근호 안의 수가 되어 유리수로 바뀌고, 위아래에 곱했으니 값은 그대로예요.', '근호 안에 제곱인 인수가 남지 않았는지, 분모에 근호가 없는지 확인해요.'));
}

ElemAdvancedItem _lv2Add(Random r) {
  final s = pick(r, const [2, 3, 5, 6, 7]);
  final (p, q, t) = retry(() => (rnd(r, 1, 5), rnd(r, 2, 6), rnd(r, 1, 5)), ((int, int, int) v) => v.$1 + v.$2 - v.$3 != 0 && {v.$1, v.$2, v.$3}.length == 3);
  final a = p * p * s, b = q * q * s, c = t * t * s, k = p + q - t;
  final v = _r(k, s);
  return m3SdChoice(r, '${m3Eul('√{$a} + √{$b} − √{$c}')} 간단히 하면?', v, [_r(p + q + t, s), _r(k, a + b - c > 0 ? a + b - c : s + 1), _r(-k, s)],
      trig('√{$a} = ${m3Rad(p, s)}, √{$b} = ${m3Rad(q, s)}, √{$c} = ${m3Raseo(m3Rad(t, s))} 근호 안이 같은 것끼리 계산하면 ${m3Yo(m3Sd(v))}.', '근호 안을 가장 간단히 한 뒤 같은 근호끼리 계수만 더하고 빼요.', '근호는 문자처럼 같은 근호끼리만 동류항이라 근호 안을 가장 간단히 해서 같은 근호를 만든 뒤 계수끼리 계산해요.', '근호 안에 제곱인 인수가 남지 않았는지, 분모에 근호가 없는지 확인해요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt mul(bool t) {
    final (a, b) = retry(() => (rnd(r, 2, 20), rnd(r, 2, 20)), ((int, int) v) => m3SqParts(v.$1 * v.$2).$1 > 1 && m3SqParts(v.$1 * v.$2).$2 > 1 && v.$1 != v.$2);
    final (k, s) = m3SqParts(a * b);
    final shown = t ? m3Rad(k, s) : m3Rad(k + 1, s);
    return (text: '√{$a} × √{$b} = $shown이다.', truth: t, why: '√{${a * b}} = ${m3Yo(m3Rad(k, s))}');
  }

  HapStmt rat(bool t) {
    final b = pick(r, const [2, 3, 5, 6, 7]), a = rnd(r, 2, 9) * b;
    final v = Sd(qn(0), qn(a, b), b);
    final shown = t ? m3Sd(v) : m3Rad(a, b);
    return (text: '{$a/√{$b}} = $shown이다.', truth: t, why: '분모와 분자에 ${m3Eul('√{$b}')} 곱하면 ${m3Yo(m3Sd(v))}');
  }

  HapStmt add(bool t) {
    final s = pick(r, const [2, 3, 5]), p = rnd(r, 1, 4), q = rnd(r, 2, 5);
    final a = p * p * s, b = q * q * s;
    final shown = t ? m3Rad(p + q, s) : '√{${a + b}}';
    return (text: '√{$a} + √{$b} = $shown이다.', truth: t, why: '${m3Rad(p, s)} + ${m3Rad(q, s)} = ${m3Yo(m3Rad(p + q, s))}');
  }

  return m1Hap('다음 계산에 대하여', m3Uniq(r, [mul, rat, add]), '곱셈 · 나눗셈은 근호 안끼리, 덧셈 · 뺄셈은 같은 근호끼리 계산해요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final s = pick(r, const [2, 3, 5, 6]);
  final (p, q) = retry(() => (rnd(r, 1, 4), rnd(r, 2, 5)), ((int, int) v) => v.$1 != v.$2);
  final a = p * p * s, b = q * q * s;
  final right = m3Rad(p + q, s), bad = m3Rad(1, a + b);
  return m3Compare(
      r,
      '√{$a} + √{$b}의 값은?',
      '√{$a} = ${m3Rad(p, s)}, √{$b} = ${m3Rad(q, s)}이므로 √{$a} + √{$b} = $right이다. 따라서 답은 $right이다.',
      '√{$a} + √{$b} = √{$s}($p + $q)이므로 $right이다. 따라서 답은 $right이다.',
      '근호 안끼리 더하면 √{$a} + √{$b} = √{${a + b}} = $bad이다. 따라서 답은 $bad이다.',
      right,
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(right)}.' : '√{a} + √{b}는 √{a + b}가 아니에요. 같은 근호로 바꾸어 계수를 더하면 ${m3Yo(right)}.', '근호 안끼리 더하는 계산은 없어요. 먼저 간단히 해서 같은 근호를 만들어요.', '√{4} + √{9} = 5인데 √{13}은 5가 아니듯 근호 안끼리 더하면 값이 달라져요.'));
}

ElemAdvancedItem m3RadicalLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Mul(r),
      1 => _lv2Rat(r),
      2 => _lv2Add(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Exp(Random r) {
  if (r.nextBool()) {
    final b = pick(r, _sf), a = rnd(r, 1, 6), c = rnd(r, 1, 6);
    final v = (Sd.i(a) + _r(1, b)) * (Sd.i(c) - _r(1, b));
    return m3SdChoice(r, '${m3Eul('($a + √{$b})($c − √{$b})')} 전개하여 간단히 하면?', v, [Sd.i(a * c - b) + _r(a + c, b), Sd.i(a * c + b) + _r(c - a, b), Sd.i(a * c - b) + _r(a - c, b)],
        trig('$a × $c − ${m3Rad(a, b)} + ${m3Rad(c, b)} − (√{$b})² = ${m3Raseo('${a * c} − $b + (${mn(c - a)})√{$b}')} ${m3Yo(m3Sd(v))}.', '분배법칙으로 네 번 곱하고, (√{a})² = a를 써요.', '분배법칙으로 모든 항을 한 번씩 곱하고, 같은 근호를 곱하면 근호 안의 수가 되니 정리하면 돼요.'));
  }
  final (m, n) = retry(() => (pick(r, const [2, 3, 5, 6, 7]), pick(r, const [2, 3, 5, 6, 7, 10])), ((int, int) v) => v.$1 != v.$2 && !m3IsSq(v.$1 * v.$2));
  final v = Sd.i(m + n) + _r(2, m * n);
  return m3SdChoice(r, '(√{$m} + √{$n})²을 전개하여 간단히 하면?', v, [Sd.i(m + n), Sd.i(m + n) + _r(1, m * n), Sd.i(m + n) - _r(2, m * n)],
      trig('(√{$m})² + 2√{$m}√{$n} + (√{$n})² = ${m3Raseo('$m + $n + 2√{${m * n}}')} ${m3Yo(m3Sd(v))}.', '(a + b)² = a² + 2ab + b²에서 가운데 2ab를 빠뜨리지 않아요.', '(a + b)² = a² + 2ab + b²에서 a, b 자리에 근호가 들어가도 가운데 항 2ab는 그대로 생겨요.'));
}

ElemAdvancedItem _lv3RatCond(Random r) {
  final s = pick(r, _sf), p = rnd(r, 1, 6), q = rnd(r, 1, 4), rr = rnd(r, 1, 12), t = rnd(r, 1, 9);
  final v = qn(rr, q);
  final expr = 'a($p − ${m3Rad(q, s)}) + ${m3Rad(rr, s)} − $t';
  return m1QAns(r, '${m3I(expr)} 유리수가 되도록 하는 유리수 a의 값은?', v, [qn(-rr, q), qn(q, rr), qadd(v, qn(1)), qn(rr * p, q)],
      trig('정리하면 ${m3Yo('${term(p, 'a')} − $t + ($rr − ${term(q, 'a')})√{$s}')}. √{$s}의 계수가 0이어야 해서 ${term(q, 'a')} = ${m3Raseo(rr)} a = ${m3Yo(qs(v))}.', '유리수가 되려면 무리수 부분의 계수가 0이어야 해요.', '√{k}가 무리수이면 유리수 계수를 곱해 유리수가 되는 경우는 계수가 0일 때뿐이에요.'));
}

ElemAdvancedItem _lv3Val(Random r) {
  final a = rnd(r, 1, 5) * (r.nextBool() ? 1 : -1), b = pick(r, _sf), c = rnd(r, -6, 9);
  final v = b - a * a + c;
  final x = m3Sd(Sd.i(a) + _r(1, b));
  final e = poly([(1, 'x²'), (-2 * a, 'x'), (c, '')]);
  final lhs = a > 0 ? 'x − $a' : 'x + ${-a}', mid = poly([(1, 'x²'), (-2 * a, 'x')]);
  return m3Ans(r, 'x = $x일 때, $e의 값은?', Sd.i(v), [Sd.i(b + a * a + c), Sd.i(v + 2 * a), Sd.i(b + c)],
      trig('$lhs = √{$b}의 양변을 제곱하면 $mid + ${a * a} = ${m3Raseo(b)} $mid = ${m3Yo(mn(b - a * a))}. 구하는 값은 ${m3Yo(mn(v))}.', '근호가 있는 x는 근호만 한쪽에 남기고 제곱해서 식을 만들어요.', '근호가 한쪽에만 있으면 양변을 제곱했을 때 근호가 사라져서 유리수 계수의 식을 얻을 수 있어요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt sq(bool t) {
    final (p, q) = retry(() => (pick(r, const [2, 3, 5, 6]), pick(r, const [2, 3, 5, 7, 10])), ((int, int) v) => v.$1 != v.$2 && !m3IsSq(v.$1 * v.$2));
    final real = Sd.i(p + q) + _r(2, p * q);
    return (text: '(√{$p} + √{$q})² = ${t ? m3Sd(real) : '${p + q}'}이다.', truth: t, why: '가운데 항 ${m3I('2√{${p * q}}')} 있어서 ${m3Yo(m3Sd(real))}');
  }

  HapStmt rat(bool t) {
    final (a, b) = retry(() => (pick(r, const [2, 3, 5, 6, 7, 10, 11]), rnd(r, 1, 3)), ((int, int) v) => v.$1 - v.$2 * v.$2 > 0);
    final d = a - b * b, c = d * rnd(r, 1, 3);
    final real = (Sd.i(b) + _r(1, a)).scale(qn(c, d));
    final fake = (_r(1, a) - Sd.i(b)).scale(qn(c, d));
    return (text: '{$c/√{$a} − $b} = ${t ? m3Sd(real) : m3Sd(fake)}이다.', truth: t, why: '분모와 분자에 √{$a} + ${m3Eul(b)} 곱하면 ${m3Yo(m3Sd(real))}');
  }

  HapStmt cmp(bool t) {
    final (p, q, u, w) = retry(() => (rnd(r, 2, 5), pick(r, const [2, 3, 5, 6, 7]), rnd(r, 2, 5), pick(r, const [2, 3, 5, 6, 7])), ((int, int, int, int) v) => v.$1 * v.$1 * v.$2 != v.$3 * v.$3 * v.$4 && v.$2 != v.$4);
    final big = p * p * q > u * u * w;
    final sym = (big == t) ? '>' : '<';
    return (text: '$p√{$q} $sym $u√{$w}이다.', truth: t, why: '$p√{$q} = √{${p * p * q}}이고 $u√{$w} = ${m3Raseo('√{${u * u * w}}')} ${big ? '왼쪽이 커요' : '오른쪽이 커요'}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [sq, rat, cmp]), '전개는 곱셈 공식, 유리화는 켤레, 대소는 근호 안으로 넣어 비교해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (a, b) = retry(() => (pick(r, const [2, 3, 5, 6, 7, 10, 11]), rnd(r, 1, 3)), ((int, int) v) => v.$1 - v.$2 * v.$2 > 0);
  final d = a - b * b, c = d * rnd(r, 1, 3);
  final right = m3Sd((Sd.i(b) + _r(1, a)).scale(qn(c, d)));
  final bad = m3Sd((_r(1, a) - Sd.i(b)).scale(qn(c, d)));
  return m3Compare(
      r,
      '{$c/√{$a} − $b}의 분모를 유리화한 값은?',
      '분모와 분자에 √{$a} + ${m3Eul(b)} 곱하면 분모는 (√{$a})² − $b² = ${m3Raseo(d)} 값은 $right이다. 따라서 답은 $right이다.',
      '(√{$a} − $b)(√{$a} + $b) = ${m3I(d)} 되므로 분자에 √{$a} + ${m3Eul(b)} 곱한 ${m3Eul('${c == 1 ? '' : c}(√{$a} + $b)')} ${m1Ro(d)} 나누면 $right이다. 따라서 답은 $right이다.',
      '분모와 분자에 √{$a} − ${m3Eul(b)} 곱하면 분모가 $d이고 분자는 ${c == 1 ? '' : c}(√{$a} − $b)이므로 $bad이다. 따라서 답은 $bad이다.',
      right,
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(right)}.' : '분모가 √{$a} − $b일 때는 √{$a} + ${m3Eul(b)} 곱해야 합차 공식으로 근호가 없어져요. 바른 답은 ${m3Yo(right)}.', '분모가 두 항이면 가운데 부호만 바꾼 식(켤레)을 위아래에 곱해요.', '(a − b)(a + b) = a² − b²이라서 근호가 제곱되어 분모가 유리수가 돼요.'));
}

ElemAdvancedItem m3RadicalLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Exp(r),
      1 => _lv3RatCond(r),
      2 => _lv3Val(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Frac(Random r) {
  final n = pick(r, const [2, 3, 5, 6, 7, 8, 10, 11, 12, 13, 14, 15, 17, 18, 19, 20]), k = m3Isqrt(n);
  if (r.nextBool()) {
    final v = n - k * k;
    return m1Num('√{$n}의 소수 부분을 a라 할 때, a(a + ${2 * k})의 값은?', v,
        trig('$k < √{$n} < ${m3Raseo(k + 1)} a = √{$n} − ${m3Yo(k)}. a + ${2 * k} = √{$n} + ${m3Raseo(k)} a(a + ${2 * k}) = (√{$n} − $k)(√{$n} + $k) = $n − ${k * k} = ${m3Yo(v)}.', '소수 부분을 근호로 쓰면 합차 공식이 보여요.', '소수 부분 = √{n} − (정수 부분)이라서 식에 넣으면 (√{n} − k)(√{n} + k)처럼 합차 꼴이 나와요.'));
  }
  final v = (_r(1, n) - Sd.i(k)).inv();
  return m3SdChoice(r, '√{$n}의 소수 부분을 a라 할 때, {1/a}의 값은?', v, [_r(1, n) - Sd.i(k), (_r(1, n) - Sd.i(k)).inv() - Sd.i(2 * k).scale(qn(1, n - k * k)), _r(1, n) + Sd.i(k + 1)],
      trig('a = √{$n} − ${m3Raseo(k)} {1/a} = {1/√{$n} − $k}이고 분모와 분자에 √{$n} + ${m3Eul(k)} 곱하면 ${m3Yo(m3Sd(v))}.', '소수 부분은 (무리수) − (정수 부분)이고, 역수는 유리화해요.', '수 = 정수 부분 + 소수 부분이라 소수 부분은 무리수에서 정수 부분을 뺀 값이고, 역수는 켤레를 곱해 유리화해요.'));
}

ElemAdvancedItem _lv4Sym(Random r) {
  final (p, q) = retry(() => (rnd(r, 1, 5), pick(r, const [2, 3, 5, 6, 7, 10, 11])), ((int, int) v) => v.$1 * v.$1 != v.$2);
  final x = m3Sd(Sd.i(p) + _r(1, q)), y = m3Sd(Sd.i(p) - _r(1, q));
  final s = 2 * p, pr = p * p - q;
  final head = 'x = $x, y = $y일 때,';
  final why0 = 'x + y = ${m3Wa(s)} xy = $p² − $q = ${m3Raseo(mn(pr))}';
  switch (r.nextInt(3)) {
    case 0:
      final v = s * s - 2 * pr;
      return m1QAns(r, '$head x² + y²의 값은?', qn(v), [qn(s * s + 2 * pr), qn(s * s), qn(v + 2)],
          trig('$why0 x² + y² = (x + y)² − 2xy = ${s * s} − 2 × ${pn(pr)} = ${m3Yo(mn(v))}.', '켤레인 두 수는 합과 곱이 유리수라서 합 · 곱으로 바꿔요.', '켤레인 두 수를 더하면 근호가 지워지고 곱하면 제곱의 차라서 근호가 사라져요. 그래서 합과 곱으로 바꾸면 계산이 깔끔해요.'));
    case 1:
      final v = qn(s * s - 2 * pr, pr);
      return m1QAns(r, '$head {y/x} + {x/y}의 값은?', v, [qn(s * s + 2 * pr, pr), qn(s * s, pr), qneg(v), qadd(v, qn(1))],
          trig('$why0 {y/x} + {x/y} = (x² + y²) ÷ xy = ${s * s - 2 * pr} ÷ ${pn(pr)} = ${m3Yo(qs(v))}.', '통분하면 분자는 x² + y², 분모는 xy예요.', '{y/x} + {x/y}를 통분하면 분모 xy, 분자 x² + y²이 되어 합과 곱으로 나타낼 수 있어요.'));
    default:
      final v = pr * s;
      return m1QAns(r, '$head x²y + xy²의 값은?', qn(v), [qn(pr + s), qn(-v), qn(v + s)],
          trig('$why0 x²y + xy² = xy(x + y) = ${pn(pr)} × $s = ${m3Yo(mn(v))}.', '공통인수 xy로 묶으면 합과 곱만 남아요.', '두 항 모두 xy를 가지고 있어서 공통인수로 묶으면 x + y와 xy만으로 값이 정해져요.'));
  }
}

ElemAdvancedItem _lv4Perim(Random r) {
  final s = pick(r, const [2, 3, 5]);
  final (p, q) = retry(() => (rnd(r, 2, 5), rnd(r, 1, 4)), ((int, int) v) => v.$1 > v.$2);
  final a = p * p * s, b = q * q * s;
  final v = _r(4 * p + 2 * q, s);
  return m3SdChoice(r, '넓이가 각각 $a cm², $b cm²인 두 정사각형을 아랫변이 한 직선 위에 놓이도록 겹치지 않게 이어 붙였다. 이 도형의 둘레의 길이는 몇 cm인가?', v, [_r(4 * p + 4 * q, s), _r(2 * p + 2 * q, s), _r(4 * p + 3 * q, s)],
      trig('두 정사각형의 한 변은 √{$a} = ${m3Wa(m3Rad(p, s))} √{$b} = ${m3Rad(q, s)} cm예요. 둘레는 큰 정사각형의 네 변과 작은 정사각형의 두 변을 더한 것과 같아서 4 × ${m3Rad(p, s)} + 2 × ${m3Rad(q, s)} = ${m3Yo(m3Sd(v))}.', '이어 붙인 도형의 둘레는 바깥을 감싸는 직사각형의 둘레와 같아요.', '이어 붙인 도형의 둘레를 이루는 선분을 바깥으로 밀어 보면 감싸는 직사각형의 가로와 세로가 되어 둘레가 같아요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt frac(bool t) {
    final n = pick(r, const [2, 3, 5, 6, 7, 10, 11, 13]), k = m3Isqrt(n);
    return (text: '√{$n}의 소수 부분을 a라 하면 a + ${t ? k : k + 1} = √{$n}이다.', truth: t, why: '정수 부분이 ${m3Raseo(k)} a = √{$n} − ${m3Yo(k)}');
  }

  HapStmt val(bool t) {
    final p = rnd(r, 1, 5), q = pick(r, _sf);
    final real = q - p * p;
    return (text: '${m3Myeon('x = $p + √{$q}')} x² − ${2 * p}x = ${mn(t ? real : q + p * p)}이다.', truth: t, why: '(x − $p)² = ${m3Raseo(q)} x² − ${2 * p}x = $q − $p² = ${m3Yo(mn(real))}');
  }

  HapStmt sum(bool t) {
    final (a, b) = retry(() => (rnd(r, 2, 15), rnd(r, 2, 15)), ((int, int) v) => v.$1 != v.$2 && !m3IsSq(v.$1) && !m3IsSq(v.$2));
    return (text: '√{$a} + √{$b} ${t ? '>' : '='} √{${a + b}}이다.', truth: t, why: '양변을 제곱하면 왼쪽은 ${m3Raseo('${a + b} + 2√{${a * b}}')} 왼쪽이 더 커요');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [frac, val, sum]), '소수 부분은 근호로, 식의 값은 제곱해서, 대소는 양변을 제곱해 비교해요.');
}

const List<(int, int)> _pell = [(2, 3), (3, 8), (4, 15), (5, 24), (6, 35), (7, 48), (8, 63), (9, 80)];

ElemAdvancedItem _lv4Compare(Random r) {
  final (p, q) = pick(r, _pell);
  final right = '${2 * p}', bad = m3Rad(2, q);
  return m3Compare(
      r,
      'x = $p + √{$q}일 때, x + {1/x}의 값은?',
      '{1/x} = {1/$p + √{$q}}이고 분모와 분자에 ${m3Eul('$p − √{$q}')} 곱하면 분모가 $p² − $q = 1이라 {1/x} = $p − √{$q}이다. 따라서 답은 $right이다.',
      'x − $p = √{$q}의 양변을 제곱하면 x² − ${2 * p}x + 1 = 0이고 양변을 x로 나누면 x + {1/x} = ${2 * p}이다. 따라서 답은 $right이다.',
      '{1/x} = −$p + √{$q}이므로 x + {1/x} = ($p + √{$q}) + (−$p + √{$q}) = $bad이다. 따라서 답은 $bad이다.',
      right,
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(right)}.' : '($p + √{$q})($p − √{$q}) = ${m3Raseo(1)} {1/x} = ${m3Yo('$p − √{$q}')}. 부호를 거꾸로 쓰면 안 돼요. 바른 답은 ${m3Yo(right)}.', '곱해서 1이 되는 짝을 찾으면 역수가 바로 보여요.', '곱이 1인 두 수는 서로 역수라서 짝을 찾으면 분수 계산 없이 역수가 바로 나와요.'));
}

ElemAdvancedItem m3RadicalLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Frac(r),
      1 => _lv4Sym(r),
      2 => _lv4Perim(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3RadicalLadder = ElemAdvancedLadder(
  unitId: 'm3-radical',
  treeId: '중3-근호계산-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '근호의 곱셈 · 나눗셈 · 유리화 · 덧셈',
      summary: '근호끼리 곱하고 나누어 간단히 하고, 분모를 유리화하며, 같은 근호끼리 더하고 빼요.',
      typeTitles: const ['근호의 곱셈과 나눗셈', '분모의 유리화', '근호의 덧셈과 뺄셈', '〈보기〉 계산 규칙', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3RadicalLv2,
      guideSource: m3RadicalGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '곱셈 공식 · 유리수가 될 조건 · 식의 값',
      summary: '곱셈 공식으로 근호가 든 식을 전개하고, 유리수가 될 조건과 근호가 든 x에 대한 식의 값을 구해요.',
      typeTitles: const ['곱셈 공식으로 전개', '유리수가 될 조건', '식의 값', '〈보기〉 전개 · 유리화 · 대소', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3RadicalLv3,
      guideSource: m3RadicalGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '소수 부분 · 켤레인 두 수 · 도형의 둘레',
      summary: '소수 부분을 근호로 써서 계산하고, 켤레인 두 수의 합과 곱으로 식의 값을 구하며, 근호가 든 길이로 둘레를 구해요.',
      typeTitles: const ['소수 부분이 들어간 식', '켤레인 두 수의 식', '정사각형을 이어 붙인 도형의 둘레', '〈보기〉 여러 성질', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3RadicalLv4,
      guideSource: m3RadicalGuideLv4,
    ),
  ],
);
