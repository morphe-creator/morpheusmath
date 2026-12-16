/// 중2 「식의 계산」(대단원 `m2-expr`, 저장 기준 `중2-식-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 지수법칙으로 지수 찾기, 단항식의 곱셈 · 나눗셈, 다항식 정리, 〈보기〉(지수법칙), 풀이 비교(거듭제곱의 거듭제곱).
/// - Lv 3 심화: 큰 수의 자릿수, 식의 대입, 식의 값, 〈보기〉(거듭제곱의 합 · 밑 바꾸기), 풀이 비교(자릿수).
/// - Lv 4 최상위: 소인수의 지수 합, 지수가 들어간 방정식, 각 자리 숫자의 합, 〈보기〉(다항식의 계산), 풀이 비교(잘못 계산한 식).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_expr_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 이차 다항식 글: ax² + bx + c.
String _q(int a, int b, int c) => poly([(a, 'x²'), (b, 'x'), (c, '')]);

/// x, y 일차식 글.
String _xy(int a, int b) => poly([(a, 'x'), (b, 'y')]);

/// 단항식 (계수, x 지수, y 지수).
typedef _M = (int, int, int);

String _mt((int, int, int) m) => m2Mono(m.$1, {'x': m.$2, 'y': m.$3});

/// 괄호로 감싼 단항식의 거듭제곱 글.
String _mp(_M m, int p) => p == 1 ? _mt(m) : '(${_mt(m)})${m2Sup('$p')}';

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Exp(Random r) {
  final b = pick<int>(r, const [2, 3, 5, 7]);
  switch (r.nextInt(4)) {
    case 0:
      final p = rnd(r, 2, 6), x = rnd(r, 2, 9);
      return m1Num('${m2Pow(b, 'x')} × ${pw(b, p)} = ${pw(b, x + p)}일 때, 자연수 x의 값은?', x,
          trig('같은 밑의 곱은 지수끼리 더해요. x + $p = ${x + p}이므로 x = ${yo(x)}.', '밑이 같으면 지수만 비교해요.', '같은 밑을 곱하면 곱한 횟수가 더해지니 지수가 더해지고, 양변의 밑이 같으면 지수끼리 같아야 해요.'));
    case 1:
      final p = rnd(r, 2, 5), x = rnd(r, 2, 6);
      return m1Num('(${pw(b, p)})ˣ = ${pw(b, p * x)}일 때, 자연수 x의 값은?', x,
          trig('거듭제곱의 거듭제곱은 지수끼리 곱해요. ${p}x = ${p * x}이므로 x = ${yo(x)}.', '괄호 밖 지수는 곱하기예요.', '(aᵐ)ⁿ은 aᵐ을 n번 곱한 것이라 a를 m × n번 곱한 것과 같아요.'));
    case 2:
      final x = rnd(r, 2, 8), p = rnd(r, 1, 8);
      return m1Num('${pw(b, x + p)} ÷ ${m2Pow(b, 'x')} = ${pw(b, p)}일 때, 자연수 x의 값은?', x,
          trig('같은 밑의 나눗셈은 지수끼리 빼요. ${x + p} − x = $p이므로 x = ${yo(x)}.', '나눗셈은 지수의 뺄셈이에요.', '같은 밑으로 나누면 분모와 분자에서 같은 개수만큼 약분되어 지수가 빠져요.'));
    default:
      final (base, k, big) = pick(r, const [(2, 2, 4), (2, 3, 8), (3, 2, 9), (5, 2, 25), (3, 3, 27), (2, 4, 16)]);
      final x = rnd(r, 2, 7);
      return m1Num('${m2Pow(big, 'x')} = ${pw(base, k * x)}일 때, 자연수 x의 값은?', x,
          trig('$big = ${yo(pw(base, k))}. 그래서 ${m2Pow(big, 'x')} = $base의 ${k}x제곱이고 ${k}x = ${k * x}, x = ${yo(x)}.', '밑을 같은 수로 바꾼 뒤 지수를 비교해요.', '밑이 다르면 지수를 비교할 수 없어서 4 = 2²처럼 같은 밑의 거듭제곱으로 바꿔 지수끼리 비교해요.'));
  }
}

