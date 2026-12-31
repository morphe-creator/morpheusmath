/// 중3 「이차방정식」(대단원 `m3-quadeq`, 저장 기준 `중3-이차방정식-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 한 근이 주어질 때 다른 근, 근의 공식, 중근의 조건, 〈보기〉(해 · 중근 · 제곱근 풀이), 풀이 비교(x로 나누는 실수).
/// - Lv 3 심화: 두 근으로 이차방정식 만들기, 연속하는 수, 길을 낸 땅의 넓이, 〈보기〉(근의 개수 · 식 만들기 · 활용), 풀이 비교(이차항의 계수가 0이 아닐 조건).
/// - Lv 4 최상위: 공통인 근, 두 근이 자연수일 조건, 쏘아 올린 공, 〈보기〉(공통근 · 자연수 근 · 해), 풀이 비교(치환한 뒤 되돌리기).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_quadeq_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

ElemAdvancedItem _int(Random r, String prompt, int v, String exp) =>
    v >= 0 ? m1Num(prompt, v, exp) : m1IntChoice(r, prompt, v, [-v, v * 2, v - 10], exp);

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

/// x² + ax + c (a는 문자) 글.
String _withA(int c) => 'x² + ax${c == 0 ? '' : ' ${c > 0 ? '+' : '−'} ${c.abs()}'}';

/// 두 근 글: x = 2 또는 x = −3 (작은 것부터).
String _roots(int p, int q) {
  final a = min(p, q), b = max(p, q);
  return a == b ? 'x = ${mn(a)}(중근)' : 'x = ${mn(a)} 또는 x = ${mn(b)}';
}

/// 근의 공식 해 글: x = {p ± k√{s}/d} (기약).
String _formula(int p, int k, int s, int d) {
  var g = gcd(gcd(p.abs(), k.abs()), d.abs());
  if (g == 0) g = 1;
  var pp = p ~/ g, kk = k ~/ g, dd = d ~/ g;
  if (dd < 0) {
    pp = -pp;
    dd = -dd;
  }
  final rad = '${kk.abs() == 1 ? '' : kk.abs()}√{$s}';
  final num = pp == 0 ? '±$rad' : '${mn(pp)} ± $rad';
  return dd == 1 ? 'x = $num' : 'x = {$num/$dd}';
}

