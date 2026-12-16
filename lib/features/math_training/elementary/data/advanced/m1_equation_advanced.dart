/// 중1 「일차방정식」(대단원 `m1-equation`, 저장 기준 `중1-일방-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 괄호 · 소수 · 분수가 있는 일차방정식, 해가 주어질 때 상수 구하기, 활용(연속수 · 나이 · 과부족 · 거리 · 둘레), 〈보기〉(등식의 성질 · 해 · 항등식), 풀이 비교.
/// - Lv 3 심화: 해가 같은 두 방정식, 해가 없거나 무수히 많은 방정식, 활용(일 · 농도 · 원가 · 의자 · 만남), 〈보기〉(해 판단), 풀이 비교(과부족).
/// - Lv 4 최상위: 해가 자연수가 되는 조건, 잘못 풀어 얻은 해에서 바른 해 찾기, 활용(기차 · 시계 · 호수 둘레 · 이익률), 〈보기〉(상수에 따른 해), 풀이 비교(기차).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_equation_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

ElemAdvancedItem _intAns(Random r, String prompt, int v, List<int> wrong, String expl) =>
    v >= 0 ? m1Num(prompt, v, expl) : m1IntChoice(r, prompt, v, wrong, expl);

/// 상수항을 이어 붙인다: ' + 3', ' − 3', ''.
String _cst(int c) => c == 0 ? '' : (c > 0 ? ' + $c' : ' − ${-c}');

/// 괄호 앞 계수: 2(…), −3(…).
String _k(int k) => k == 1 ? '' : (k == -1 ? '−' : mn(k));

/// 소수(10분의 몇) 글: 13 → 1.3, −5 → −0.5, 20 → 2.
String _dabs(int t) => t % 10 == 0 ? '${t ~/ 10}' : '${t ~/ 10}.${t % 10}';
String _dpoly(List<(int, String)> ts) {
  final b = StringBuffer();
  for (final (c, v) in ts) {
    if (c == 0) continue;
    final body = v.isEmpty ? _dabs(c.abs()) : (c.abs() == 10 ? v : '${_dabs(c.abs())}$v');
    b.write(b.isEmpty ? (c < 0 ? '−$body' : body) : (c < 0 ? ' − $body' : ' + $body'));
  }
  return b.isEmpty ? '0' : b.toString();
}

/// 괄호가 있는 방정식 (좌변, 우변, 해 설명). 해는 [x0].
(String, String, String) _bracketEq(Random r, int x0) {
  final a = pick(r, const [-4, -3, -2, 2, 3, 4, 5]);
  final d = retry(() => pick(r, const [-3, -2, 2, 3, 4, 6]), (int v) => v != a);
  final b = _nz(r, -6, 6), e = _nz(r, -6, 6);
  final c0 = d * (x0 + e) - a * (x0 + b);
  final l = '${_k(a)}(${lin(1, b)})${_cst(c0)}', rr = '${_k(d)}(${lin(1, e)})';
  final how = '괄호를 풀면 ${lin(a, a * b + c0)} = ${lin(d, d * e)}이고, 이항하면 ${lin(a - d, 0)} = ${mn(d * e - a * b - c0)}이니 x = ${yo(mn(x0))}.';
  return (l, rr, how);
}

/// 소수 계수 방정식.
(String, String, String) _decEq(Random r, int x0) => retry(() {
      final a = _nz(r, -15, 15), c = _nz(r, -15, 15), b = _nz(r, -30, 30);
      final d = (a - c) * x0 + b;
      final l = _dpoly([(a, 'x'), (b, '')]), rr = _dpoly([(c, 'x'), (d, '')]);
      final how = '양변에 10을 곱하면 ${lin(a, b)} = ${lin(c, d)}이고, ${lin(a - c, 0)} = ${mn(d - b)}이니 x = ${yo(mn(x0))}.';
      return (l, rr, how, a != c && (a % 10 != 0 || c % 10 != 0 || b % 10 != 0) && d != 0);
    }, ((String, String, String, bool) v) => v.$4).let((v) => (v.$1, v.$2, v.$3));

/// 분수 계수 방정식: {a1x + p/m} ± {a2x + q/n} = K (K 정수).
(String, String, String) _fracEq(Random r, int x0) => retry(() {
      final m = rnd(r, 2, 6), n = retry(() => rnd(r, 2, 6), (int v) => v != m);
      final a1 = _nz(r, -3, 4), a2 = _nz(r, -3, 4), p = _nz(r, -7, 7), q = _nz(r, -7, 7);
      final plus = r.nextBool();
      final s = plus ? 1 : -1;
      final lhs = qadd(qn(a1 * x0 + p, m), qmul(qn(s), qn(a2 * x0 + q, n)));
      final coef = qadd(qn(a1, m), qmul(qn(s), qn(a2, n)));
      final ok = qisInt(lhs) && coef.$1 != 0 && gcd(gcd(a1.abs(), p.abs()), m) == 1 && gcd(gcd(a2.abs(), q.abs()), n) == 1;
      final l = '{${lin(a1, p)}/$m} ${plus ? '+' : '−'} {${lin(a2, q)}/$n}', rr = mn(lhs.$1);
      final lc = lcm(m, n);
      final how = '양변에 분모의 최소공배수 ${m1Eul(lc)} 곱하면 ${_k(lc ~/ m)}(${lin(a1, p)}) ${plus ? '+' : '−'} ${_k(lc ~/ n)}(${lin(a2, q)}) = ${mn(lc * lhs.$1)}이고, 정리하면 x = ${yo(mn(x0))}.'
;
      return (l, rr, how, ok);
    }, ((String, String, String, bool) v) => v.$4).let((v) => (v.$1, v.$2, v.$3));

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Solve(Random r) {
  final x0 = _nz(r, -7, 9);
  final kind = rnd(r, 0, 2);
  final (l, rr, how) = kind == 0 ? _bracketEq(r, x0) : (kind == 1 ? _decEq(r, x0) : _fracEq(r, x0));
  return _intAns(r, '일차방정식 $l = $rr의 해가 x = k일 때, k의 값은?', x0, [-x0, x0 + 1, x0 - 1, x0 + 2],
      trig(how, kind == 0 ? '괄호는 분배법칙으로 풀고, x항은 좌변 · 상수항은 우변으로 이항해요.' : (kind == 1 ? '소수는 양변에 10을 곱해 정수 계수로 바꿔요. 정수항에도 꼭 곱해요.' : '분수는 분모의 최소공배수를 양변의 모든 항에 곱해요.'), '등식의 양변에 같은 수를 더하거나 빼고, 0이 아닌 같은 수를 곱하거나 나눠도 등식은 그대로라서 해가 바뀌지 않아요.', '구한 값을 처음 식에 넣어 양변이 같아지는지 확인해요.'));
}