ElemAdvancedItem _lv2Mono(Random r) {
  return retry(() {
    final p = rnd(r, 1, 3);
    final a = (pick<int>(r, const [-3, -2, -1, 1, 2, 3]), rnd(r, 1, 3), rnd(r, 0, 2));
    final b = (pick<int>(r, const [-4, -3, -2, 2, 3, 4, 6]), rnd(r, 0, 3), rnd(r, 1, 3));
    final top = ipow(a.$1, p) * b.$1;
    final divs = [for (var d = 2; d <= top.abs(); d++) if (top % d == 0) d];
    if (divs.isEmpty) return null;
    final cc = pick(r, divs) * (r.nextBool() ? 1 : -1);
    final c = (cc, rnd(r, 1, a.$2 * p + b.$2), rnd(r, 0, a.$3 * p + b.$3));
    final ans = (top ~/ cc, a.$2 * p + b.$2 - c.$2, a.$3 * p + b.$3 - c.$3);
    final w = <String>{
      for (final e in [
        (ans.$1 + (ans.$1 > 0 ? 1 : -1), ans.$2, ans.$3),
        (-ans.$1, ans.$2, ans.$3),
        (ans.$1, a.$2 + p + b.$2 - c.$2, ans.$3),
        (ans.$1, ans.$2, a.$3 + p + b.$3 - c.$3),
        (ans.$1, ans.$2 + 1, ans.$3),
        (ans.$1 * 2, ans.$2, ans.$3),
        (-ans.$1, ans.$2 + 1, ans.$3),
      ])
        if (e.$1 != 0) _mt(e),
    }..remove(_mt(ans));
    if (w.length < 4) return null;
    final prompt = '${_mp(a, p)} × ${_mt(b)} ÷ ${_mt(c)}${m1Eul(_mt(c)).substring(_mt(c).length)} 간단히 하면?';
    return m1Choice(r, prompt, _mt(ans), w,
        trig('계수는 ${pn(a.$1)}${p == 1 ? '' : m2Sup('$p')} × ${pn(b.$1)} ÷ ${pn(cc)} = ${mn(ans.$1)}, x의 지수는 ${a.$2 * p} + ${b.$2} − ${c.$2} = ${ans.$2}, y의 지수는 ${a.$3 * p} + ${b.$3} − ${c.$3} = ${yo(ans.$3)}. 그래서 답은 ${yo(_mt(ans))}.',
            '계수끼리, 같은 문자의 지수끼리 따로 계산해요. 거듭제곱은 계수에도 적용돼요.', '곱셈은 순서를 바꿔도 되고 나눗셈은 역수의 곱셈이라, 계수와 문자를 따로 모아도 값이 같아요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem _lv2Poly(Random r) {
  final (a1, b1, c1) = (rnd(r, 1, 5), pick<int>(r, const [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5]), rnd(r, -6, 6));
  final (a2, b2, c2) = (rnd(r, 1, 4), pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3, 4]), rnd(r, -6, 6));
  final k = pick<int>(r, const [2, 3, 4]);
  final minus = r.nextBool();
  final s = minus ? -k : k;
  final (a, b, c) = (a1 + s * a2, b1 + s * b2, c1 + s * c2);
  final expr = '(${_q(a1, b1, c1)}) ${minus ? '−' : '+'} $k(${_q(a2, b2, c2)})';
  final ask = r.nextBool();
  final ans = ask ? a + b + c : a - b + c;
  final what = ask ? 'a + b + c' : 'a − b + c';
  return m1IntChoice(r, '$expr${m1Eul(expr).substring(expr.length)} 간단히 하면 ax² + bx + c일 때, $what의 값은?', ans, [a + b - c, a + c, b + c, -ans],
      trig('${minus ? '빼는 식은 괄호 안 모든 항의 부호를 바꿔요. ' : ''}정리하면 ${m2Raseo(_q(a, b, c))} a = ${mn(a)}, b = ${mn(b)}, c = ${yo(mn(c))}. $what = ${yo(mn(ans))}.',
          '동류항끼리 모으고, 괄호 앞의 수는 모든 항에 곱해요.', '문자와 차수가 같은 동류항만 계수끼리 더할 수 있고, 괄호 앞의 수는 분배법칙으로 모든 항에 곱해요.'));
}

HapStmt _lawStmt(Random r, bool t) {
  final b = pick<int>(r, const [2, 3, 5]);
  switch (r.nextInt(4)) {
    case 0:
      final (p, q) = retry(() => (rnd(r, 2, 6), rnd(r, 2, 6)), ((int, int) v) => v.$1 * v.$2 != v.$1 + v.$2);
      return (text: '${pw(b, p)} × ${pw(b, q)} = ${pw(b, t ? p + q : p * q)}이다.', truth: t, why: '곱은 지수의 합이라 ${yo(pw(b, p + q))}');
    case 1:
      final (p, q) = retry(() => (rnd(r, 2, 5), rnd(r, 2, 5)), ((int, int) v) => v.$1 * v.$2 != v.$1 + v.$2);
      return (text: '(${pw(b, p)})${m2Sup('$q')} = ${pw(b, t ? p * q : p + q)}이다.', truth: t, why: '거듭제곱의 거듭제곱은 지수의 곱이라 ${yo(pw(b, p * q))}');
    case 2:
      final q = rnd(r, 2, 4), p = q * rnd(r, 2, 3) + rnd(r, 0, 2);
      final wrong = p % q == 0 && p ~/ q != p - q ? p ~/ q : p - q + 1;
      return (text: '${pw(b, p)} ÷ ${pw(b, q)} = ${pw(b, t ? p - q : wrong)}이다.', truth: t, why: '나눗셈은 지수의 차라 ${yo(pw(b, p - q))}');
    default:
      final (c, e) = pick(r, const [(2, 3), (3, 2), (3, 3), (2, 4), (5, 2)]);
      final right = m2Mono(ipow(c, e), {'x': e});
      final wrongS = m2Mono(c * e, {'x': e});
      return (text: '(${c}x)${m2Sup('$e')} = ${t ? right : wrongS}이다.', truth: t, why: '계수도 $e제곱해서 ${yo(right)}');
  }
}

ElemAdvancedItem _lv2Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    for (var k = 0; k < 3; k++)
      (t) => _lawStmt(r, t),
  ];
  return m1Hap('지수법칙에 대하여', _uniq(r, makers), '곱은 지수의 합, 거듭제곱은 지수의 곱, 나눗셈은 지수의 차예요.');
}