/// ax² + bx + c = 0의 근의 공식 해 글.
String _solve(int a, int b, int c) {
  final dd = b * b - 4 * a * c;
  final (k, s) = m3SqParts(dd);
  return _formula(-b, k, s, 2 * a);
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Other(Random r) {
  final (k, j) = retry(() => (_nz(r, -6, 6), _nz(r, -9, 9)), ((int, int) v) => v.$1 != v.$2 && v.$1 + v.$2 != 0);
  final c = k * j, a = -(k + j);
  return _int(r, '이차방정식 ${_withA(c)} = 0의 한 근이 ${m3Myeon(mn(k))}, 다른 한 근은?', j,
      trig('x = ${mn(k)}를 넣으면 ${k * k} + ${pn(k)}a + ${pn(c)} = 0이라서 a = ${m3Yo(mn(a))}. ${m3Quad(1, a, c)} = ${m3Lin(-k)}${m3Lin(-j)} = 0이라서 다른 근은 ${m3Yo(mn(j))}.'.replaceFirst('x = ${mn(k)}를', m3Eul('x = ${mn(k)}')), '한 근을 대입해 상수를 구한 뒤 인수분해해요.', '근은 방정식을 참으로 만드는 값이라 대입한 식이 성립하고, 상수를 구한 뒤 인수분해하면 다른 근도 나와요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Formula(Random r) {
  final (a, b, c) = retry(() => (rnd(r, 1, 3), rnd(r, -9, 9), rnd(r, -6, 6)), ((int, int, int) v) {
    if (v.$2 == 0) return false;
    final d = v.$2 * v.$2 - 4 * v.$1 * v.$3;
    return d > 0 && !m3IsSq(d) && v.$3 != 0;
  });
  final d = b * b - 4 * a * c;
  final (k, s) = m3SqParts(d);
  final ans = _solve(a, b, c);
  final ws = [
    _formula(b, k, s, 2 * a),
    _formula(-b, k, s, a),
    _formula(-b - 1, k, s, 2 * a),
    _formula(-b, k + 1, s, 2 * a),
    _formula(-b + 1, k, s, 2 * a),
    _formula(b, k, s, a),
  ].where((w) => w != ans);
  return m1Choice(r, '이차방정식 ${m3Quad(a, b, c)} = 0의 해는?', ans, ws,
      trig('근의 공식 x = {−b ± √{b² − 4ac}/2a}에 a = $a, b = ${mn(b)}, c = ${m3Eul(mn(c))} 넣으면 b² − 4ac = ${m3Raseo(d)} ${m3Yo(ans)}.', '근의 공식에 넣은 뒤 근호 안을 간단히 하고 약분해요.', 'ax² + bx + c = 0을 완전제곱식 (x + {b/2a})² = {b² − 4ac/4a²}로 바꾸고 제곱근을 구한 것이 근의 공식이에요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Double(Random r) {
  final m = _nz(r, -9, 9);
  if (r.nextBool()) {
    final v = m * m + m;
    return _int(r, '이차방정식 x² ${m > 0 ? '−' : '+'} ${2 * m.abs()}x + k = 0이 중근을 가질 때, k와 그 중근의 합은?', v,
        trig('중근을 가지려면 좌변이 완전제곱식이어야 해서 k = (${mn(m)})² = ${m3Yo(m * m)}. (x ${m > 0 ? '−' : '+'} ${m.abs()})² = 0이라서 중근은 ${mn(m)}이고 합은 ${m3Yo(mn(v))}.'.replaceFirst('(${mn(m)})²', m > 0 ? '$m²' : '(${mn(m)})²'), '중근 ⇔ 완전제곱식 ⇔ 상수항은 (x의 계수의 절반)²이에요.', '중근은 두 근이 겹친 것이라 좌변이 (x − p)² 꼴이고, 완전제곱식의 상수항은 x의 계수의 절반의 제곱이에요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
  }
  final mm = m.abs(), v = 2 * mm - mm;
  return _int(r, '이차방정식 x² + kx + ${mm * mm} = 0이 중근을 갖도록 하는 양수 k와 그때의 중근의 합은?', v,
      trig('x² + kx + ${mm * mm} = (x + $mm)²이어야 해서 k = ${m3Yo(2 * mm)}. 중근은 x = −${m3Raseo(mm)} 합은 ${2 * mm} + (−$mm) = ${m3Yo(v)}.', '중근을 가지려면 좌변이 완전제곱식이 되어야 해요.', '좌변이 (x + m)²이면 (x + m)² = 0의 해는 x = −m 하나뿐이라 중근이 돼요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt root(bool t) {
    final (p, q) = retry(() => (_nz(r, -6, 6), _nz(r, -6, 6)), ((int, int) v) => v.$1 != v.$2);
    final shown = t ? p : retry(() => _nz(r, -6, 6), (int v) => v != p && v != q);
    return (text: 'x = ${mn(shown)}는 이차방정식 ${m3Quad(1, -(p + q), p * q)} = 0의 해이다.'.replaceFirst('${mn(shown)}는', m3Eun(mn(shown))), truth: t, why: '해는 ${_roots(p, q)}라서 ${t ? '맞아요' : '아니에요'}'.replaceFirst('${_roots(p, q)}라서', m3Raseo(_roots(p, q))));
  }

  HapStmt dbl(bool t) {
    final m = _nz(r, -7, 7), c = t ? m * m : m * m + _nz(r, -3, 3);
    final real = c == m * m;
    return (text: '이차방정식 ${m3Quad(1, -2 * m, c)} = 0은 중근을 갖는다.', truth: real, why: real ? '좌변이 (x ${m > 0 ? '−' : '+'} ${m.abs()})²이라서 중근을 가져요' : '상수항이 ${m3I(m * m)} 아니라서 완전제곱식이 아니에요');
  }

  HapStmt sq(bool t) {
    final a = _nz(r, -6, 6), b = pick(r, const [2, 3, 5, 6, 7]);
    final real = 'x = ${a == 0 ? '' : '${mn(a)} '}± √{$b}', fake = 'x = ${mn(-a)} ± √{$b}';
    return (text: '이차방정식 ${m3Lin(-a)}² = $b의 해는 ${t ? real : fake}이다.', truth: t, why: '${m3Lin(-a).replaceAll('(', '').replaceAll(')', '')} = ${m3Raseo('±√{$b}')} ${m3Yo(real)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [root, dbl, sq]), '대입해서 확인하고, 완전제곱식과 제곱근을 떠올려요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final a = rnd(r, 1, 6), b = rnd(r, 1, 6), s = a + b;
  final right = _roots(0, s), bad = 'x = $s';
  return m3Compare(
      r,
      '이차방정식 x(x − $a) = ${b == 1 ? '' : b}x의 해를 모두 구하면?',
      '정리하면 x² − ${s}x = 0이고 x(x − $s) = 0이므로 x = 0 또는 x = $s이다. 따라서 답은 $right이다.',
      '전개하여 이항하면 x² − ${s}x = 0이고 x로 묶으면 x(x − $s) = 0이므로 해는 두 개다. 따라서 답은 $right이다.',
      '양변을 x로 나누면 x − $a = ${m3Raseo(b)} x = $s이다. 따라서 답은 $bad이다.',
      right,
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(right)}.' : 'x가 0일 수도 있어서 양변을 x로 나누면 x = 0인 해를 잃어요. 바른 답은 ${m3Yo(right)}.', '문자로 양변을 나누지 말고 이항해서 인수분해해요.', '문자로 양변을 나누면 그 문자가 0인 경우가 사라져서 근 하나를 잃어요.'));
}

ElemAdvancedItem m3QuadeqLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Other(r),
      1 => _lv2Formula(r),
      2 => _lv2Double(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Build(Random r) {
  final (p, q) = retry(() => (_nz(r, -6, 6), _nz(r, -6, 6)), ((int, int) v) => v.$1 != v.$2);
  final lead = pick(r, const [1, 1, 2, 3]);
  final a = -lead * (p + q), b = lead * p * q, v = a + b;
  return _int(r, '두 근이 ${mn(p)}, ${mn(q)}인 이차방정식이 ${lead == 1 ? '' : lead}x² + ax + b = 0일 때, a + b의 값은?', v,
      trig('${lead == 1 ? '' : '$lead'}${m3Lin(-p)}${m3Lin(-q)} = ${m3Raseo(m3Quad(lead, a, b))} a = ${mn(a)}, b = ${m3Yo(mn(b))}. a + b = ${m3Yo(mn(v))}.', '두 근이 p와 q, x²의 계수가 a인 이차방정식은 a(x − p)(x − q) = 0이에요.', 'AB = 0이면 A = 0 또는 B = 0이라서 (x − p)(x − q) = 0의 해는 정확히 p와 q예요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Consec(Random r) {
  if (r.nextBool()) {
    final n = rnd(r, 3, 20), s = n * n + (n + 1) * (n + 1), v = n * (n + 1);
    return m1Num('연속하는 두 자연수의 제곱의 합이 $s일 때, 두 수의 곱은?', v,
        trig('작은 수를 x라 하면 x² + (x + 1)² = ${m3Raseo(s)} 2x² + 2x − ${s - 1} = 0, x² + x − ${(s - 1) ~/ 2} = 0이에요. (x − $n)(x + ${n + 1}) = 0이고 x는 자연수라서 x = ${m3Yo(n)}. 곱은 $n × ${n + 1} = ${m3Yo(v)}.', '구한 해가 문제의 조건(자연수)에 맞는지 확인해요.', '방정식을 풀면 근이 두 개 나오지만, 문제의 조건(자연수, 양수)에 맞지 않는 근은 답이 될 수 없어요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
  }
  final n = rnd(r, 2, 15) * 2, p = n * (n + 2), v = 2 * n + 2;
  return m1Num('연속하는 두 양의 짝수의 곱이 $p일 때, 두 수의 합은?', v,
      trig('작은 수를 x라 하면 x(x + 2) = ${m3Raseo(p)} x² + 2x − $p = 0, (x − $n)(x + ${n + 2}) = 0이에요. 짝수인 자연수는 x = ${m3Raseo(n)} 합은 $n + ${n + 2} = ${m3Yo(v)}.', '연속하는 짝수는 x, x + 2로 놓아요.', '연속하는 짝수는 2씩 차이 나서 작은 수를 x로 두면 다음 수는 x + 2예요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Road(Random r) {
  final (a, b, x) = retry(() => (rnd(r, 10, 30), rnd(r, 8, 25), rnd(r, 1, 5)), ((int, int, int) v) => v.$1 > v.$2 && v.$3 < v.$2 - 2);
  final s = (a - x) * (b - x);
  return m1Num('가로 $a m, 세로 $b m인 직사각형 모양의 땅에 폭이 일정한 길을 가로, 세로로 한 개씩 내었더니 길을 뺀 나머지 땅의 넓이가 $s m²일 때, 길의 폭은 몇 m인가?', x,
      trig('길을 한쪽으로 모으면 나머지 땅은 가로 ($a − x) m, 세로 ($b − x) m인 직사각형이에요. ($a − x)($b − x) = ${m3Raseo(s)} x² − ${a + b}x + ${a * b - s} = 0, (x − $x)(x − ${a + b - x}) = 0이에요. 0 < x < ${m3Raseo(b)} x = ${m3Yo(x)}.', '길을 가장자리로 옮겨도 넓이는 같아요. 해가 범위에 맞는지 확인해요.', '길을 떼어 한쪽으로 모아도 남은 땅은 잘리거나 겹치지 않아서 넓이가 같고, 길의 폭은 양수이면서 땅보다 작아야 해요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt disc(bool t) {
    final (b, c) = retry(() => (rnd(r, -8, 8), rnd(r, -9, 9)), ((int, int) v) => (v.$1 * v.$1 - 4 * v.$2 > 0) == t && v.$1 * v.$1 - 4 * v.$2 != 0);
    final d = b * b - 4 * c;
    return (text: '이차방정식 ${m3Quad(1, b, c)} = 0은 서로 다른 두 근을 갖는다.', truth: t, why: 'b² − 4ac = ${m3Raseo(mn(d))} ${d > 0 ? '서로 다른 두 근을 가져요' : '근이 없어요'}');
  }

  HapStmt build(bool t) {
    final (p, q) = retry(() => (_nz(r, -6, 6), _nz(r, -6, 6)), ((int, int) v) => v.$1 != v.$2 && v.$1 + v.$2 != 0);
    final real = m3Quad(1, -(p + q), p * q), fake = m3Quad(1, p + q, p * q);
    return (text: '두 근이 ${mn(p)}, ${mn(q)}인 이차방정식 중 x²의 계수가 1인 것은 ${t ? real : fake} = 0이다.', truth: t, why: '${m3Lin(-p)}${m3Lin(-q)} = ${m3Yo(real)}');
  }

  HapStmt cons(bool t) {
    final n = rnd(r, 3, 15), s = n * n + (n + 1) * (n + 1);
    return (text: '연속하는 두 자연수의 제곱의 합이 ${m3Myeon(s)} 두 수의 합은 ${t ? 2 * n + 1 : 2 * n + 3}이다.', truth: t, why: '두 수는 $n, ${m3Raseo(n + 1)} 합은 ${m3Yo(2 * n + 1)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [disc, build, cons]), '근의 개수는 b² − 4ac의 부호로, 식은 두 근으로 만들어요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (b, c) = retry(() => (rnd(r, 1, 6), pick(r, const [1, 2, 3, 4])), ((int, int) v) => v.$1 * v.$1 % v.$2 == 0 && v.$1 * v.$1 ~/ v.$2 >= 2 && v.$1 * v.$1 ~/ v.$2 <= 12);
  final m = b * b ~/ c, v = m - 1;
  return m3Compare(
      r,
      '이차방정식 (k − 1)x² + ${2 * b}x + $c = 0이 서로 다른 두 근을 갖도록 하는 자연수 k의 개수는?',
      '이차방정식이므로 k ≠ 1이고 ${(2 * b) * (2 * b)} − ${4 * c}(k − 1) > 0에서 k < ${m + 1}이다. k = 2, …, ${m3I(m)} 되어 개수는 $v이다. 따라서 답은 $v이다.'.replaceFirst('k = 2, …, ${m3I(m)} 되어', m == 2 ? 'k = 2만 되어' : 'k = 2, …, ${m3I(m)} 되어'),
      'k − 1 = t로 놓으면 t는 자연수이고 ${b * b} − ${c == 1 ? '' : c}t > 0에서 t < ${m3Raseo(m)} ${m - 1 == 1 ? 't = 1의' : 't = 1, …, ${m - 1}의'} $v개다. 따라서 답은 $v이다.',
      '${(2 * b) * (2 * b)} − ${4 * c}(k − 1) > 0에서 k < ${m + 1}이므로 k = 1, …, ${m3I(m)} 되어 개수는 $m이다. 따라서 답은 $m이다.',
      '$v',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(v)}.' : 'k = 1이면 이차항이 없어져 이차방정식이 아니에요. 바른 답은 ${m3Yo(v)}.', '이차방정식이라는 말이 있으면 x²의 계수가 0이 아니어야 해요.', 'x²의 계수가 0이면 일차방정식이 되어 버리니, 이차방정식이라는 조건이 있으면 그 계수는 0이 아니어야 해요.'));
}

ElemAdvancedItem m3QuadeqLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Build(r),
      1 => _lv3Consec(r),
      2 => _lv3Road(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Common(Random r) {
  final (rt, j1, j2) = retry(() => (_nz(r, -5, 5), _nz(r, -6, 6), _nz(r, -6, 6)), ((int, int, int) v) => v.$1 != v.$2 && v.$1 != v.$3 && v.$2 != v.$3);
  final a = -(rt + j1), c1 = rt * j1, d = -(rt + j2), b = rt * j2;
  final eq1 = '${_withA(c1)} = 0', eq2 = '${poly([(1, 'x²'), (d, 'x')])} + b = 0';
  if (r.nextBool()) {
    final v = a + b;
    return _int(r, '두 이차방정식 $eq1, $eq2의 공통인 근이 ${mn(rt)}일 때, 상수 a, b에 대하여 a + b의 값은?', v,
        trig('x = ${mn(rt)}를 두 식에 넣으면 a = ${mn(a)}, b = ${m3Yo(mn(b))}. a + b = ${m3Yo(mn(v))}.'.replaceFirst('x = ${mn(rt)}를', m3Eul('x = ${mn(rt)}')), '공통인 근은 두 방정식에 모두 대입할 수 있어요.', '공통인 근은 두 방정식을 모두 참으로 만드니 두 식에 각각 대입해 상수를 구할 수 있어요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
  }
  final v = j1 + j2;
  return _int(r, '두 이차방정식 $eq1, $eq2의 공통인 근이 ${mn(rt)}일 때, 두 방정식의 공통이 아닌 근의 합은?', v,
      trig('${m3Eul('x = ${mn(rt)}')} 넣으면 a = ${mn(a)}, b = ${m3Yo(mn(b))}. 첫 식은 ${m3Lin(-rt)}${m3Lin(-j1)} = 0, 둘째 식은 ${m3Lin(-rt)}${m3Lin(-j2)} = 0이라서 나머지 근은 ${mn(j1)}, ${m3Yo(mn(j2))}. 합은 ${m3Yo(mn(v))}.', '상수를 구한 뒤 각각 인수분해해서 나머지 근을 찾아요.', '상수가 정해지면 각 방정식이 완전히 정해지니 인수분해해서 나머지 근을 찾을 수 있어요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

List<int> _ks(int n) => [for (var d = 1; d * d <= n; d++) if (n % d == 0) d + n ~/ d];

ElemAdvancedItem _lv4IntRoots(Random r) {
  final n = pick(r, const [6, 8, 10, 12, 15, 16, 18, 20, 24, 28, 30, 36]), ks = _ks(n), v = ks.fold<int>(0, (a, b) => a + b);
  return m1Num('이차방정식 x² − kx + $n = 0의 두 근이 모두 자연수일 때, 가능한 k의 값을 모두 더하면?', v,
      trig('두 근을 p, q라 하면 (x − p)(x − q) = 0에서 pq = $n, k = p + q예요. 곱이 ${m3I(n)} 되는 자연수 쌍으로 k = ${ks.join(', ')}이고 합은 ${m3Yo(v)}.', '두 근의 곱이 상수항이 되는 자연수 쌍을 모두 찾아요.', '(x − p)(x − q)를 전개하면 상수항은 pq, x의 계수는 −(p + q)라서 곱이 정해진 자연수 쌍으로 가능한 계수를 모두 셀 수 있어요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv4Ball(Random r) {
  final (t1, t2) = retry(() => (rnd(r, 1, 4), rnd(r, 2, 8)), ((int, int) v) => v.$1 < v.$2);
  final v = 5 * (t1 + t2), h = 5 * t1 * t2, second = r.nextBool();
  final ans = second ? t2 : t1;
  return m1Num('지면에서 초속 $v m로 똑바로 위로 쏘아 올린 공의 t초 후의 높이가 (${v}t − 5t²) m일 때, 공의 높이가 ${second ? '두 번째로' : '처음으로'} $h m에 이르는 것은 몇 초 후인가?', ans,
      trig('${v}t − 5t² = ${m3Raseo(h)} t² − ${t1 + t2}t + ${t1 * t2} = 0, (t − $t1)(t − $t2) = 0이에요. 올라가면서 $t1초, 내려오면서 $t2초에 $h m가 돼서 답은 ${m3Yo(ans)}.', '높이가 같은 때는 올라갈 때와 내려올 때 두 번이에요.', '높이 식이 이차식이라 같은 높이를 놓은 방정식의 근이 두 개이고, 작은 근은 올라갈 때, 큰 근은 내려올 때예요.', '구한 근을 처음 방정식에 넣어 성립하는지, 문제의 조건에 맞는지 확인해요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt common(bool t) {
    final (rt, j1, j2) = retry(() => (_nz(r, -5, 5), _nz(r, -6, 6), _nz(r, -6, 6)), ((int, int, int) v) => {v.$1, v.$2, v.$3}.length == 3);
    final e1 = m3Quad(1, -(rt + j1), rt * j1), e2 = m3Quad(1, -(rt + j2), rt * j2);
    return (text: '두 이차방정식 $e1 = 0, $e2 = 0의 공통인 근은 ${mn(t ? rt : j1)}이다.', truth: t, why: '두 식의 해는 ${_roots(rt, j1)}, ${_roots(rt, j2)}라서 공통인 근은 ${m3Yo(mn(rt))}'.replaceFirst('${_roots(rt, j2)}라서', m3Raseo(_roots(rt, j2))));
  }

  HapStmt nat(bool t) {
    final n = pick(r, const [6, 8, 12, 16, 18, 20, 24]), c = _ks(n).length;
    return (text: '이차방정식 x² − kx + $n = 0의 두 근이 모두 자연수가 되도록 하는 k는 ${t ? c : c + 1}개이다.', truth: t, why: '곱이 ${m3I(n)} 되는 자연수 쌍으로 k는 $c개예요');
  }

  HapStmt sol(bool t) {
    final (p, q) = retry(() => (_nz(r, -7, 7), _nz(r, -7, 7)), ((int, int) v) => v.$1 < v.$2 && v.$1 + v.$2 != 0);
    final shown = t ? _roots(p, q) : _roots(-p, -q);
    return (text: '이차방정식 ${m3Quad(1, -(p + q), p * q)} = 0의 해는 $shown이다.', truth: t, why: '${m3Lin(-p)}${m3Lin(-q)} = 0이라서 ${m3Yo(_roots(p, q))}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [common, nat, sol]), '공통근은 대입, 자연수 근은 곱의 쌍, 해는 인수분해로 확인해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final p = _nz(r, -4, 5);
  final (m, n) = retry(() => (_nz(r, -6, 6), _nz(r, -6, 6)), ((int, int) v) => v.$1 < v.$2 && v.$1 + v.$2 != 0 && v.$1 + p != v.$2 + p);
  final s = m + n, t = m * n, sub = m3Lin(-p);
  final eq = '$sub² ${s > 0 ? '−' : '+'} ${s.abs() == 1 ? '' : s.abs()}$sub ${t > 0 ? '+' : '−'} ${t.abs()} = 0';
  final r1 = m + p, r2 = n + p, v = r1 + r2, bad = s;
  final full = m3Quad(1, -(r1 + r2), r1 * r2);
  return m3Compare(
      r,
      '이차방정식 $eq의 모든 해의 합은?',
      '전개하여 정리하면 $full = 0이고 ${m3Lin(-r1)}${m3Lin(-r2)} = 0이므로 x = ${mn(r1)} 또는 x = ${mn(r2)}이다. 합은 ${mn(v)}이다. 따라서 답은 ${mn(v)}이다.',
      '${p > 0 ? 'x − $p' : 'x + ${-p}'} = A로 놓으면 A = ${mn(m)} 또는 A = ${mn(n)}이고 x = A ${p > 0 ? '+ $p' : '− ${-p}'}이므로 x = ${mn(r1)} 또는 x = ${mn(r2)}이다. 따라서 답은 ${mn(v)}이다.',
      '${p > 0 ? 'x − $p' : 'x + ${-p}'} = A로 놓으면 A² ${s > 0 ? '−' : '+'} ${s.abs() == 1 ? '' : s.abs()}A ${t > 0 ? '+' : '−'} ${t.abs()} = 0에서 A = ${mn(m)} 또는 A = ${mn(n)}이므로 모든 해의 합은 ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.',
      mn(v),
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(mn(v))}.' : 'A의 값을 구한 뒤 x로 되돌리지 않았어요. x = A ${p > 0 ? '+ $p' : '− ${-p}'}이므로 바른 답은 ${m3Yo(mn(v))}.', '치환해서 푼 뒤에는 반드시 원래 문자로 되돌려요.', '치환한 문자의 값은 원래 문자의 값이 아니라서 되돌려야 실제 해가 나와요.'));
}

ElemAdvancedItem m3QuadeqLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Common(r),
      1 => _lv4IntRoots(r),
      2 => _lv4Ball(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3QuadeqLadder = ElemAdvancedLadder(
  unitId: 'm3-quadeq',
  treeId: '중3-이차방정식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '한 근과 다른 근 · 근의 공식 · 중근',
      summary: '한 근을 대입해 상수와 다른 근을 구하고, 근의 공식으로 풀며, 중근을 가질 조건을 써요.',
      typeTitles: const ['한 근이 주어질 때 다른 근', '근의 공식', '중근의 조건', '〈보기〉 해 · 중근 · 제곱근 풀이', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3QuadeqLv2,
      guideSource: m3QuadeqGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '이차방정식 만들기 · 활용',
      summary: '두 근으로 이차방정식을 만들고, 연속하는 수와 길을 낸 땅의 넓이 문제를 이차방정식으로 풀어요.',
      typeTitles: const ['두 근으로 이차방정식 만들기', '연속하는 수', '길을 낸 땅의 넓이', '〈보기〉 근의 개수 · 식 만들기 · 활용', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3QuadeqLv3,
      guideSource: m3QuadeqGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '공통인 근 · 자연수 근 · 쏘아 올린 공',
      summary: '두 방정식의 공통인 근, 두 근이 자연수일 조건을 다루고, 높이를 나타낸 식으로 시각을 구해요.',
      typeTitles: const ['공통인 근', '두 근이 자연수일 조건', '쏘아 올린 공', '〈보기〉 공통근 · 자연수 근 · 해', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3QuadeqLv4,
      guideSource: m3QuadeqGuideLv4,
    ),
  ],
);
