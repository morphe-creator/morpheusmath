/// 중3 「다항식의 곱셈과 인수분해」(대단원 `m3-factor`, 저장 기준 `중3-인수분해-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 전개식의 계수, 완전제곱식 만들기, ax² + bx + c의 인수분해, 〈보기〉(곱셈 공식), 풀이 비교(곱셈 공식으로 수 계산).
/// - Lv 3 심화: 합과 곱으로 식의 값, 치환으로 인수분해, 인수분해로 수 계산, 〈보기〉(식의 값 · 완전제곱식 · 수 계산), 풀이 비교(x − y와 xy).
/// - Lv 4 최상위: 정수 계수로 인수분해되는 조건, 묶어서 식의 값, 잘못 본 계수로 바르게 인수분해, 〈보기〉(여러 인수분해), 풀이 비교(네 일차식의 곱).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_factor_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

ElemAdvancedItem _int(Random r, String prompt, int v, String exp) =>
    v >= 0 ? m1Num(prompt, v, exp) : m1IntChoice(r, prompt, v, [-v, v * 2, v - 10], exp);

/// (px + q)(rx + s) 글.
String _fac(int p, int q, int r0, int s) => '(${lin(p, q)})(${lin(r0, s)})';

(int, int, int) _ex(int p, int q, int r0, int s) => (p * r0, p * s + q * r0, q * s);

/// 정답 인수분해 (p, q, r, s)와 오답 후보 → 전개식이 다른 보기 5개.
ElemAdvancedItem _facChoice(Random r, String prompt, (int, int, int, int) ans, List<(int, int, int, int)> cands, String exp) {
  final want = _ex(ans.$1, ans.$2, ans.$3, ans.$4);
  final seen = <(int, int, int)>{want};
  final ws = <String>[];
  final (p, q, r0, s) = ans;
  final all = [
    ...cands,
    (p, q + 1, r0, s), (p, q, r0, s - 1), (p, -s, r0, -q), (p, q - 1, r0, s + 1), (p, q + 2, r0, s),
    (p, -q, r0, -s + 1), (p, q, r0, s + 2), (p, q - 2, r0, -s), (p, s + 1, r0, q), (p, -q - 1, r0, s),
  ];
  for (final c in all) {
    if (c.$2 == 0 || c.$4 == 0) continue;
    final e = _ex(c.$1, c.$2, c.$3, c.$4);
    if (seen.add(e)) ws.add(_fac(c.$1, c.$2, c.$3, c.$4));
  }
  return m1Choice(r, prompt, _fac(ans.$1, ans.$2, ans.$3, ans.$4), ws, exp);
}

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Coef(Random r) {
  final a = rnd(r, 1, 5), c = rnd(r, 1, 5), b = _nz(r, -9, 9), d = _nz(r, -9, 9);
  final e = '(${lin(a, b)})(${lin(c, d)})';
  if (r.nextBool()) {
    final v = a * d + b * c;
    return _int(r, '${m3Eul(e)} 전개한 식에서 x의 계수는?', v,
        trig('x항은 ${m3Wa('${term(a, 'x')} × ${pn(d)}')} ${pn(b)} × ${term(c, 'x')}에서 나와요. ${mn(a * d)} + ${pn(b * c)} = ${m3Yo(mn(v))}.', '전개할 때 원하는 차수의 항만 골라 곱하면 빨라요.', '분배법칙으로 전개하면 모든 항끼리 한 번씩 곱해지는데, 원하는 차수는 그 차수가 나오는 곱에서만 생겨요.'));
  }
  final v = a * c + b * d;
  return _int(r, '${m3Eul(e)} 전개한 식에서 x²의 계수와 상수항의 합은?', v,
      trig('x²의 계수는 $a × $c = ${m3Yo(a * c)}. 상수항은 ${pn(b)} × ${pn(d)} = ${m3Yo(mn(b * d))}. 합은 ${m3Yo(mn(v))}.', '전개식에서 x²항은 x항끼리, 상수항은 상수끼리 곱해요.', 'x² 항은 x항끼리 곱할 때만, 상수항은 상수끼리 곱할 때만 생겨서 그 곱만 골라 계산하면 돼요.'));
}