/// 같은 문장이 겹치지 않게 세 문장을 뽑는다.
List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _lv2Compare(Random r) {
  final (b, p, x) = (pick<int>(r, const [2, 3, 5]), rnd(r, 2, 5), rnd(r, 2, 7));
  final n = p * x;
  if (n - p == x) return _lv2Compare(r);
  final good1 = '(${m2Pow(b, 'x')})${m2Sup('$p')} = $b의 ${p}x제곱이므로 ${p}x = $n, x = $x이다. 따라서 답은 $x이다.';
  final good2 = 'x = ${m1Eul(x)} 넣으면 ${pw(b, x)}의 $p제곱 = ${m1Ro(pw(b, n))} 성립하고, 지수 ${p}x는 x가 커지면 커지므로 다른 값은 없다. 따라서 답은 $x이다.';
  final bad = '지수끼리 더하여 x + $p = $n이므로 x = ${n - p}이다. 따라서 답은 ${n - p}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('(${m2Pow(b, 'x')})${m2Sup('$p')} = ${pw(b, n)}일 때, 자연수 x의 값은?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$x',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(x)}.' : '거듭제곱의 거듭제곱은 지수를 곱해야 해요. 바른 답은 ${yo(x)}.', '괄호 밖 지수는 곱하기, 같은 밑의 곱은 더하기예요.', '괄호 밖 지수는 괄호 안 전체를 그만큼 곱한다는 뜻이라 지수끼리 곱하고, 같은 밑을 곱할 때만 더해요.'));
}