ElemAdvancedItem _lv2Param(Random r) {
  final x0 = retry(() => _nz(r, -5, 6), (int v) => v != -1);
  if (r.nextBool()) {
    final a = _nz(r, -6, 6), c = retry(() => _nz(r, -6, 6), (int v) => v != a);
    final b = c * x0 - a - a * x0;
    return _intAns(r, 'x에 대한 일차방정식 ${lin(1, b).replaceFirst('x', 'ax')} = ${lin(c, 0)} − a의 해가 x = ${mn(x0)}일 때, 상수 a의 값은?', a, [-a, a + 1, a - 1, c],
        trig('x = ${m1Eul(mn(x0))} 대입하면 ${mn(x0)}a${_cst(b)} = ${mn(c * x0)} − a, ${x0 + 1 == 1 ? '' : mn(x0 + 1)}a = ${mn(c * x0 - b)}이니 a = ${yo(mn(a))}.'.replaceFirst('−1a', '−a').replaceFirst(' 1a', ' a'),
            '해가 주어지면 x에 그 수를 대입해 상수에 대한 방정식으로 바꿔요.', '해는 방정식을 참으로 만드는 값이라, 대입하면 모르는 것이 상수 하나뿐인 방정식으로 바뀌어요.', '구한 값을 처음 식에 넣어 양변이 같아지는지 확인해요.'));
  }
  final a = _nz(r, -5, 5), k = retry(() => _nz(r, -5, 5), (int v) => v != x0), m = retry(() => _nz(r, -5, 5), (int v) => v != a);
  final n = a * (x0 - k) - m * x0;
  return _intAns(r, 'x에 대한 일차방정식 a(${lin(1, -k)}) = ${lin(m, n)}의 해가 x = ${mn(x0)}일 때, 상수 a의 값은?', a, [-a, a + 1, a - 1, m],
      trig('x = ${m1Eul(mn(x0))} 대입하면 a × ${pn(x0 - k)} = ${mn(m * x0 + n)}이니 a = ${yo(mn(a))}.', '해가 주어지면 x에 그 수를 대입해 상수에 대한 방정식으로 바꿔요.', '해는 방정식을 참으로 만드는 값이라, 대입하면 모르는 것이 상수 하나뿐인 방정식으로 바뀌어요.'));
}