ElemAdvancedItem _lv2Sq(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final m = rnd(r, 2, 12);
      return m1Num('${m3I('x² + kx + ${m * m}')} 완전제곱식이 되도록 하는 양수 k의 값은?', 2 * m,
          trig('${m * m} = $m²이라서 x² + kx + ${m * m} = (x + $m)²이면 k = 2 × $m = ${m3Yo(2 * m)}.', '완전제곱식 (x + m)² = x² + 2mx + m²에서 상수항이 m²이에요.', '(x + m)²을 전개하면 x의 계수가 2m, 상수항이 m²이라서 둘 사이에 「절반의 제곱」 관계가 생겨요.'));
    case 1:
      final m = rnd(r, 2, 12);
      return m1Num('${m3I('x² − ${2 * m}x + a')} 완전제곱식이 되도록 하는 상수 a의 값은?', m * m,
          trig('x의 계수의 절반은 −${m3Raseo(m)} a = (−$m)² = ${m3Yo(m * m)}.', '상수항은 (x의 계수의 절반)²이에요.', '(x + m)²의 x의 계수는 2m이니 그 절반 m을 제곱하면 상수항 m²이에요.'));
    default:
      final p = rnd(r, 2, 5), q = rnd(r, 1, 9);
      return m1Num('${m3I('${p * p}x² + kx + ${q * q}')} 완전제곱식이 되도록 하는 양수 k의 값은?', 2 * p * q,
          trig('${p * p}x² = (${p}x)², ${q * q} = ${m3Raseo('$q²')} (${p}x + $q)²이면 k = 2 × $p × $q = ${m3Yo(2 * p * q)}.', '양 끝 항이 제곱이면 가운데 항은 2 × (두 제곱근의 곱)이에요.', '(p + q)² = p² + 2pq + q²이라서 양 끝이 p²과 q²이면 가운데 항은 2pq여야 완전제곱식이에요.'));
  }
}