ElemAdvancedItem m2ExprLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Exp(r),
      1 => _lv2Mono(r),
      2 => _lv2Poly(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// 2ⁿ × 5ᵐ × k (k 한 자리)와 그 값의 정보.
(String, BigInt) _big(Random r, {bool withK = true}) {
  final n = rnd(r, 5, 20), m = retry(() => rnd(r, 5, 20), (int v) => v != n);
  final k = withK ? pick<int>(r, const [1, 3, 7, 9]) : 1;
  final v = BigInt.from(2).pow(n) * BigInt.from(5).pow(m) * BigInt.from(k);
  return ('${pw(2, n)} × ${pw(5, m)}${k == 1 ? '' : ' × $k'}', v);
}

ElemAdvancedItem _lv3Digits(Random r) {
  final (t, v) = _big(r);
  final s = v.toString();
  final lead = s.replaceFirst(RegExp(r'0+$'), '');
  final zeros = s.length - lead.length;
  return m1Num('$t${m1Eun(t).substring(t.length)} 몇 자리 자연수인가?', s.length,
      trig('2와 5를 짝지어 10을 만들면 $t = $lead × 10${m2Sup('$zeros')}이에요. ${m1Eun(lead)} ${lead.length}자리이고 뒤에 0이 $zeros개 붙어 ${s.length}자리예요.', '2와 5는 짝지어 10으로 만들고, 남는 수의 자릿수를 따로 세요.', '2ⁿ × 5ⁿ = 10ⁿ이라서 짝지은 만큼 끝에 0이 생기고, 남은 수의 자릿수만 따로 세면 돼요.'));
}

ElemAdvancedItem _lv3Subst(Random r) {
  final (ax, ay) = (rnd(r, 1, 4), pick<int>(r, const [-3, -2, -1, 1, 2, 3]));
  final (bx, by) = (pick<int>(r, const [-2, -1, 1, 2, 3]), pick<int>(r, const [-3, -2, -1, 1, 2, 3, 4]));
  final p = rnd(r, 2, 5), q = rnd(r, 1, 3), u = rnd(r, 2, 3);
  final (String expr, int ca, int cb) = switch (r.nextInt(3)) {
    0 => ('${p}A − ${term(q, '(A − B)')}', p - q, q),
    1 => ('${p}A + ${term(q, '(A − ${u}B)')}', p + q, -q * u),
    _ => ('${term(q, '(A + B)')} − ${p}B', q, q - p),
  };
  final rx = ca * ax + cb * bx, ry = ca * ay + cb * by;
  if (rx == 0 || ry == 0) return _lv3Subst(r);
  final ans = _xy(rx, ry);
  final w = <String>{_xy(rx, -ry), _xy(-rx, ry), _xy(rx + 1, ry), _xy(rx, ry + 1), _xy(rx - 1, ry - 1), _xy(ca * ax - cb * bx, ca * ay - cb * by)}..remove(ans);
  return m1Choice(r, 'A = ${_xy(ax, ay)}, B = ${_xy(bx, by)}일 때, $expr${m1Eul(expr).substring(expr.length)} x, y에 대한 식으로 나타내면?', ans, w,
      trig('먼저 A, B에 대해 정리하면 ${yo(poly([(ca, 'A'), (cb, 'B')]))}. 여기에 대입하면 ${mn(ca)}(${_xy(ax, ay)}) + ${pn(cb)}(${_xy(bx, by)}) = ${yo(ans)}.',
          '대입하기 전에 A, B에 대한 식을 먼저 간단히 하면 계산이 줄어요.', 'A, B를 한 글자처럼 보고 정리하면 대입할 식이 짧아져서 계산과 부호 실수가 줄어요.'));
}

ElemAdvancedItem _lv3Value(Random r) {
  return retry(() {
    final p = rnd(r, 2, 3);
    final a = (pick<int>(r, const [-2, -1, 1, 2]), rnd(r, 1, 2), rnd(r, 0, 2));
    final b = (pick<int>(r, const [-6, -4, -3, 2, 3, 4, 6]), rnd(r, 0, 2), rnd(r, 0, 2));
    final top = ipow(a.$1, p) * b.$1;
    final divs = [for (var d = 1; d <= top.abs(); d++) if (top % d == 0) d];
    final cc = pick(r, divs) * (r.nextBool() ? 1 : -1);
    final c = (cc, rnd(r, 1, a.$2 * p + b.$2), rnd(r, 0, a.$3 * p + b.$3));
    if (_mt(c) == '1' || _mt(c) == '−1') return null;
    final res = (top ~/ cc, a.$2 * p + b.$2 - c.$2, a.$3 * p + b.$3 - c.$3);
    final xv = pick<int>(r, const [-2, -1, 2, 3]), yv = pick<int>(r, const [-3, -2, -1, 1, 2]);
    final v = res.$1 * ipow(xv, res.$2) * ipow(yv, res.$3);
    if (v.abs() > 3000) return null;
    final e = '${_mp(a, p)} × ${_mt(b)} ÷ ${_mt(c)}';
    return m1IntChoice(r, 'x = ${mn(xv)}, y = ${mn(yv)}일 때, $e의 값은?', v, [-v, v * 2, res.$1],
        trig('먼저 식을 간단히 하면 ${yo(_mt(res))}. 여기에 x = ${mn(xv)}, y = ${m1Eul(mn(yv))} 대입하면 ${yo(mn(v))}.', '식의 값은 먼저 간단히 한 다음 대입해요.', '간단히 한 식은 처음 식과 같은 식이라 어떤 값을 넣어도 결과가 같아요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

HapStmt _bigStmt(Random r, bool t, int kind) {
  switch (kind) {
    case 0:
      final b = pick<int>(r, const [2, 3]), n = rnd(r, 3, 12);
      final lhs = List.filled(b, pw(b, n)).join(' + ');
      return (text: '$lhs = ${pw(b, t ? n + 1 : b * n)}이다.', truth: t, why: '${pw(b, n)}${m1Ro(pw(b, n)).substring(pw(b, n).length)} 묶으면 $b × ${pw(b, n)} = ${yo(pw(b, n + 1))}');
    case 1:
      final (base, k, big) = pick(r, const [(2, 2, 4), (2, 3, 8), (3, 2, 9), (5, 2, 25)]);
      final n = rnd(r, 2, 6);
      final wrong = n + k == k * n ? k * n + 1 : n + k;
      return (text: '${pw(big, n)} = ${pw(base, t ? k * n : wrong)}이다.', truth: t, why: '$big = ${pw(base, k)}이라 ${pw(big, n)} = ${yo(pw(base, k * n))}');
    default:
      final n = rnd(r, 2, 8), m = retry(() => rnd(r, 2, 8), (int v) => v != n);
      return t
          ? (text: '${pw(2, n)} × ${pw(5, n)} = ${pw(10, n)}이다.', truth: true, why: '지수가 같으면 밑끼리 곱해 ${yo(pw(10, n))}')
          : (text: '${pw(2, n)} × ${pw(5, m)} = ${pw(10, n + m)}이다.', truth: false, why: '지수가 다르면 10의 ${min(n, m)}제곱과 남는 수의 곱이에요');
  }
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[for (var k = 0; k < 3; k++) (t) => _bigStmt(r, t, k)];
  return m1Hap('거듭제곱에 대하여', _uniq(r, makers), '같은 거듭제곱의 합은 곱으로 묶고, 밑은 같은 소수로 바꿔 비교해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final n = rnd(r, 8, 20), m = rnd(r, 5, n - 3);
  final v = BigInt.from(2).pow(n) * BigInt.from(5).pow(m);
  final s = v.toString(), lead = BigInt.from(2).pow(n - m).toString();
  final t = '${pw(2, n)} × ${pw(5, m)}';
  final good1 = '$t = ${pw(2, n - m)} × ${pw(10, m)} = $lead × ${pw(10, m)}이고 ${m1Eun(lead)} ${lead.length}자리이므로 ${lead.length} + $m = ${s.length}자리이다. 따라서 답은 ${s.length}이다.';
  final good2 = '10을 $m번 만들고 남은 ${pw(2, n - m)} = ${m1Eul(lead)} 앞에 써서 뒤에 0이 $m개 붙은 수가 되므로 ${s.length}자리이다. 따라서 답은 ${s.length}이다.';
  final bad = '2와 5를 짝지으면 10이 $m개 생기므로 $m자리이다. 따라서 답은 $m이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('$t${m1Eun(t).substring(t.length)} 몇 자리 자연수인가?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '${s.length}',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(s.length)}.' : '남는 ${pw(2, n - m)} = $lead의 자릿수를 빼먹으면 안 돼요. 바른 답은 ${yo(s.length)}.', '0의 개수에 앞에 남는 수의 자릿수를 더해요.', '(수) × 10ⁿ은 그 수 뒤에 0을 n개 붙인 것이라 전체 자릿수는 그 수의 자릿수 + n이에요.'));
}

ElemAdvancedItem m2ExprLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Digits(r),
      1 => _lv3Subst(r),
      2 => _lv3Value(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Factor(Random r) {
  final (a, b, c) = (rnd(r, 1, 6), rnd(r, 1, 4), rnd(r, 1, 3));
  final nv = ipow(2, a) * ipow(3, b) * ipow(5, c);
  return m1Num('자연수 a, b, c에 대하여 2ᵃ × 3ᵇ × 5ᶜ = $nv일 때, a + b + c의 값은?', a + b + c,
      trig('$nv${m1Eul(nv).substring('$nv'.length)} 소인수분해하면 ${m2Raseo(facText(nv))} a = $a, b = $b, c = ${yo(c)}. 합은 ${yo(a + b + c)}.',
          '소인수분해한 뒤 각 소수의 지수를 읽어요.', '소인수분해는 한 가지로만 되기 때문에 같은 수라면 각 소수의 지수가 서로 같아야 해요.'));
}

ElemAdvancedItem _lv4ExpEq(Random r) {
  final b = pick<int>(r, const [2, 3, 5]), k = rnd(r, 1, 3), x = rnd(r, 1, 6);
  final plus = r.nextBool();
  final f = plus ? ipow(b, k) + 1 : ipow(b, k) - 1;
  if (f == 1) return _lv4ExpEq(r);
  final nv = f * ipow(b, x);
  return m1Num('${m2Pow(b, 'x+$k')} ${plus ? '+' : '−'} ${m2Pow(b, 'x')} = $nv일 때, 자연수 x의 값은?', x,
      trig('${m2Pow(b, 'x+$k')} = ${pw(b, k)} × ${m2Pow(b, 'x')}이므로 ${m1Ro(m2Pow(b, 'x'))} 묶으면 (${pw(b, k)} ${plus ? '+' : '−'} 1) × ${m2Pow(b, 'x')} = $f × ${m2Pow(b, 'x')} = ${yo(nv)}. ${m2Pow(b, 'x')} = ${yo(ipow(b, x))}. 그래서 x = ${yo(x)}.',
          '지수에 덧셈이 있으면 공통인 거듭제곱으로 묶어요.', 'aˣ⁺ᵏ = aˣ × aᵏ라서 공통인 aˣ로 묶이면 aˣ를 한 덩어리로 보고 풀 수 있어요.'));
}

ElemAdvancedItem _lv4DigitSum(Random r) {
  final n = rnd(r, 6, 16), m = rnd(r, 3, n - 2), k = pick<int>(r, const [1, 3, 7]);
  final v = BigInt.from(2).pow(n) * BigInt.from(5).pow(m) * BigInt.from(k);
  final t = '${pw(2, n)} × ${pw(5, m)}${k == 1 ? '' : ' × $k'}';
  final lead = (BigInt.from(2).pow(n - m) * BigInt.from(k)).toString();
  final s = v.toString().split('').fold<int>(0, (a, c) => a + int.parse(c));
  return m1Num('$t의 각 자리 숫자의 합은?', s,
      trig('$t = $lead × ${pw(10, m)}이라 뒤의 0은 합에 영향이 없어요. $lead의 각 자리 숫자의 합은 ${yo(s)}.', '10의 거듭제곱을 떼어 내면 앞에 남는 수만 보면 돼요.', '10ⁿ을 곱하면 숫자는 그대로이고 자리만 옮겨지니, 앞에 남는 수만 보면 각 자리 숫자를 알 수 있어요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  final (a1, b1, c1) = (rnd(r, 1, 4), pick<int>(r, const [-5, -3, -2, -1, 1, 2, 3, 4]), pick<int>(r, const [-6, -4, -3, -1, 1, 2, 3, 5]));
  final (a2, b2, c2) = (rnd(r, 1, 3), pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3]), pick<int>(r, const [-5, -3, -2, -1, 1, 2, 4]));
  final makers = <HapStmt Function(bool)>[
    (t) {
      final (a, b, c) = (a1 + a2, b1 + b2, c1 + c2);
      return (text: 'A + B = ${t ? _q(a, b, c) : _q(a, b1 - b2, c)}이다.', truth: t, why: 'A + B = ${yo(_q(a, b, c))}');
    },
    (t) {
      final k = rnd(r, 2, 3), v = b1 - k * b2;
      return (text: 'A − ${k}B의 x의 계수는 ${mn(t ? v : b1 + k * b2 == v ? v + 1 : b1 + k * b2)}이다.', truth: t, why: 'A − ${k}B의 x의 계수는 ${mn(b1)} − $k × ${pn(b2)} = ${yo(mn(v))}');
    },
    (t) {
      final k = rnd(r, 2, 3), v = k * c1 - c2;
      return (text: '${k}A − B의 상수항은 ${mn(t ? v : k * c1 + c2 == v ? v + 2 : k * c1 + c2)}이다.', truth: t, why: '${k}A − B의 상수항은 $k × ${pn(c1)} − ${pn(c2)} = ${yo(mn(v))}');
    },
    (t) {
      final xv = pick<int>(r, const [-1, 2, -2]);
      final v = a1 * xv * xv + b1 * xv + c1 - (a2 * xv * xv + b2 * xv + c2);
      return (text: 'x = ${mn(xv)}일 때 A − B의 값은 ${mn(t ? v : v + pick<int>(r, const [-2, 2, 4]))}이다.', truth: t, why: 'A − B = ${_q(a1 - a2, b1 - b2, c1 - c2)}에 대입하면 ${yo(mn(v))}');
    },
  ];
  return m1Hap('두 다항식 A = ${_q(a1, b1, c1)}, B = ${_q(a2, b2, c2)}에 대하여', _uniq(r, makers), '구하는 항의 계수만 골라 계산하면 전체를 정리하지 않아도 돼요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (pa, pb, pc) = (rnd(r, 1, 4), pick<int>(r, const [-5, -3, -2, -1, 1, 2, 4]), pick<int>(r, const [-6, -4, -1, 1, 3, 5]));
  final (ba, bb, bc) = (rnd(r, 1, 3), pick<int>(r, const [-4, -2, -1, 1, 2, 3]), pick<int>(r, const [-5, -3, -2, 2, 4]));
  final addWas = r.nextBool();
  // 더해야 할 것을 빼서(또는 반대로) C를 얻음.
  final s = addWas ? -1 : 1;
  final (ca, cb, cc) = (pa + s * ba, pb + s * bb, pc + s * bc);
  final (ra, rb, rc) = (pa - s * ba, pb - s * bb, pc - s * bc);
  final (wa, wb, wc) = (ca - s * ba, cb - s * bb, cc - s * bc);
  if (ra == 0 || ca == 0 || wa == 0) return _lv4Compare(r);
  final bT = _q(ba, bb, bc), cT = _q(ca, cb, cc), rT = _q(ra, rb, rc), pT = _q(pa, pb, pc), wT = _q(wa, wb, wc);
  final good1 = '처음 식을 P라 하면 P ${addWas ? '−' : '+'} ($bT) = $cT이므로 P = $pT이고, 바르게 계산하면 P ${addWas ? '+' : '−'} ($bT) = $rT이다. 따라서 답은 $rT이다.';
  final good2 = '잘못 계산한 식에서 바른 식으로 가려면 ${m1Eul('($bT)')} 두 번 ${addWas ? '더해야' : '빼야'} 하므로 ($cT) ${addWas ? '+' : '−'} 2($bT) = $rT이다. 따라서 답은 $rT이다.';
  final bad = '잘못 계산한 식에 바로 ${m1Eul('($bT)')} ${addWas ? '더하면' : '빼면'} ($cT) ${addWas ? '+' : '−'} ($bT) = $wT이다. 따라서 답은 $wT이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('어떤 다항식에 $bT${m1Eul(bT).substring(bT.length)} ${addWas ? '더해야' : '빼야'} 할 것을 잘못하여 ${addWas ? '뺐더니' : '더했더니'} $cT${m1I(cT).substring(cT.length)} 되었다. 바르게 계산한 식은?',
      sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, rT,
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(rT)}.' : '잘못 계산한 결과에는 처음 식이 아니라 이미 잘못 계산된 B가 들어 있어요. 먼저 처음 식을 구하거나 B를 두 번 계산해야 해요. 바른 답은 ${yo(rT)}.',
          '잘못 계산한 식 → 처음 식 → 바른 식의 두 단계로 풀어요.', '잘못 계산한 결과에서 처음 식을 되찾아야 바른 계산을 할 수 있어요.'));
}

ElemAdvancedItem m2ExprLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Factor(r),
      1 => _lv4ExpEq(r),
      2 => _lv4DigitSum(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2ExprLadder = ElemAdvancedLadder(
  unitId: 'm2-expr',
  treeId: '중2-식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '지수법칙 · 단항식의 계산 · 다항식 정리',
      summary: '지수법칙으로 지수를 찾고, 단항식의 곱셈과 나눗셈을 하고, 괄호가 있는 다항식을 정리해요.',
      typeTitles: const ['지수법칙으로 지수 찾기', '단항식의 곱셈 · 나눗셈', '다항식 정리', '〈보기〉 지수법칙', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2ExprLv2,
      guideSource: m2ExprGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '큰 수의 자릿수 · 식의 대입 · 식의 값',
      summary: '2와 5의 거듭제곱으로 자릿수를 구하고, 식을 대입해 정리하고, 간단히 한 뒤 식의 값을 구해요.',
      typeTitles: const ['큰 수의 자릿수', '식의 대입', '식의 값', '〈보기〉 거듭제곱의 합과 밑', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2ExprLv3,
      guideSource: m2ExprGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '소인수의 지수 · 지수 방정식 · 자리 숫자의 합',
      summary: '소인수분해로 지수를 읽고, 공통 거듭제곱으로 묶어 지수를 찾고, 큰 수의 자리 숫자 합과 잘못 계산한 식을 바로잡아요.',
      typeTitles: const ['소인수의 지수 합', '지수가 들어간 방정식', '각 자리 숫자의 합', '〈보기〉 다항식의 계산', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2ExprLv4,
      guideSource: m2ExprGuideLv4,
    ),
  ],
);