ElemAdvancedItem _lv2Word(Random r) {
  switch (rnd(r, 0, 4)) {
    case 0:
      final step = rnd(r, 1, 2);
      final mid = step == 1 ? rnd(r, 10, 99) : rnd(r, 5, 49) * 2 + (r.nextBool() ? 1 : 0);
      final kind = step == 1 ? '자연수' : (mid.isOdd ? '홀수' : '짝수');
      final big = r.nextBool();
      final ans = big ? mid + step : mid - step;
      return m1Num('연속하는 세 $kind의 합이 ${3 * mid}일 때, 가장 ${big ? '큰' : '작은'} 수는?', ans,
          trig('가운데 수를 x라 하면 세 수는 x − $step, x, x + ${yo(step)}. 합은 3x = ${3 * mid}이니 x = $mid, 가장 ${big ? '큰' : '작은'} 수는 ${yo(ans)}.',
              '연속하는 수는 가운데 수를 x로 놓으면 식이 간단해요.', '가운데 수를 x로 두면 양옆이 x − d, x + d로 대칭이라 더할 때 d가 지워져요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 1:
      final s = rnd(r, 3, 15), k = rnd(r, 2, 4), t = rnd(r, 1, 15);
      final f = k * (s + t) - t;
      if (f - s < 20 || f > 60) return _lv2Word(r);
      return m1Num('현재 아버지의 나이는 $f세, 아들의 나이는 $s세이다. 아버지의 나이가 아들의 나이의 $k배가 되는 것은 몇 년 후인가?', t,
          trig('x년 후라 하면 ${yo('$f + x = $k($s + x)')}. ${f - k * s} = ${k - 1 == 1 ? '' : k - 1}x이니 x = ${yo(t)}.', 'x년 후에는 두 사람 모두 x살씩 많아져요.', '시간이 지나면 모든 사람이 같은 만큼 나이를 먹으니 두 사람 모두에게 x를 더해요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 2:
      final a = rnd(r, 2, 6), c = a + rnd(r, 1, 3), n = rnd(r, 5, 30), b = rnd(r, 1, 12), d = (c - a) * n - b;
      if (d <= 0) return _lv2Word(r);
      final askCandy = r.nextBool();
      return m1Num('학생들에게 사탕을 나누어 주는데 한 명에게 $a개씩 주면 $b개가 남고, $c개씩 주면 $d개가 모자란다. ${askCandy ? '사탕은 모두 몇 개인가?' : '학생은 몇 명인가?'}',
          askCandy ? a * n + b : n,
          trig('학생을 x명이라 하면 사탕의 개수는 ${a}x + $b = ${c}x − ${yo(d)}. ${c - a == 1 ? '' : c - a}x = ${b + d}이니 ${askCandy ? 'x = $n, 사탕은 $a × $n + $b = ${yo(a * n + b)}' : 'x = ${yo(n)}'}.',
              '과부족 문제는 「나누어 주는 물건의 개수」가 같다는 식을 세워요.', '나눠 주는 방법이 달라도 물건의 전체 개수는 하나라서 두 표현을 같다고 놓아요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 3:
      final (u, v) = pick(r, const [(2, 3), (3, 4), (4, 6), (3, 6), (4, 5), (2, 4), (3, 5), (5, 6)]);
      final dist = lcm(u, v) * rnd(r, 1, 4);
      final total = dist ~/ u + dist ~/ v;
      return m1Num('두 지점 A, B 사이를 왕복하는데 갈 때는 시속 $u km, 올 때는 시속 $v km로 걸었더니 모두 $total시간이 걸렸다. 두 지점 사이의 거리는 몇 km인가?', dist,
          trig('거리를 x km라 하면 {x/$u} + {x/$v} = ${yo(total)}. 양변에 ${m1Eul(lcm(u, v))} 곱해 풀면 x = ${yo(dist)}.',
              '시간 = 거리 ÷ 속력으로 갈 때와 올 때의 시간을 각각 식으로 써요.', '거리 = 속력 × 시간이라서 시간 = 거리 ÷ 속력이에요. 갈 때와 올 때 거리는 같고 시간만 달라요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    default:
      final h = rnd(r, 3, 20), k = rnd(r, 1, 9);
      final p = 2 * (2 * h + k);
      return m1Num('둘레의 길이가 $p cm인 직사각형의 가로의 길이가 세로의 길이보다 $k cm 길 때, 가로의 길이는 몇 cm인가?', h + k,
          trig('세로를 x cm라 하면 2(x + x + $k) = ${yo(p)}. 풀면 x = $h이니 가로는 ${yo(h + k)}.', '모르는 것 하나를 x로 놓고 나머지를 x로 나타내요.', '미지수가 하나뿐인 일차방정식으로 만들려면 나머지 양을 모두 그 하나로 나타내야 해요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
  }
}

HapStmt _stProp(Random r, bool t) {
  final c = rnd(r, 2, 9), d = retry(() => rnd(r, 2, 9), (int v) => v != c);
  final trues = ['a = b이면 a + $c = b + $c이다.', 'a = b이면 $c − a = $c − b이다.', 'a = b이면 {a/$c} = {b/$c}이다.', '${c}a = ${c}b이면 a = b이다.', 'a − $c = b − $c이면 a = b이다.'];
  final falses = ['a = b이면 a + $c = b − $c이다.', 'ac = bc이면 a = b이다.', 'a = b이면 $c − a = b − $c이다.', '{a/$c} = {b/$d}이면 a = b이다.', 'a = b이면 {a/c} = {b/c}이다.'];
  final s = pick(r, t ? trues : falses);
  return (text: s, truth: t, why: t ? '양변에 같은 수를 더하거나 빼거나 곱하거나 0이 아닌 같은 수로 나누어도 등식은 성립해요.' : '양변에 「같은」 연산을 해야 하고, c = 0이면 0으로 나누거나 곱해서 깨지는 경우가 있어 항상 성립하지는 않아요.');
}

HapStmt _stRoot(Random r, bool t) {
  final x0 = _nz(r, -6, 6);
  final (l, rr, _) = _bracketEq(r, x0);
  final say = t ? x0 : x0 + pick<int>(r, const [-2, -1, 1, 2]);
  return (text: '${m1Eun('x = ${mn(say)}')} 방정식 $l = $rr의 해이다.', truth: t, why: '방정식을 풀면 x = ${yo(mn(x0))}.');
}

HapStmt _stLinear(Random r, bool t) {
  final a = rnd(r, 2, 6), b = rnd(r, 1, 9), c = retry(() => rnd(r, 1, 9), (int v) => v != b);
  final trues = ['x² + ${a}x = x² − $b', '$a(x − $b) = x', '{x/$a} = $b − x', '${a}x − $b = ${a + 1}x + $c'];
  final falses = ['$a(x + $b) = ${a}x + ${a * b}', 'x² − $b = ${a}x', '${a}x − $b = ${a}x + $c', '{$a/x} = $b'];
  final e = pick(r, t ? trues : falses);
  final why = t
      ? '모든 항을 좌변으로 이항해 정리하면 (일차식) = 0 꼴이라 일차방정식이에요.'
      : (e.contains('x²') ? '정리해도 x²항이 남아서 일차방정식이 아니에요.' : (e.contains('/x') ? '분모에 x가 있어서 일차방정식이 아니에요.' : '정리하면 x가 없어져(x의 계수가 0) 일차방정식이 아니에요.'));
  return (text: '${m1Eun(e)} 일차방정식이다.', truth: t, why: why);
}

HapStmt _stIdentity(Random r, bool t) {
  final a = rnd(r, 2, 5), b = _nz(r, -6, 6), c = _nz(r, -5, 5);
  final l = '$a(${lin(1, b)})${_cst(c)}';
  final right = lin(a, a * b + c), wrong = lin(a, a * b - c);
  return (text: '등식 $l = ${m1Eun(t ? right : wrong)} x에 대한 항등식이다.', truth: t, why: '좌변을 정리하면 ${yo(right)}. 양변이 같아야 항등식이에요.');
}

HapStmt _stMove(Random r, bool t) {
  final a = rnd(r, 2, 9), b = rnd(r, 1, 9), c = _nz(r, -9, 9);
  final right = c + b, wrong = c - b;
  return (text: '방정식 ${a}x − $b = ${mn(c)}에서 −${m1Eul(b)} 이항하면 ${a}x = ${mn(t ? right : wrong)}이다.', truth: t, why: '−$b를 우변으로 옮기면 부호가 바뀌어 ${m1I('+$b')} 되니 ${a}x = ${yo(mn(right))}.'.replaceFirst('−$b를', '−${m1Eul(b)}'));
}

ElemAdvancedItem _lv2Hap(Random r) => m1Hap(
      '등식과 방정식에 대하여',
      m1HapStmts(r, [(t) => _stProp(r, t), (t) => _stRoot(r, t), (t) => _stLinear(r, t), (t) => _stIdentity(r, t), (t) => _stMove(r, t)]),
      '등식의 성질은 「양변에 같은 일」, 일차방정식은 「정리한 뒤의 모양」으로 판단해요.',
    );

ElemAdvancedItem _lv2Compare(Random r) {
  final v = retry(() {
    final x0 = _nz(r, -6, 8);
    final a = _nz(r, -9, 9), c = _nz(r, -9, 9), b = _nz(r, -9, 9);
    final num = (a - c) * x0 + b;
    return (x0, a, c, b, num ~/ 10, num % 10 == 0 && num != 0 && a != c && (b - num ~/ 10) % (a - c) != 0);
  }, ((int, int, int, int, int, bool) v) => v.$6);
  final (x0, a, c, b, kk, _) = v;
  final l = _dpoly([(a, 'x'), (b, '')]), rr = _dpoly([(c, 'x'), (kk * 10, '')]);
  final badV = qn(kk - b, a - c);
  final good1 = '양변에 10을 곱하면 ${lin(a, b)} = ${lin(c, 10 * kk)}이므로 ${lin(a - c, 0)} = ${mn(10 * kk - b)}, x = ${mn(x0)}이다. 따라서 답은 ${mn(x0)}이다.';
  final good2 = 'x항과 상수항을 각각 이항하면 ${_dpoly([(a - c, 'x')])} = ${_dpoly([(10 * kk - b, '')])}이므로 x = ${mn(x0)}이다. 따라서 답은 ${mn(x0)}이다.';
  final bad = '양변에 10을 곱하면 ${lin(a, b)} = ${lin(c, kk)}이므로 ${lin(a - c, 0)} = ${mn(kk - b)}, x = ${qs(badV)}이다. 따라서 답은 ${qs(badV)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('일차방정식 $l = $rr의 해가 x = k일 때, k의 값은?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, mn(x0),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(mn(x0))}.' : '10을 곱할 때 정수항 ${mn(kk)}에도 곱해야 ${mn(kk * 10)}이 돼요. 바른 답은 ${yo(mn(x0))}.'.replaceFirst('${mn(kk * 10)}이 돼요', '${m1I(mn(kk * 10))} 돼요'),
          '양변에 수를 곱할 때는 「모든 항」에 곱해요. 정수항을 빠뜨리기 쉬워요.', '등식의 성질은 양변 전체에 같은 수를 곱하는 것이라 한 항이라도 빠지면 다른 등식이 돼요.'));
}

ElemAdvancedItem m1EquationLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Solve(r),
      1 => _lv2Param(r),
      2 => _lv2Word(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Same(Random r) {
  final x0 = _nz(r, -5, 6);
  final (l, rr, how) = r.nextBool() ? _bracketEq(r, x0) : _decEq(r, x0);
  final a = _nz(r, -6, 6), q = retry(() => _nz(r, -5, 5), (int v) => v != a), s = _nz(r, -8, 8);
  final p = q * x0 - s - a * x0;
  final eq2 = '${lin(1, p).replaceFirst('x', 'ax')} = ${lin(q, -s)}';
  return _intAns(r, '두 일차방정식 $l = $rr, $eq2의 해가 같을 때, 상수 a의 값은?', a, [-a, a + 1, a - 1, q],
      trig('$how 두 번째 방정식에 x = ${m1Eul(mn(x0))} 대입하면 ${mn(x0)}a${_cst(p)} = ${mn(q * x0 - s)}이니 a = ${yo(mn(a))}.'.replaceFirst(' 1a', ' a').replaceFirst('−1a', '−a'),
          '상수가 없는 방정식부터 풀어 해를 구하고, 그 해를 다른 방정식에 대입해요.', '해가 같으니 먼저 구한 해를 다른 방정식에 넣어도 성립해야 하고, 그 식이 상수를 구하는 방정식이에요.', '구한 값을 처음 식에 넣어 양변이 같아지는지 확인해요.'));
}

ElemAdvancedItem _lv3Special(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final p = _nz(r, -7, 7), q = _nz(r, -9, 9);
      final askSum = r.nextBool();
      final av = -q, bv = p;
      final v = askSum ? av + bv : av * bv;
      return _intAns(r, 'x에 대한 등식 ${lin(p, 0)} + a = bx ${q > 0 ? '−' : '+'} ${m1I(q.abs())} x에 대한 항등식일 때, 상수 a, b에 대하여 ${askSum ? 'a + b' : 'ab'}의 값은?',
          v, [-v, av - bv, bv - av, v + 1],
          trig('항등식은 양변의 x의 계수와 상수항이 각각 같아요. b = ${mn(p)}, a = ${mn(av)}이니 ${askSum ? 'a + b' : 'ab'} = ${yo(mn(v))}.', '항등식 = 어떤 x를 넣어도 성립 = 양변이 같은 식이에요.', '어떤 x를 넣어도 성립하려면 좌변과 우변이 완전히 같은 식이어야 해서 계수끼리, 상수끼리 같아요.'));
    case 1:
      final k = _nz(r, -6, 6), m = _nz(r, -6, 6);
      final n = retry(() => _nz(r, -9, 9), (int v) => v != -m * k);
      return _intAns(r, 'x에 대한 방정식 a(${lin(1, -k)}) = ${lin(m, n)}의 해가 없을 때, 상수 a의 값은?', m, [-m, m + 1, m - 1, n],
          trig('정리하면 (a ${m > 0 ? '−' : '+'} ${m.abs()})x = ${lin(k, n, 'a')} 꼴이에요. 해가 없으려면 x의 계수가 0이고 우변이 0이 아니어야 해서 a = ${yo(mn(m))}. 이때 우변은 ${yo(mn(n + k * m))}.',
              '「0 × x = (0이 아닌 수)」 꼴이면 해가 없고, 「0 × x = 0」 꼴이면 해가 무수히 많아요.', 'x의 계수가 0이면 좌변은 x와 상관없이 0이에요. 그래서 우변이 0이 아니면 맞는 x가 없고, 우변도 0이면 모든 x가 맞아요.'));
    default:
      final k = _nz(r, -6, 6), m = rnd(r, 1, 9), p = _nz(r, -6, 6);
      final av = p, bv = p * k - m;
      final v = av + bv;
      return _intAns(r, 'x에 대한 방정식 a(${lin(1, k)}) − $m = ${lin(p, 0)} + b의 해가 무수히 많을 때, 상수 a, b에 대하여 a + b의 값은?', v, [-v, av - bv, v + 2 * m, v - 1],
          trig('해가 무수히 많으려면 모든 x에 대하여 성립해야 해서 양변이 같은 식이어야 해요. a = ${mn(p)}이고 좌변 상수항 ${mn(p * k)} − $m = b이니 b = ${mn(bv)}, a + b = ${yo(mn(v))}.',
              '「0 × x = 0」 꼴이 되도록 x의 계수와 상수항을 각각 맞춰요.', '모든 x에 대하여 성립하려면 x가 무엇이든 0 = 0이 되어야 해서 계수와 상수항이 모두 0이어야 해요.'));
  }
}

ElemAdvancedItem _lv3Word(Random r) {
  switch (rnd(r, 0, 4)) {
    case 0:
      final (a, b) = pick(r, const [(3, 6), (4, 12), (6, 12), (10, 15), (12, 24), (6, 30), (20, 30), (12, 6), (15, 10), (24, 12), (8, 24), (18, 9), (30, 20), (12, 4)]);
      if (r.nextBool()) {
        final t = a * b ~/ (a + b);
        return m1Num('A가 혼자 하면 $a일, B가 혼자 하면 $b일 걸리는 일이 있다. 이 일을 A와 B가 함께 하면 며칠 만에 끝낼 수 있는가?', t,
            trig('전체 일의 양을 1이라 하면 하루에 A는 {1/$a}, B는 {1/$b}만큼 해요. x일이 걸린다 하면 ({1/$a} + {1/$b})x = 1이니 x = ${yo(t)}.', '일의 양 문제는 전체를 1로 놓고 하루에 하는 양을 분수로 나타내요.', '전체 일을 1로 두면 a일 걸리는 사람은 하루에 전체의 {1/a}만큼 하므로 일의 양을 더할 수 있어요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
      }
      final t1 = retry(() => rnd(r, 1, a - 1), (int v) => (b * (a - v)) % a == 0);
      final rest = b * (a - t1) ~/ a;
      return m1Num('A가 혼자 하면 $a일, B가 혼자 하면 $b일 걸리는 일이 있다. 이 일을 A가 혼자 $t1일 동안 한 뒤 나머지를 B가 혼자 끝냈다면 B가 일한 날은 며칠인가?', rest,
          trig('B가 x일 일했다 하면 {$t1/$a} + {x/$b} = 1이에요. 풀면 x = ${yo(rest)}.'.replaceAll('{$t1/$a}', fr(t1, a)), '전체를 1로 놓고 각자 한 양을 더하면 1이 돼요.', '각자 한 일의 양을 모두 더하면 전체 일 1이 되어야 하니까 그 등식이 방정식이에요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 1:
      final (p, q) = pick(r, const [(10, 8), (12, 8), (15, 10), (20, 16), (12, 9), (10, 5), (8, 6), (9, 6), (16, 12), (18, 12), (20, 15)]);
      final w = q * rnd(r, 1, 6) * 50;
      final add = w * (p - q) ~/ q;
      if (w * (p - q) % q != 0) return _lv3Word(r);
      return m1Num('농도가 $p%인 소금물 $w g에 물을 더 넣어 농도가 $q%인 소금물을 만들려고 한다. 더 넣어야 하는 물의 양은 몇 g인가?', add,
          trig('물을 더 넣어도 소금의 양은 그대로예요. $w × ${fr(p, 100)} = ($w + x) × ${fr(q, 100)}을 풀면 x = ${yo(add)}.', '농도 문제는 「소금의 양」이 같다는 식을 세워요.', '(소금의 양) = (소금물의 양) × {(농도)/100}이고, 물을 넣거나 증발시켜도 소금의 양은 변하지 않아요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 2:
      final p = pick(r, const [10, 20, 25, 30, 40, 50]);
      final cost = rnd(r, 4, 40) * 1000;
      final d = rnd(r, 1, (cost * p ~/ 100) ~/ 100 - 1) * 100;
      final g = cost * p ~/ 100 - d;
      if (g <= 0) return _lv3Word(r);
      return m1Num('어떤 물건의 원가에 $p%의 이익을 붙여 정가를 정했다가, 정가에서 $d원을 할인하여 팔았더니 $g원의 이익이 생겼다. 이 물건의 원가는 몇 원인가?', cost,
          trig('원가를 x원이라 하면 정가는 ${linFr(100 + p, 100, 0, 1)}원이에요. ${linFr(100 + p, 100, 0, 1)} − $d = x + ${m1Ro(g)} 풀면 x = ${yo(cost)}.'.replaceFirst(m1Ro(g), '$g이니'),
              '(판매 가격) − (원가) = (이익)으로 식을 세워요.', '이익은 판 값에서 산 값을 뺀 것이라 (판매 가격) − (원가) = (이익)이 기본 식이에요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 3:
      final a = rnd(r, 3, 6), c = a + rnd(r, 1, 3), e = rnd(r, 1, 4);
      final n = rnd(r, 8, 30), b = c * (n - e) - a * n;
      if (b <= 0) return _lv3Word(r);
      return m1Num('긴 의자 하나에 학생이 $a명씩 앉으면 $b명이 앉지 못하고, $c명씩 앉으면 의자 $e개가 비고 나머지 의자에는 빈자리 없이 앉는다. 학생은 모두 몇 명인가?', a * n + b,
          trig('의자를 x개라 하면 ${a}x + $b = $c(x − $e)예요. 풀면 x = $n이니 학생은 $a × $n + $b = ${yo(a * n + b)}.', '의자 수를 x로 놓고 학생 수를 두 가지로 나타내요.', '학생 수는 앉는 방법이 달라도 같으니 두 가지 표현을 같다고 놓아요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    default:
      if (r.nextBool()) {
        final u = rnd(r, 2, 6), v = rnd(r, 2, 6), t = rnd(r, 1, 5);
        final dist = t * (u + v);
        return m1Num('$dist km 떨어진 두 사람이 마주 보고 동시에 출발하여 각각 시속 $u km, 시속 $v km로 걸을 때, 두 사람이 만나는 것은 출발한 지 몇 시간 후인가?', t,
            trig('x시간 후 만난다 하면 두 사람이 걸은 거리의 합이 ${m1Ro(dist)} ${u}x + ${v}x = $dist, x = ${yo(t)}.'.replaceFirst(m1Ro(dist), '$dist km라서'), '마주 보고 걸으면 거리의 합, 따라가면 거리가 같다는 식을 세워요.', '마주 보고 걸으면 두 사람이 걸은 거리를 합쳐 처음 거리가 되고, 따라가면 만날 때 두 사람이 출발점에서 간 거리가 같아요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
      }
      final u = rnd(r, 4, 8) * 10, v = u + rnd(r, 1, 4) * 10, m = rnd(r, 2, 12);
      if (u * m % (v - u) != 0) return _lv3Word(r);
      final t = u * m ~/ (v - u);
      return m1Num('동생이 집을 출발한 지 $m분 후에 형이 같은 길로 동생을 따라갔다. 동생은 분속 $u m, 형은 분속 $v m로 걸을 때, 형이 동생을 만나는 것은 형이 출발한 지 몇 분 후인가?', t,
          trig('형이 출발한 지 x분 후 만난다 하면 두 사람이 걸은 거리가 같아요. ${v}x = $u(x + $m)이니 x = ${yo(t)}.', '따라가는 문제는 「걸은 거리가 같다」로 식을 세워요.', '따라잡는 순간 두 사람은 같은 지점에 있으니 출발점에서 걸은 거리가 같아요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
  }
}

ElemAdvancedItem _lv3Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final x0 = _nz(r, -6, 6);
      final (l, rr, _) = r.nextBool() ? _decEq(r, x0) : _fracEq(r, x0);
      final say = t ? x0 : x0 + pick<int>(r, const [-2, -1, 1, 2]);
      return (text: '방정식 $l = $rr의 해는 x = ${mn(say)}이다.', truth: t, why: '풀면 x = ${yo(mn(x0))}.');
    },
    (t) {
      final x0 = _nz(r, -5, 5);
      final (l1, r1, _) = _bracketEq(r, x0);
      final x1 = t ? x0 : x0 + pick<int>(r, const [-1, 1, 2]);
      final (l2, r2, _) = _decEq(r, x1);
      return (text: '두 방정식 $l1 = ${m1Wa(r1)} $l2 = $r2의 해는 같다.', truth: t, why: '두 해는 각각 x = ${mn(x0)}, x = ${mn(x1)}이라 ${t ? '같아요' : '달라요'}.');
    },
    (t) {
      final k = rnd(r, 2, 5), p = _nz(r, -6, 6), d = _nz(r, -4, 4);
      return (text: '방정식 $k(${lin(1, p)}) = ${lin(k, k * p + (t ? d : 0))}의 해는 없다.', truth: t,
          why: t ? '정리하면 0 × x = ${mn(d)} 꼴이라 해가 없어요.' : '정리하면 0 × x = 0 꼴이라 해가 무수히 많아요.');
    },
    (t) {
      final x0 = t ? rnd(r, 1, 9) : pick<int>(r, [rnd(r, -6, 0), rnd(r, -6, -1)]);
      final (l, rr, _) = _bracketEq(r, x0);
      return (text: '방정식 $l = $rr의 해는 자연수이다.', truth: t, why: '풀면 x = ${mn(x0)}이라 자연수${t ? '예요' : '가 아니에요'}.');
    },
  ];
  return m1Hap('일차방정식의 해에 대하여', m1HapStmts(r, makers), '〈보기〉의 방정식을 하나씩 풀어 해를 적어 두고 비교해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final a = rnd(r, 2, 6), c = a + rnd(r, 1, 3), n = rnd(r, 5, 30), b = rnd(r, 1, 12), d = (c - a) * n - b;
  if (d <= 0) return _lv3Compare(r);
  final good1 = '학생을 x명이라 하면 ${a}x + $b = ${c}x − $d이므로 x = $n이다. 따라서 답은 $n이다.';
  final good2 = '사탕을 y개라 하면 {y − $b/$a} = {y + $d/$c}이므로 y = ${a * n + b}이고, 학생은 ($a × $n + $b − $b) ÷ $a = $n명이다. 따라서 답은 $n이다.'
      .replaceFirst('($a × $n + $b − $b) ÷ $a', '(${a * n + b} − $b) ÷ $a');
  final badN = qn(d - b, c - a);
  if (!qisInt(badN) || badN.$1 <= 0 || badN.$1 == n) return _lv3Compare(r);
  final bad = '학생을 x명이라 하면 ${a}x + $b = ${c}x + $d이므로 x = ${qs(badN)}이다. 따라서 답은 ${qs(badN)}이다.'.replaceFirst('${c}x + $d이므로', '${c}x + $d이므로');
  final sound = rnd(r, 0, 2);
  return m1Compare('학생들에게 사탕을 나누어 주는데 한 명에게 $a개씩 주면 $b개가 남고, $c개씩 주면 $d개가 모자란다. 학생은 몇 명인가?', sound == 1 ? bad : good1, sound != 1,
      sound == 2 ? bad : good2, sound != 2, '$n',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 학생은 $n명이에요.' : '모자랄 때는 사탕이 「${c}x보다 $d개 적다」라서 ${c}x − $d로 써야 해요. 바른 답은 $n명이에요.',
          '「남는다」는 +, 「모자란다」는 −예요. 무엇을 x로 놓든 사탕 수가 같다는 식을 세워요.', '남으면 나눠 준 것보다 많으니 더하고, 모자라면 적으니 빼야 실제 개수가 돼요.'));
}

ElemAdvancedItem m1EquationLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Same(r),
      1 => _lv3Special(r),
      2 => _lv3Word(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Natural(Random r) {
  if (r.nextBool()) {
    final c = rnd(r, 1, 5), m = rnd(r, 1, 9);
    final big = pick(r, const [12, 18, 20, 24, 30, 36, 40, 48, 60, 72]);
    final nn = big - m;
    final ds = [for (var d = c + 1; d <= big; d++) if (big % d == 0) d - c];
    if (ds.isEmpty) return _lv4Natural(r);
    final askSum = r.nextBool();
    final v = askSum ? ds.fold(0, (s, e) => s + e) : ds.length;
    return m1Num('x에 대한 일차방정식 ax − $m = $nn − ${c == 1 ? '' : c}x의 해가 자연수가 되도록 하는 자연수 a의 ${m1Eun(askSum ? '값의 합' : '개수')}?', v,
        trig('이항하면 (a + $c)x = $big이라 x = {$big/a + $c}예요. ${m1Eun('a + $c')} $big의 약수 중 ${c + 1} 이상이어야 하니 a는 ${yo(ds.join(', '))}. ${askSum ? '합은 ${yo(v)}' : '모두 $v개예요'}.'
            .replaceFirst('$big이라', '$big${m1Bat(big) ? '이라' : '라'}'),
            '해가 자연수 ⇔ 분모가 분자의 약수예요. 분모의 범위를 먼저 따져요.', 'x = {(수)/(식)}이 자연수가 되려면 분모가 분자를 나누어떨어지게 하는 양수, 곧 분자의 약수여야 해요.'));
  }
  final p = rnd(r, 3, 7), q = rnd(r, 1, 12), lim = rnd(r, 10, 30);
  final as = [for (var a = 1; a <= lim; a++) if ((p * a + q) % (p - 1) == 0) a];
  if (as.isEmpty) return _lv4Natural(r);
  return m1Num('x에 대한 일차방정식 $p(x − a) = x + $q의 해가 자연수가 되도록 하는 $lim 이하의 자연수 a의 개수는?', as.length,
      trig('정리하면 ${p - 1}x = ${p}a + $q, x = {${p}a + $q/${p - 1}}예요. ${m1I('${p}a + $q')} ${p - 1}의 배수가 되는 a를 1부터 $lim까지 세면 ${as.length}개예요.'.replaceFirst('$lim까지', '$lim까지'),
          '분자가 분모의 배수가 되는 조건을 찾고, 규칙적으로 반복되는 간격을 이용해 세요.', '분수가 정수가 되려면 분자가 분모의 배수여야 하고, 배수는 일정한 간격으로 나타나서 규칙적으로 셀 수 있어요.'));
}

ElemAdvancedItem _lv4Wrong(Random r) {
  if (r.nextBool()) {
    final v = retry(() {
      final p = _nz(r, -5, 6), m = rnd(r, 2, 6), q = _nz(r, -3, 3), k = _nz(r, -9, 9), s = _nz(r, -6, 6);
      final a = p * s - m * q * s - k;
      final den = p - m * q;
      return (p, m, q, k, s, a, den, den != 0 && a != 0 && gcd(gcd(p.abs(), a.abs()), m) == 1);
    }, ((int, int, int, int, int, int, int, bool) v) => v.$8);
    final (p, m, q, k, s, a, den, _) = v;
    final ans = qn(a + m * k, den);
    return m1QAns(r, '상수 a에 대하여 x에 대한 일차방정식 {${lin(p, 0)} − a/$m} = ${m1Eul(lin(q, k))} 풀 때, 양변에 ${m1Eul(m)} 곱하면서 우변의 ${mn(k)}에는 곱하지 않아 해가 x = ${m1Ro(mn(s))} 나왔다. 이 방정식의 바른 해는?',
        ans, [qn(s), qneg(ans), qn(a - m * k, den), qadd(ans, qn(1))],
        trig('잘못 푼 식은 ${lin(p, 0)} − a = ${lin(m * q, k)}이고 x = ${m1Eul(mn(s))} 넣으면 a = ${yo(mn(a))}. 바르게 풀면 ${lin(p, -a)} = ${lin(m * q, m * k)}이라 x = ${yo(qs(ans))}.',
            '잘못 푼 식으로 상수를 먼저 구하고, 바른 식에 다시 넣어 풀어요.', '잘못 푼 식에서도 상수는 같은 값이라서, 잘못 나온 해를 그 식에 넣으면 상수를 먼저 구할 수 있어요.', '구한 값을 처음 식에 넣어 양변이 같아지는지 확인해요.'),
        forceChoice: true);
  }
  final v = retry(() {
    final a = _nz(r, -6, 6), c = _nz(r, -6, 6), d = _nz(r, -9, 9), s = _nz(r, -6, 6);
    final b = (a - c) * s + d;
    return (a, c, d, s, b, a != c && b != 0);
  }, ((int, int, int, int, int, bool) v) => v.$6);
  final (a, c, d, s, b, _) = v;
  final ans = qn(-d - b, a - c);
  return m1QAns(r, 'x에 대한 일차방정식 ${lin(a, 0)} + b = ${lin(c, -d)}에서 상수 b의 부호를 잘못 보고 풀었더니 해가 x = ${mn(s)}였다. 이 방정식의 바른 해는?'.replaceFirst('${mn(s)}였다', mn(s) + (m1Bat(mn(s)) ? '이었다' : '였다')),
      ans, [qn(s), qneg(ans), qn(-d + b, a - c), qadd(ans, qn(1))],
      trig('부호를 바꾼 식 ${lin(a, 0)} − b = ${lin(c, -d)}에 x = ${m1Eul(mn(s))} 넣으면 b = ${yo(mn(b))}. 바른 식 ${lin(a, b)} = ${lin(c, -d)}를 풀면 x = ${yo(qs(ans))}.'.replaceFirst('${lin(c, -d)}를', m1Eul(lin(c, -d))),
          '잘못 본 식으로 상수를 먼저 구하고, 바른 식에 다시 넣어 풀어요.', '잘못 본 부분만 다르고 나머지 상수는 같으니, 잘못 본 식에 그 해를 넣어 상수를 구한 뒤 바른 식을 다시 풀어요.', '구한 값을 처음 식에 넣어 양변이 같아지는지 확인해요.'),
      forceChoice: true);
}

ElemAdvancedItem _lv4Word(Random r) {
  switch (rnd(r, 0, 4)) {
    case 0:
      final v = rnd(r, 10, 30), len = rnd(r, 4, 30) * 10, t1 = rnd(r, 20, 60), t2 = retry(() => rnd(r, 20, 90), (int t) => t != t1);
      final l1 = v * t1 - len, l2 = v * t2 - len;
      if (l1 <= 0 || l2 <= 0) return _lv4Word(r);
      return m1Num('일정한 속력으로 달리는 기차가 길이 $l1 m인 다리를 완전히 지나는 데 $t1초, 길이 $l2 m인 터널을 완전히 지나는 데 $t2초가 걸렸다. 이 기차의 길이는 몇 m인가?', len,
          trig('기차의 길이를 x m라 하면 속력이 같으니 {$l1 + x/$t1} = {$l2 + x/$t2}예요. 풀면 x = ${yo(len)}.', '「완전히 지난다」는 (다리 길이 + 기차 길이)만큼 가는 거예요.', '기차의 맨 앞이 다리에 들어가서 맨 뒤가 빠져나올 때까지 맨 앞은 다리 길이와 기차 길이를 합한 만큼 움직여요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 1:
      final h = rnd(r, 1, 10);
      final line = r.nextBool();
      Q m;
      if (!line) {
        m = qn(60 * h, 11);
      } else {
        // 30h − 5.5m = ±180 → m = (60h ∓ 360)/11, 0 ≤ m < 60
        final c1 = qn(60 * h - 360, 11), c2 = qn(60 * h + 360, 11);
        m = (c1.$1 >= 0) ? c1 : c2;
        if (qcmp(m, qn(60)) >= 0) return _lv4Word(r);
      }
      return m1QAns(r, '$h시와 ${h + 1}시 사이에서 시침과 분침이 ${line ? '일직선을 이루며 반대 방향을 가리키는' : '겹치는'} 시각은 $h시 몇 분인가?', m, [qn(60 * h, 12), qn(30 * h, 11), qadd(m, qn(1))],
          trig('분침은 1분에 6°, 시침은 1분에 {1/2}°씩 돌아요. $h시 x분에 분침은 6x°, 시침은 (${30 * h} + {1/2}x)°라서 ${line ? '두 각의 차가 180°' : '두 각이 같다'}는 식을 풀면 x = ${yo(qs(m))}.',
              '시계 문제는 「12시 방향에서 잰 각」으로 두 바늘의 위치를 식으로 나타내요.', '분침은 60분에 360°라 1분에 6°, 시침은 12시간에 360°라 1분에 {1/2}°씩 움직여요. 같은 기준에서 잰 각이라 빼면 두 바늘 사이 각이에요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'),
          forceChoice: true);
    case 2:
      final small = 2 * rnd(r, 7, 40);
      final kk = small - 12;
      return m1Num('연속하는 네 짝수가 있다. 가장 작은 수의 3배는 가장 큰 수의 2배보다 $kk만큼 크다. 네 수 중 가장 큰 수는?', small + 6,
          trig('가장 작은 수를 x라 하면 네 수는 x, x + 2, x + 4, x + 6이에요. 3x = 2(x + 6) + $kk에서 x = $small이니 가장 큰 수는 ${yo(small + 6)}.', '연속하는 짝수 · 홀수는 2씩 차이 나요.', '연속하는 짝수나 홀수는 이웃한 두 수의 차가 2라서 가장 작은 수에 2씩 더해 나타내요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    case 3:
      final u = rnd(r, 4, 9) * 10, v = rnd(r, 4, 9) * 10, t = rnd(r, 5, 30);
      final same = r.nextBool() && u != v;
      final pr = same ? t * (u - v).abs() : t * (u + v);
      return m1Num('둘레의 길이가 $pr m인 호수의 둘레를 두 사람이 같은 지점에서 동시에 출발하여 ${same ? '같은' : '반대'} 방향으로 각각 분속 $u m, 분속 $v m로 걸을 때, 두 사람이 처음 만나는 것은 출발한 지 몇 분 후인가?', t,
          trig(same ? '같은 방향이면 빠른 사람이 한 바퀴 더 걸었을 때 만나요. ${max(u, v)}x − ${min(u, v)}x = ${m1Ro(pr)} x = ${yo(t)}.'.replaceFirst(m1Ro(pr), '$pr이니')
                  : '반대 방향이면 두 사람이 걸은 거리의 합이 한 바퀴예요. ${u}x + ${v}x = ${m1Ro(pr)} x = ${yo(t)}.'.replaceFirst(m1Ro(pr), '$pr이니'),
              '반대 방향은 거리의 합, 같은 방향은 거리의 차가 둘레와 같아요.', '반대 방향으로 돌면 두 사람이 함께 한 바퀴를 채울 때 만나고, 같은 방향이면 빠른 사람이 한 바퀴 더 돌 때 만나요.', '구한 값을 문제의 조건에 다시 넣어 두 양이 같아지는지, 자연수 같은 조건에 맞는지 확인해요.'));
    default:
      final d = pick(r, const [10, 20, 25, 40, 50]), x = pick(r, const [20, 25, 40, 50, 60, 80, 100]);
      final gNum = (100 + x) * (100 - d) - 100 * 100;
      if (gNum <= 0 || gNum % 100 != 0) return _lv4Word(r);
      final g = gNum ~/ 100;
      final cost = rnd(r, 2, 30) * 1000;
      return m1Num('원가가 $cost원인 물건에 원가의 x%만큼 이익을 붙여 정가를 정하고, 정가의 $d%를 할인하여 팔았더니 원가의 $g%만큼 이익이 생겼다. x의 값은?', x,
          trig('정가는 $cost(1 + {x/100})원, 판매 가격은 그 ${fr(100 - d, 100)}이에요. ${m1Eun('판매 가격')} $cost × ${fr(100 + g, 100)}과 같으니 1 + {x/100} = ${qs(qn(100 + g, 100 - d))}, x = ${yo(x)}.'
              .replaceFirst('${fr(100 + g, 100)}과', m1Wa(fr(100 + g, 100))),
              '원가를 문자로 두어도 양변에서 약분되니, 비율만으로 식을 세워요.', '원가를 a로 두면 모든 금액에 a가 곱해져서 양변을 a로 나누면 비율만 남아요.'));
  }
}

ElemAdvancedItem _lv4Hap(Random r) {
  final k = _nz(r, -5, 5), m = _nz(r, -5, 5);
  final lead = 'x에 대한 방정식 a(${lin(1, -k)}) = ${lin(m, 0)} + b에 대하여';
  final makers = <HapStmt Function(bool)>[
    (t) {
      final b = t ? -m * k : -m * k + _nz(r, -4, 4);
      return (text: 'a = ${mn(m)}, b = ${mn(b)}이면 해가 무수히 많다.', truth: t, why: 'a = ${mn(m)}이면 0 × x = ${mn(-m * k - b)} 꼴이라 해가 ${t ? '무수히 많아요' : '없어요'}.');
    },
    (t) {
      final b = t ? -m * k + _nz(r, -4, 4) : -m * k;
      return (text: 'a = ${mn(m)}, b = ${mn(b)}이면 해가 없다.', truth: t, why: 'a = ${mn(m)}이면 0 × x = ${mn(-m * k - b)} 꼴이라 해가 ${t ? '없어요' : '무수히 많아요'}.');
    },
    (t) {
      final a = retry(() => _nz(r, -5, 5), (int v) => v != m);
      final x0 = _nz(r, -5, 5);
      final b = a * (x0 - k) - m * x0;
      final say = t ? x0 : x0 + pick<int>(r, const [-2, -1, 1, 2]);
      return (text: 'a = ${mn(a)}, b = ${mn(b)}이면 해는 x = ${mn(say)}이다.', truth: t, why: '대입해 정리하면 ${lin(a - m, 0)} = ${mn(a * k + b)}이니 x = ${yo(mn(x0))}.');
    },
    (t) {
      final a = t ? retry(() => _nz(r, -5, 5), (int v) => v != m) : m;
      final b = _nz(r, -6, 6);
      final none = a == m;
      final nonzeroRhs = a * k + b != 0;
      if (none && !nonzeroRhs) {
        return (text: 'a = ${mn(a)}, b = ${mn(b)}이면 해가 오직 하나이다.', truth: false, why: 'a = ${mn(m)}이면 x의 계수가 0이라 해가 하나일 수 없어요.');
      }
      return (text: 'a = ${mn(a)}, b = ${mn(b)}이면 해가 오직 하나이다.', truth: t, why: t ? 'x의 계수 ${mn(a - m)}이 0이 아니라 해가 하나예요.'.replaceFirst('${mn(a - m)}이', m1I(mn(a - m))) : 'a = ${mn(m)}이면 x의 계수가 0이라 해가 하나일 수 없어요.');
    },
  ];
  return m1Hap(lead, m1HapStmts(r, makers), '정리해서 (a − □)x = (상수) 꼴로 만들고, x의 계수가 0인지부터 봐요.'.replaceFirst('□', mn(m)).replaceFirst('a − −', 'a + '));
}

ElemAdvancedItem _lv4Compare(Random r) {
  final v = rnd(r, 10, 30), len = rnd(r, 4, 30) * 10, t1 = rnd(r, 20, 60), t2 = t1 + rnd(r, 5, 40);
  final l1 = v * t1 - len, l2 = v * t2 - len;
  if (l1 <= 0) return _lv4Compare(r);
  final good1 = '기차의 길이를 x m라 하면 속력이 같으므로 {$l1 + x/$t1} = {$l2 + x/$t2}이고, 풀면 x = $len이다. 따라서 답은 $len이다.';
  final good2 = '터널이 다리보다 ${l2 - l1} m 길어서 ${t2 - t1}초 더 걸렸으므로 속력은 초속 $v m이다. 다리를 지날 때 $v × $t1 = ${v * t1}에서 다리 길이를 빼면 $len이다. 따라서 답은 $len이다.';
  final badV = qn(l1, t1);
  final badLen = qsub(qmul(badV, qn(t2)), qn(l2));
  if (qeq(badLen, qn(len))) return _lv4Compare(r);
  final bad = '속력은 다리 길이를 걸린 시간으로 나눈 초속 ${qs(badV)} m이므로 기차의 길이는 ${qs(badV)} × $t2 − $l2 = ${qs(badLen)}이다. 따라서 답은 ${qs(badLen)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('일정한 속력으로 달리는 기차가 길이 $l1 m인 다리를 완전히 지나는 데 $t1초, 길이 $l2 m인 터널을 완전히 지나는 데 $t2초가 걸렸다. 이 기차의 길이는 몇 m인가?',
      sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$len',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 기차의 길이는 ${len}m예요.' : '다리를 완전히 지나는 동안 기차는 (다리 + 기차) 길이만큼 가요. 다리 길이만으로 속력을 구하면 틀려요. 바른 답은 ${len}m예요.'.replaceAll('${len}m예요', '$len m예요'),
          '두 경우의 거리 차 ÷ 시간 차로 속력을 바로 구할 수도 있어요.', '시간이 늘어난 만큼 간 거리도 늘어나니 (거리의 차) ÷ (시간의 차)가 속력이에요.').replaceAll('${len}m예요', '$len m예요'));
}

ElemAdvancedItem m1EquationLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Natural(r),
      1 => _lv4Wrong(r),
      2 => _lv4Word(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1EquationLadder = ElemAdvancedLadder(
  unitId: 'm1-equation',
  treeId: '중1-일방-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '복잡한 일차방정식 · 해가 주어진 방정식 · 기본 활용',
      summary: '괄호 · 소수 · 분수가 있는 방정식을 풀고, 해를 대입해 상수를 구하고, 연속수 · 나이 · 과부족 · 거리 문제를 방정식으로 풀어요.',
      typeTitles: const ['복잡한 일차방정식', '해가 주어진 방정식', '기본 활용', '〈보기〉 등식과 방정식', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m1EquationLv2,
      guideSource: m1EquationGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '해가 같은 방정식 · 해가 없거나 무수히 많은 방정식 · 심화 활용',
      summary: '해가 같은 두 방정식에서 상수를 찾고, 해가 없거나 무수히 많을 조건을 따지고, 일 · 농도 · 원가 · 만남 문제를 풀어요.',
      typeTitles: const ['해가 같은 두 방정식', '해가 특수한 방정식', '심화 활용', '〈보기〉 해 판단', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m1EquationLv3,
      guideSource: m1EquationGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '해가 자연수인 조건 · 잘못 푼 방정식 · 최상위 활용',
      summary: '해가 자연수가 되는 상수를 세고, 잘못 푼 해에서 바른 해를 찾고, 기차 · 시계 · 호수 둘레 · 이익률 문제를 방정식으로 풀어요.',
      typeTitles: const ['해가 자연수인 조건', '잘못 푼 방정식', '최상위 활용', '〈보기〉 상수에 따른 해', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m1EquationLv4,
      guideSource: m1EquationGuideLv4,
    ),
  ],
);