ElemAdvancedItem _lv2Factor(Random r) {
  final (p, q, r0, s) = retry(() => (rnd(r, 1, 4), _nz(r, -7, 7), rnd(r, 1, 4), _nz(r, -7, 7)), ((int, int, int, int) v) => v.$1 * v.$3 > 1 && gcd(v.$1, v.$2.abs()) == 1 && gcd(v.$3, v.$4.abs()) == 1 && v.$1 <= v.$3);
  final (a, b, c) = _ex(p, q, r0, s);
  return _facChoice(r, '${m3Eul(m3Quad(a, b, c))} 인수분해하면?', (p, q, r0, s), [(p, -q, r0, -s), (p, s, r0, q), (p, -q, r0, s), (p, q, r0, -s), (r0, q, p, s), (p, s, r0, -q), (r0, -q, p, -s)],
      trig('곱해서 ${m3I('${a}x²')} 되는 ${term(p, 'x')}, ${m3Wa(term(r0, 'x'))} 곱해서 ${m3I(mn(c))} 되는 ${pn(q)}, ${m3Eul(pn(s))} 엇갈려 곱해 더하면 ${mn(p * s)} + ${pn(q * r0)} = ${m3Raseo(mn(b))} ${m3Yo(_fac(p, q, r0, s))}.', 'x²의 계수와 상수항을 각각 두 수의 곱으로 나누고 엇갈려 곱한 합이 x의 계수가 되는지 확인해요.', '(px + q)(rx + s)를 전개하면 x²의 계수는 pr, 상수항은 qs, x의 계수는 엇갈린 곱의 합 ps + qr이 돼요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt sq(bool t) {
    final a = _nz(r, -9, 9);
    final real = m3Quad(1, 2 * a, a * a);
    final fake = r.nextBool() ? m3Quad(1, 0, a * a) : m3Quad(1, a, a * a);
    return (text: '${m3Lin(a)}² = ${t ? real : fake}이다.', truth: t, why: '(a + b)² = a² + 2ab + ${m3Raseo('b²')} ${m3Yo(real)}');
  }

  HapStmt diff(bool t) {
    final a = rnd(r, 2, 9);
    return (text: '(x + $a)(x − $a) = ${t ? 'x² − ${a * a}' : 'x² + ${a * a}'}이다.', truth: t, why: '합차 공식으로 x² − ${m3Yo(a * a)}');
  }

  HapStmt fac(bool t) {
    final (m, n) = retry(() => (_nz(r, -8, 8), _nz(r, -8, 8)), ((int, int) v) => v.$1 != v.$2 && v.$1 + v.$2 != 0);
    final shown = t ? '${m3Lin(m)}${m3Lin(n)}' : '${m3Lin(-m)}${m3Lin(-n)}';
    return (text: '${m3Quad(1, m + n, m * n)} = $shown이다.', truth: t, why: '곱이 ${mn(m * n)}, 합이 ${m3Wa(mn(m + n))} 두 수는 ${mn(m)}, ${m3Raseo(mn(n))} ${m3Lin(m)}${m3Yo(m3Lin(n))}');
  }

  return m1Hap('다음 식에 대하여', m3Uniq(r, [sq, diff, fac]), '곱셈 공식을 거꾸로 쓰면 인수분해예요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final n = pick(r, const [20, 30, 40, 50, 100]), k = rnd(r, 2, 9);
  final v = n * n - k * k, bad = n * n - k;
  return m3Compare(
      r,
      '${n + k} × ${n - k}의 값은?',
      '(a + b)(a − b) = a² − b²에서 ($n + $k)($n − $k) = ${n * n} − ${k * k} = $v이다. 따라서 답은 $v이다.',
      '${n + k} × ${n - k} = ${n + k} × $n − ${n + k} × $k = ${(n + k) * n} − ${(n + k) * k} = $v이다. 따라서 답은 $v이다.',
      '($n + $k)($n − $k) = $n² − $k이므로 ${n * n} − $k = $bad이다. 따라서 답은 $bad이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : '합차 공식은 a² − b²이라서 $k도 제곱해야 해요. 바른 답은 ${m3Yo(v)}.', '두 수가 어떤 수를 가운데 두고 같은 거리에 있으면 합차 공식을 써요.', '(a + b)(a − b) = a² − b²이라서 가운데 수의 제곱에서 차이의 제곱을 빼면 곱이 바로 나와요.'));
}

ElemAdvancedItem m3FactorLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Coef(r),
      1 => _lv2Sq(r),
      2 => _lv2Factor(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Val(Random r) {
  final p = rnd(r, 1, 9), q = _nz(r, -8, min(8, p * p ~/ 4));
  switch (r.nextInt(3)) {
    case 0:
      final v = p * p - 2 * q;
      return _int(r, '두 실수 x, y에 대하여 x + y = $p, xy = ${mn(q)}일 때, x² + y²의 값은?', v,
          trig('x² + y² = (x + y)² − 2xy = ${p * p} − 2 × ${pn(q)} = ${m3Yo(mn(v))}.', '합과 곱이 주어지면 x² + y² = (x + y)² − 2xy로 바꿔요.', '(x + y)² = x² + 2xy + y²이라서 2xy만 빼면 x² + y²이 남아요.'));
    case 1:
      final v = p * p - 4 * q;
      return _int(r, '두 실수 x, y에 대하여 x + y = $p, xy = ${mn(q)}일 때, (x − y)²의 값은?', v,
          trig('(x − y)² = (x + y)² − 4xy = ${p * p} − 4 × ${pn(q)} = ${m3Yo(mn(v))}.', '(x − y)²과 (x + y)²은 4xy만큼 차이 나요.', '(x + y)²과 (x − y)²은 가운데 항이 +2xy와 −2xy라서 차가 4xy예요.'));
    default:
      return _int(r, '두 실수 x, y에 대하여 x + y = $p, xy = ${mn(q)}일 때, x²y + xy²의 값은?', q * p,
          trig('x²y + xy² = xy(x + y) = ${pn(q)} × $p = ${m3Yo(mn(q * p))}.', '공통인수 xy로 묶으면 합과 곱만 남아요.', '두 항 모두 xy를 가지고 있어서 공통인수로 묶으면 x + y와 xy만으로 값이 정해져요.'));
  }
}

ElemAdvancedItem _lv3Sub(Random r) {
  final p = _nz(r, -5, 5);
  final (m, n) = retry(() => (_nz(r, -7, 7), _nz(r, -7, 7)), ((int, int) v) => v.$1 < v.$2 && v.$1 + v.$2 != 0 && p - v.$1 != 0 && p - v.$2 != 0);
  final s = m + n, t = m * n, A = m3Lin(p);
  final expr = '$A² ${s > 0 ? '−' : '+'} ${s.abs() == 1 ? '' : s.abs()}$A ${t > 0 ? '+' : '−'} ${t.abs()}';
  final ans = (1, p - m, 1, p - n);
  return _facChoice(r, '${m3Eul(expr)} 인수분해하면?', ans, [(1, p + m, 1, p + n), (1, -m, 1, -n), (1, p - m, 1, p + n), (1, p + m, 1, p - n), (1, m, 1, n), (1, p, 1, p - m - n)],
      trig('${m3Lin(p)} = A로 놓으면 A² ${s > 0 ? '−' : '+'} ${s.abs() == 1 ? '' : s.abs()}A ${t > 0 ? '+' : '−'} ${t.abs()} = (A ${m > 0 ? '−' : '+'} ${m.abs()})${m3Yo('(A ${n > 0 ? '−' : '+'} ${n.abs()})')}. A를 되돌리면 ${m3Yo(_fac(1, p - m, 1, p - n))}.', '같은 식이 되풀이되면 한 문자로 바꾸어 인수분해한 뒤 되돌려요.', '같은 덩어리를 한 글자로 바꿔도 식의 구조는 그대로라서, 익숙한 이차식으로 인수분해한 뒤 되돌리면 돼요.'));
}

ElemAdvancedItem _lv3Num(Random r) {
  if (r.nextBool()) {
    final a = rnd(r, 51, 99), b = rnd(r, 11, a - 1);
    final v = a * a - b * b;
    return m1Num('$a² − $b²의 값은?', v,
        trig('a² − b² = (a + b)(a − b)라서 ${a + b} × ${a - b} = ${m3Yo(v)}.', '제곱의 차는 합과 차의 곱으로 바꿔요.', '(a + b)(a − b)를 전개하면 가운데 항이 지워져 a² − b²이 되니, 거꾸로 제곱의 차는 합과 차의 곱이에요.'));
  }
  final total = pick(r, const [10, 20, 50, 100]), a = rnd(r, total ~/ 2 + 1, total - 1), b = total - a;
  return m1Num('$a² + 2 × $a × $b + $b²의 값은?', total * total,
      trig('a² + 2ab + b² = (a + b)²이라서 ($a + $b)² = $total² = ${m3Yo(total * total)}.', '완전제곱식 꼴이면 (a + b)²으로 묶어 계산해요.', '(a + b)²을 전개하면 a² + 2ab + b²이라서 이 꼴이 보이면 한 번의 제곱으로 계산할 수 있어요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt val(bool t) {
    final p = rnd(r, 1, 9), q = _nz(r, -6, min(8, p * p ~/ 4)), v = p * p - 2 * q;
    return (text: '${m3Myeon('두 실수 a, b에 대하여 a + b = $p, ab = ${mn(q)}')} a² + b² = ${mn(t ? v : p * p + 2 * q)}이다.', truth: t, why: '(a + b)² − 2ab = ${m3Yo(mn(v))}');
  }

  HapStmt sq(bool t) {
    final m = rnd(r, 2, 9);
    return (text: '${m3I('x² − kx + ${m * m}')} 완전제곱식이 되는 양수 k는 ${t ? 2 * m : m}이다.', truth: t, why: '(x − $m)² = x² − ${2 * m}x + ${m3Raseo(m * m)} k = ${m3Yo(2 * m)}');
  }

  HapStmt num(bool t) {
    final a = rnd(r, 21, 60), b = rnd(r, 11, a - 1), v = a * a - b * b;
    return (text: '$a² − $b² = ${t ? v : (a - b) * (a - b)}이다.', truth: t, why: '(${a + b}) × (${a - b}) = ${m3Yo(v)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [val, sq, num]), '곱셈 공식을 바꿔 쓰거나 거꾸로 써서 계산해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final p = rnd(r, 1, 9), q = rnd(r, 1, 9);
  final v = p * p + 2 * q, bad = p * p - 2 * q;
  return m3Compare(
      r,
      'x − y = $p, xy = $q일 때, x² + y²의 값은?',
      'x² + y² = (x − y)² + 2xy = ${p * p} + ${2 * q} = $v이다. 따라서 답은 $v이다.',
      '(x + y)² = (x − y)² + 4xy = ${p * p + 4 * q}이고 x² + y² = (x + y)² − 2xy = ${p * p + 4 * q} − ${2 * q} = $v이다. 따라서 답은 $v이다.',
      'x² + y² = (x − y)² − 2xy = ${p * p} − ${2 * q} = ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : '(x − y)² = x² − 2xy + y²이라서 x² + y² = (x − y)² + 2xy예요. 바른 답은 ${m3Yo(v)}.', '(x + y)²과 (x − y)²의 가운데 항 부호를 헷갈리지 않아요.', '(x − y)²은 (x + (−y))²이라서 가운데 항이 −2xy가 되고, 끝 항은 제곱이라 늘 +예요.'));
}

ElemAdvancedItem m3FactorLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Val(r),
      1 => _lv3Sub(r),
      2 => _lv3Num(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// mn = c(정수)인 정수 m, n에서 m + n의 서로 다른 값.
Set<int> _sums(int c) => {
      for (var m = -c.abs(); m <= c.abs(); m++)
        if (m != 0 && c % m == 0) m + c ~/ m,
    };

ElemAdvancedItem _lv4Count(Random r) {
  final b = pick(r, const [6, 8, 10, 12, 15, 18, 20, 24, 28, 30, 36]), neg = r.nextBool();
  final c = neg ? -b : b, v = _sums(c).length;
  return m1Num('${m3I('x² + ax ${neg ? '−' : '+'} $b')} (x + m)(x + n)(m, n은 정수) 꼴로 인수분해되도록 하는 정수 a의 개수는?', v,
      trig('mn = ${m3Yo(mn(c))}. 곱이 ${mn(c)}인 정수 쌍을 모두 찾으면 a = m + n이 될 수 있는 값은 ${m1Ro((_sums(c).toList()..sort()).map(mn).join(', '))} $v개예요.', '곱이 상수항인 정수 쌍을 부호까지 모두 늘어놓아요.', '(x + m)(x + n)에서 상수항은 mn이고 정수 쌍은 몇 개뿐이라서 부호까지 모두 늘어놓으면 빠짐없이 찾을 수 있어요.'));
}

ElemAdvancedItem _lv4Val(Random r) {
  final p = rnd(r, 1, 9), a = rnd(r, 1, 9), c = rnd(r, -9, 9);
  final plus = r.nextBool();
  final w = plus ? 'x + y' : 'x − y';
  final sg = plus ? -1 : 1;
  final v = p * p + sg * a * p + c;
  final prob = poly([(1, 'x²'), (plus ? 2 : -2, 'xy'), (1, 'y²'), (sg * a, 'x'), (plus ? -a : -a, 'y'), (c, '')]);
  final cTxt = c == 0 ? '' : ' ${c > 0 ? '+' : '−'} ${c.abs()}';
  final grouped = '($w)² ${plus ? '−' : '+'} ${a == 1 ? '' : a}($w)$cTxt';
  return _int(r, '$w = $p일 때, $prob의 값은?', v,
      trig('${m1Ro(grouped)} 묶이니 ${p * p} ${plus ? '−' : '+'} ${a * p}$cTxt = ${m3Yo(mn(v))}.', '주어진 식 $w가 보이도록 묶어요.', '주어진 식의 모양이 그대로 나타나도록 묶으면 그 식의 값을 한 덩어리로 넣을 수 있어요.'));
}

ElemAdvancedItem _lv4Wrong(Random r) {
  final (r1, r2, m, n, p, q) = retry(() {
    final r1 = _nz(r, -7, 7), r2 = _nz(r, -7, 7);
    final b = r1 * r2, a = r1 + r2;
    final pairs = [for (var k = -b.abs(); k <= b.abs(); k++) if (k != 0 && b % k == 0 && k <= b ~/ k && k + b ~/ k != a) (k, b ~/ k)];
    final m0 = pairs.isEmpty ? (0, 0) : pick(r, pairs);
    final p0 = _nz(r, -8, 8), q0 = a - p0;
    return (r1, r2, m0.$1, m0.$2, p0, q0);
  }, ((int, int, int, int, int, int) v) => v.$3 != 0 && v.$6 != 0 && v.$5 * v.$6 != v.$1 * v.$2 && v.$1 <= v.$2 && v.$1 + v.$2 != 0);
  final first = _fac(1, m, 1, n), second = _fac(1, p, 1, q);
  return _facChoice(r, 'x² + ax + b를 인수분해하는데, 민수는 x의 계수를 잘못 보아 ${m1Ro(first)} 인수분해했고, 지수는 상수항을 잘못 보아 ${m1Ro(second)} 인수분해했다. 처음 이차식을 바르게 인수분해한 것은?', (1, r1, 1, r2),
      [(1, m, 1, n), (1, p, 1, q), (1, -r1, 1, -r2), (1, r1, 1, -r2), (1, -r1, 1, r2), (1, r1 + 1, 1, r2 - 1)],
      trig('민수는 상수항을 바르게 보았으니 b = ${m3Yo(mn(m * n))}. 지수는 x의 계수를 바르게 보았으니 a = ${m3Yo(mn(p + q))}. ${m3Eun(m3Quad(1, p + q, m * n))} ${m3Yo(_fac(1, r1, 1, r2))}.', '잘못 본 사람이 바르게 본 부분만 골라 모아요.', '한 사람은 상수항만, 다른 사람은 x의 계수만 잘못 보았으니 각자 바르게 본 계수를 모으면 바른 식이 돼요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt cnt(bool t) {
    final b = pick(r, const [6, 8, 10, 12, 18, 20]), v = _sums(-b).length;
    return (text: '${m3I('x² + ax − $b')} 정수 계수의 두 일차식의 곱으로 인수분해되는 정수 a는 ${t ? v : v + 2}개이다.', truth: t, why: '곱이 −$b인 정수 쌍의 합은 $v가지예요');
  }

  HapStmt grp(bool t) {
    final k = rnd(r, 1, 6);
    final real = '(x + y + $k)(x − y + $k)', fake = '(x + y + $k)(x − y − $k)';
    return (text: 'x² + ${2 * k}x + ${k * k} − y² = ${t ? real : fake}이다.', truth: t, why: '(x + $k)² − y²이라서 ${m3Yo(real)}');
  }

  HapStmt num(bool t) {
    final a = rnd(r, 101, 2999), v = 2 * a - 1;
    return (text: '$a² − ${a - 1}² = ${t ? v : v + 2}이다.', truth: t, why: '($a + ${a - 1}) × 1 = ${m3Yo(v)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [cnt, grp, num]), '곱이 상수항인 쌍, 완전제곱식 묶기, 제곱의 차를 차례로 떠올려요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (a, b, s) = retry(() => (rnd(r, 1, 4), rnd(r, 1, 6), rnd(r, 5, 10)), ((int, int, int) v) {
    final d = v.$3 - v.$1, c = v.$3 - v.$2;
    return v.$1 < v.$2 && {v.$1, v.$2, c, d}.length == 4 && c > 0 && d > 0;
  });
  final d = s - a, c = s - b;
  final xs = [a, b, c, d]..sort();
  final e2 = a * b + a * c + a * d + b * c + b * d + c * d, bad = a * d + b * c;
  return m3Compare(
      r,
      '${m3Eul(xs.map((k) => '(x + $k)').join())} 전개한 식에서 x²의 계수는?',
      '(x + $a)(x + $d) = x² + ${s}x + ${a * d}, (x + $b)(x + $c) = x² + ${s}x + ${b * c}이고 A = x² + ${s}x로 놓으면 (A + ${a * d})(A + ${b * c})에서 x²의 계수는 $s² + ${a * d} + ${b * c} = $e2이다. 따라서 답은 $e2이다.',
      'x²의 계수는 네 수 중 두 수씩 곱한 것을 모두 더한 값이므로 $e2이다. 따라서 답은 $e2이다.',
      'A = x² + ${s}x로 놓으면 (A + ${a * d})(A + ${b * c})에서 x²항은 (${a * d} + ${b * c})A에서만 나오므로 x²의 계수는 $bad이다. 따라서 답은 $bad이다.',
      '$e2',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(e2)}.' : 'A² = (x² + ${s}x)²에도 $s²x²항이 있어요. 바른 답은 ${m3Yo(e2)}.', '상수항의 합이 같은 두 쌍을 묶으면 공통부분이 생겨요.', '상수항의 합이 같도록 두 쌍을 묶으면 두 묶음에 같은 x² + kx가 생겨 치환할 수 있어요.'));
}

ElemAdvancedItem m3FactorLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Count(r),
      1 => _lv4Val(r),
      2 => _lv4Wrong(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3FactorLadder = ElemAdvancedLadder(
  unitId: 'm3-factor',
  treeId: '중3-인수분해-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '곱셈 공식 · 완전제곱식 · 인수분해',
      summary: '전개식의 계수를 구하고, 완전제곱식이 되는 조건을 찾으며, ax² + bx + c를 인수분해해요.',
      typeTitles: const ['전개식의 계수', '완전제곱식 만들기', 'ax² + bx + c의 인수분해', '〈보기〉 곱셈 공식', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3FactorLv2,
      guideSource: m3FactorGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '식의 값 · 치환 · 인수분해로 수 계산',
      summary: '합과 곱으로 식의 값을 구하고, 되풀이되는 식을 한 문자로 바꾸어 인수분해하며, 인수분해로 큰 수를 계산해요.',
      typeTitles: const ['합과 곱으로 식의 값', '치환으로 인수분해', '인수분해로 수 계산', '〈보기〉 식의 값 · 완전제곱식 · 수 계산', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3FactorLv3,
      guideSource: m3FactorGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '인수분해 조건 · 묶어서 계산 · 잘못 본 계수',
      summary: '정수 계수로 인수분해되는 조건을 세고, 주어진 식이 보이도록 묶으며, 잘못 본 계수에서 바른 식을 찾아요.',
      typeTitles: const ['정수 계수로 인수분해되는 조건', '묶어서 식의 값', '잘못 본 계수로 바르게 인수분해', '〈보기〉 여러 인수분해', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3FactorLv4,
      guideSource: m3FactorGuideLv4,
    ),
  ],
);
