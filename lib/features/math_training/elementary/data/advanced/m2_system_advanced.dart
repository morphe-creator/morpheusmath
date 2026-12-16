/// 중2 「연립일차방정식」(대단원 `m2-system`, 저장 기준 `중2-연립-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 연립방정식의 해, 해가 주어질 때 상수, 활용(다리 수 · 동전 · 나이), 〈보기〉(해와 해의 개수), 풀이 비교(가감법).
/// - Lv 3 심화: 해가 같은 두 연립방정식, 계수가 바뀐 연립방정식, 활용(속력 · 농도), 〈보기〉(해가 없거나 무수히 많음), 풀이 비교(농도의 비).
/// - Lv 4 최상위: 비례식이 있는 연립방정식, 자연수 해의 개수, 증가 · 감소 활용, 〈보기〉(여러 연립방정식), 풀이 비교(작년과 올해).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_system_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// ax + by = c 글.
String _eq(int a, int b, int c) => '${poly([(a, 'x'), (b, 'y')])} = ${mn(c)}';

ElemAdvancedItem _ans(Random r, String prompt, int v, String exp) => m1QAns(r, prompt, qn(v), [qn(v + 1), qn(v - 1), qn(-v), qn(v + 2)], exp);

/// 해가 (x0, y0)인 서로 다른 두 방정식(계수 정수, 행렬식 ≠ 0).
((int, int, int), (int, int, int)) _sys(Random r, int x0, int y0) => retry(() {
      final a = pick<int>(r, const [1, 2, 3, 4, 5]), b = pick<int>(r, const [-3, -2, -1, 1, 2, 3, 4]);
      final d = pick<int>(r, const [1, 2, 3, -1, -2]), e = pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3]);
      return ((a, b, a * x0 + b * y0), (d, e, d * x0 + e * y0));
    }, (((int, int, int), (int, int, int)) v) => v.$1.$1 * v.$2.$2 - v.$1.$2 * v.$2.$1 != 0);

String _sysText(((int, int, int), (int, int, int)) s) => '${_eq(s.$1.$1, s.$1.$2, s.$1.$3)}, ${_eq(s.$2.$1, s.$2.$2, s.$2.$3)}';

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Solve(Random r) {
  final x0 = rnd(r, -5, 6), y0 = rnd(r, -5, 6);
  final s = _sys(r, x0, y0);
  final (what, v) = pick(r, [('p + q', x0 + y0), ('p − q', x0 - y0), ('pq', x0 * y0)]);
  return _ans(r, '연립방정식 ${_sysText(s)}의 해를 x = p, y = q라 할 때, $what의 값은?', v,
      trig('한 문자를 소거해서 풀면 x = ${mn(x0)}, y = ${yo(mn(y0))}. 그래서 $what = ${yo(mn(v))}.', '계수를 맞춰 더하거나 빼서 한 문자를 없애요. 구한 해는 두 식에 모두 넣어 확인해요.', '두 등식을 더하거나 빼도 등식이 유지되니, 계수를 맞춰 한 문자를 없애면 미지수가 하나인 방정식이 돼요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv2Param(Random r) {
  final x0 = pick<int>(r, const [-3, -2, -1, 1, 2, 3, 4]), y0 = pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  final a = rnd(r, -4, 5), b = rnd(r, -4, 5);
  final p = pick<int>(r, const [1, 2, 3, -2]), q = pick<int>(r, const [1, 2, 3, -1]);
  final c1 = a * x0 + p * y0, c2 = q * x0 - b * y0;
  final e1 = 'ax ${p < 0 ? '−' : '+'} ${term(p.abs(), 'y')} = ${mn(c1)}';
  final e2 = '${term(q, 'x')} − by = ${mn(c2)}';
  return _ans(r, '연립방정식 $e1, $e2의 해가 x = ${mn(x0)}, y = ${mn(y0)}일 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
      trig('해를 두 식에 넣으면 ${term(x0, 'a')} ${p * y0 < 0 ? '−' : '+'} ${(p * y0).abs()} = ${mn(c1)}에서 a = ${mn(a)}, ${mn(q * x0)} ${y0 < 0 ? '+' : '−'} ${y0.abs() == 1 ? '' : y0.abs()}b = ${mn(c2)}에서 b = ${yo(mn(b))}. a + b = ${yo(mn(a + b))}.',
          '해가 주어지면 x, y에 그 값을 넣어 상수에 대한 방정식으로 바꿔요.', '해는 두 식을 모두 참으로 만드는 값이라 대입하면 상수에 대한 방정식이 생겨요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv2Word(Random r) {
  switch (r.nextInt(3)) {
    case 0:
      final c = rnd(r, 3, 20), t = rnd(r, 3, 20);
      return m1Num('닭과 토끼가 모두 ${c + t}마리 있고, 다리 수의 합은 ${2 * c + 4 * t}개이다. 토끼는 몇 마리인가?', t,
          trig('닭을 x마리, 토끼를 y마리라 하면 x + y = ${c + t}, 2x + 4y = ${yo(2 * c + 4 * t)}. 두 번째 식에서 첫 식의 2배를 빼면 2y = ${2 * t}, y = ${yo(t)}.', '「개수의 합」과 「다리(값)의 합」으로 두 식을 세워요.', '마리 수와 다리 수는 서로 다른 정보라서 각각 식을 세우면 미지수 두 개를 정할 수 있어요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
    case 1:
      final big = rnd(r, 2, 15), small = rnd(r, 2, 20);
      return m1Num('500원짜리 동전과 100원짜리 동전이 모두 ${big + small}개 있고, 금액의 합은 ${500 * big + 100 * small}원이다. 500원짜리 동전은 몇 개인가?', big,
          trig('500원짜리를 x개, 100원짜리를 y개라 하면 x + y = ${big + small}, 500x + 100y = ${yo(500 * big + 100 * small)}. 둘째 식을 100으로 나눈 5x + y = ${5 * big + small}에서 첫 식을 빼면 4x = ${4 * big}, x = ${yo(big)}.', '금액 식은 공약수로 나누어 간단히 해요.', '금액 식의 모든 항이 같은 수의 배수이면 양변을 그 수로 나눠도 등식이 같아서 계산이 쉬워져요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
    default:
      final son = rnd(r, 5, 15), k = rnd(r, 2, 10), m = rnd(r, 2, 3);
      final father = m * (son + k) - k;
      return m1Num('현재 아버지와 아들의 나이의 합은 ${father + son}살이다. $k년 후에 아버지의 나이가 아들의 나이의 $m배가 될 때, 현재 아들의 나이는?', son,
          trig('현재 아버지를 x살, 아들을 y살이라 하면 x + y = ${father + son}, x + $k = ${yo('$m(y + $k)')}. 두 식을 연립하면 y = ${yo(son)}.', 'n년 후에는 두 사람 모두 n살씩 더해요.', '시간이 지나면 모든 사람이 같은 만큼 나이를 먹으니 두 사람 모두에게 같은 수를 더해요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
  }
}

HapStmt _solStmt(Random r, bool t) {
  final x0 = rnd(r, -4, 5), y0 = rnd(r, -4, 5);
  final s = _sys(r, x0, y0);
  final (sx, sy) = t ? (x0, y0) : pick(r, [(y0, x0), (x0 + 1, y0), (x0, y0 - 1), (-x0, y0)]);
  if (!t && sx == x0 && sy == y0) return _solStmt(r, t);
  return (text: '연립방정식 ${_sysText(s)}의 해는 x = ${mn(sx)}, y = ${mn(sy)}이다.', truth: t, why: '해는 x = ${mn(x0)}, y = ${yo(mn(y0))}');
}

HapStmt _natStmt(Random r, bool t) {
  final a = rnd(r, 1, 5), b = rnd(r, 1, 5), c = rnd(r, 8, 30);
  var cnt = 0;
  for (var xx = 1; xx < c; xx++) {
    for (var yy = 1; yy < c; yy++) {
      if (a * xx + b * yy == c) cnt++;
    }
  }
  final shown = t ? cnt : cnt + pick<int>(r, cnt == 0 ? const [1, 2] : const [-1, 1]);
  return (text: 'x, y가 자연수일 때 일차방정식 ${_eq(a, b, c)}의 해는 $shown개이다.', truth: t, why: 'x에 1부터 차례로 넣어 보면 해는 $cnt개예요');
}

HapStmt _kindStmt(Random r, bool t) {
  final a = rnd(r, 1, 4), b = pick<int>(r, const [-3, -2, -1, 1, 2, 3]), c = rnd(r, -6, 6), k = rnd(r, 2, 3);
  final kind = r.nextInt(3); // 0 무수히 많다, 1 없다, 2 한 쌍
  final (int a2, int b2, int c2) = switch (kind) {
    0 => (a * k, b * k, c * k),
    1 => (a * k, b * k, c * k + pick<int>(r, const [1, 2, -1])),
    _ => (a * k + 1, b * k, c * k),
  };
  const words = ['해가 무수히 많다', '해가 없다', '해가 한 쌍뿐이다'];
  final claim = t ? kind : (kind + rnd(r, 1, 2)) % 3;
  const whys = ['해가 무수히 많아요', '해가 없어요', '해가 한 쌍뿐이에요'];
  return (text: '연립방정식 ${_eq(a, b, c)}, ${m1Eun(_eq(a2, b2, c2))} ${words[claim]}.', truth: t, why: '두 식의 계수를 비교하면 ${whys[kind]}');
}

ElemAdvancedItem _lv2Hap(Random r) => m1Hap('다음에 대하여', _uniq(r, [(t) => _solStmt(r, t), (t) => _natStmt(r, t), (t) => _kindStmt(r, t)]), '해는 두 식에 넣어 확인하고, 해의 개수는 계수의 비로 판단해요.');

ElemAdvancedItem _lv2Compare(Random r) {
  return retry(() {
    final x0 = rnd(r, -5, 6), y0 = rnd(r, -5, 6);
    final a = rnd(r, 3, 7), d = rnd(r, 1, a - 1), b = pick<int>(r, const [-3, -2, 2, 3, 4]);
    final c = a * x0 + b * y0, e = d * x0 + b * y0;
    final wrong = simp(c + e, a - d);
    if (qeq(wrong, qn(x0))) return null;
    final good1 = '두 식을 빼면 y가 소거되어 ${term(a - d, 'x')} = ${mn(c - e)}, x = ${mn(x0)}이다. 따라서 답은 ${mn(x0)}이다.';
    final good2 = '첫 식에서 ${term(b, 'y')} = ${mn(c)} − ${term(a, 'x')}를 둘째 식에 넣으면 ${term(d, 'x')} + (${mn(c)} − ${term(a, 'x')}) = ${mn(e)}, x = ${mn(x0)}이다. 따라서 답은 ${mn(x0)}이다.';
    final bad = '두 식을 빼면서 오른쪽은 더하여 ${term(a - d, 'x')} = ${mn(c + e)}, x = ${qs(wrong)}이다. 따라서 답은 ${qs(wrong)}이다.';
    final sound = rnd(r, 0, 2);
    return m1Compare('연립방정식 ${_eq(a, b, c)}, ${_eq(d, b, e)}의 해에서 x의 값은?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, mn(x0),
        trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(mn(x0))}.' : '식끼리 뺄 때는 양변을 모두 빼야 해요. 바른 답은 ${yo(mn(x0))}.', '가감법은 등식의 양변에 같은 계산을 하는 거예요.', '두 식을 더하거나 빼는 것은 양변에 같은 양을 더하거나 빼는 것이라 해가 바뀌지 않아요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem m2SystemLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Solve(r),
      1 => _lv2Param(r),
      2 => _lv2Word(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Same(Random r) {
  final x0 = pick<int>(r, const [-3, -2, -1, 1, 2, 3, 4]), y0 = pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  final s = _sys(r, x0, y0);
  final a = pick<int>(r, const [-3, -2, -1, 1, 2, 3, 4]), b = pick<int>(r, const [-3, -2, -1, 1, 2, 3]);
  final p = pick<int>(r, const [1, 2, 3]), q = pick<int>(r, const [1, 2, -1]);
  final ea = 'ax ${p < 0 ? '−' : '+'} ${term(p.abs(), 'y')} = ${mn(a * x0 + p * y0)}';
  final eb = '${term(q, 'x')} + by = ${mn(q * x0 + b * y0)}';
  final (e1, e2) = (_eq(s.$1.$1, s.$1.$2, s.$1.$3), _eq(s.$2.$1, s.$2.$2, s.$2.$3));
  return _ans(r, '두 연립방정식 「$ea, $e1」${m1Bat(e1) ? '과' : '와'} 「$e2, $eb」의 해가 서로 같을 때, 상수 a, b에 대하여 a + b의 값은?', a + b,
      trig('상수가 없는 두 식 $e1, ${m1Eul(e2)} 연립하면 x = ${mn(x0)}, y = ${yo(mn(y0))}. 이 해를 나머지 식에 넣으면 a = ${mn(a)}, b = ${yo(mn(b))}. 합은 ${yo(mn(a + b))}.',
          '해가 같으면 상수가 없는 식끼리 먼저 묶어 풀어요.', '두 연립방정식의 해가 같으면 네 식 모두 그 해를 가지니, 상수 없는 두 식만으로 해를 먼저 구할 수 있어요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv3Swap(Random r) {
  final (a, b) = retry(() => (rnd(r, -4, 5), rnd(r, -4, 5)), ((int, int) v) => v.$1 != v.$2 && v.$1 != 0 && v.$2 != 0);
  final (p, q) = retry(() => (rnd(r, -3, 4), rnd(r, -3, 4)), ((int, int) v) => v.$1.abs() != v.$2.abs() && v.$1 != 0 && v.$2 != 0);
  final c1 = a * p + b * q, c2 = b * p + a * q;
  final (what, v) = r.nextBool() ? ('a + b', a + b) : ('ab', a * b);
  return _ans(r, '연립방정식 ax + by = ${mn(c1)}, bx + ay = ${mn(c2)}의 해가 x = ${mn(p)}, y = ${mn(q)}일 때, 상수 a, b에 대하여 $what의 값은?', v,
      trig('해를 넣으면 ${mn(p)}a + ${pn(q)}b = ${mn(c1)}, ${mn(p)}b + ${pn(q)}a = ${yo(mn(c2))}. a, b에 대한 연립방정식으로 풀면 a = ${mn(a)}, b = ${yo(mn(b))}. $what = ${yo(mn(v))}.',
          '해를 넣으면 이번에는 a, b가 미지수인 연립방정식이 돼요. 두 식을 더하고 빼면 빨라요.', '해를 넣으면 x, y 자리가 수로 바뀌어 a, b에 대한 식 두 개가 생기고, 계수가 대칭이면 더하고 빼는 게 빨라요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv3Word(Random r) {
  if (r.nextBool()) {
    final v1 = rnd(r, 2, 5), v2 = rnd(r, v1 + 1, 8);
    final t1 = rnd(r, 1, 4), t2 = rnd(r, 1, 4);
    final x = v1 * t1, y = v2 * t2;
    return m1Num('${x + y} km 떨어진 곳까지 가는데 처음에는 시속 $v1 km로 걷다가 도중에 시속 $v2 km로 달렸더니 모두 ${t1 + t2}시간이 걸렸다. 걸어간 거리는 몇 km인가?', x,
        trig('걸은 거리를 x km, 달린 거리를 y km라 하면 x + y = ${x + y}, {x/$v1} + {y/$v2} = ${yo(t1 + t2)}. 연립하면 x = ${yo(x)}.', '거리 식과 시간 식(시간 = 거리 ÷ 속력)을 세워요.', '전체 거리는 각 구간 거리의 합, 전체 시간은 각 구간 시간의 합이고 시간 = 거리 ÷ 속력이라 두 식이 생겨요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
  }
  final (a, b, c) = pick(r, const [(4, 10, 6), (3, 8, 5), (5, 12, 8), (6, 15, 9), (2, 7, 4), (4, 9, 6), (5, 11, 7)]);
  final unit = rnd(r, 1, 6) * 10;
  final xa = (b - c) * unit, xb = (c - a) * unit;
  return m1Num('$a %의 소금물과 $b %의 소금물을 섞어서 $c %의 소금물 ${xa + xb} g을 만들었다. $a %의 소금물은 몇 g인가?', xa,
      trig('$a %를 x g, $b %를 y g이라 하면 x + y = ${xa + xb}, 소금 양에 100을 곱한 식은 ${a}x + ${b}y = ${yo(c * (xa + xb))}. 연립하면 x = ${yo(xa)}.', '전체 양 식과 소금 양 식을 세워요. 퍼센트는 양변에 100을 곱해 정리해요.', '섞어도 소금물의 양과 소금의 양은 각각 더해지니 그 두 가지로 식을 세워요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final a = rnd(r, 1, 3), b = pick<int>(r, const [-3, -2, -1, 1, 2, 3]), c = rnd(r, -6, 6), k = rnd(r, 2, 3);
  final p = a * k;
  HapStmt mk(bool t) {
    final kind = r.nextInt(3);
    final A = kind == 2 ? b * k + pick<int>(r, const [-1, 1, 2]) : b * k;
    final B = kind == 0 ? c * k : c * k + pick<int>(r, const [-2, -1, 1, 3]);
    const words = ['해가 무수히 많다', '해가 없다', '해가 한 쌍뿐이다'];
    final claim = t ? kind : (kind + rnd(r, 1, 2)) % 3;
    return (text: 'a = ${mn(A)}, b = ${mn(B)}이면 ${words[claim]}.', truth: t, why: kind == 2 ? 'y의 계수의 비가 x의 계수의 비와 달라 해는 한 쌍뿐이에요' : kind == 0 ? '두 식이 같은 식이 되어 해가 무수히 많아요' : '두 식의 왼쪽은 비례하지만 오른쪽이 맞지 않아 해가 없어요');
  }

  return m1Hap('연립방정식 ${_eq(a, b, c)}, ${p}x + ay = b에 대하여', _uniq(r, [mk, mk, mk]), '계수의 비가 모두 같으면 무수히 많고, 상수항만 다르면 해가 없어요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (a, b, c) = pick(r, const [(4, 10, 6), (3, 8, 5), (5, 12, 8), (6, 15, 9), (2, 7, 4), (4, 9, 6), (5, 11, 7)]);
  final unit = rnd(r, 1, 6) * 10;
  final xa = (b - c) * unit, xb = (c - a) * unit, tot = xa + xb;
  final badV = tot * (c - a) ~/ (b - a);
  if (badV == xa) return _lv3Compare(r);
  final good1 = 'x + y = $tot, ${a}x + ${b}y = ${m1Eul(c * tot)} 연립하면 x = $xa이다. 따라서 답은 $xa이다.';
  final good2 = '두 소금물의 양의 비는 농도 차의 거꾸로인 ($b − $c) : ($c − $a) = ${b - c} : ${c - a}이므로 $tot × ${b - c} ÷ ${b - a} = $xa이다. 따라서 답은 $xa이다.';
  final bad = '양의 비를 ($c − $a) : ($b − $c)로 놓아 $tot × ${c - a} ÷ ${b - a} = $badV이다. 따라서 답은 $badV이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('$a %의 소금물과 $b %의 소금물을 섞어서 $c %의 소금물 $tot g을 만들었다. $a %의 소금물은 몇 g인가?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$xa',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(xa)}.' : '목표 농도에서 먼 소금물일수록 적게 들어가요. 그래서 양의 비는 농도 차를 거꾸로 써요. 바른 답은 ${yo(xa)}.', '농도 차의 비를 거꾸로 하면 양의 비예요.', '평균 농도에서 각 소금물까지의 농도 차와 양은 서로 반비례해서, 차의 비를 거꾸로 하면 양의 비가 돼요.'));
}

ElemAdvancedItem m2SystemLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Same(r),
      1 => _lv3Swap(r),
      2 => _lv3Word(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Ratio(Random r) {
  final (m, nn) = retry(() => (rnd(r, 1, 5), rnd(r, 1, 6)), ((int, int) v) => v.$1 != v.$2 && gcd(v.$1, v.$2) == 1);
  final (p, q) = pick(r, const [(2, 3), (3, 2), (2, 5), (3, 4), (4, 3), (2, 2), (3, 3)]);
  final t = lcm(p ~/ gcd(m, p), q ~/ gcd(nn, q)) * rnd(r, 1, 2);
  final x0 = m * t, y0 = nn * t;
  final c = x0 ~/ p + y0 ~/ q;
  return m1Num('연립방정식 x : y = $m : $nn, {x/$p} + {y/$q} = $c의 해를 x = a, y = b라 할 때, a + b의 값은?', x0 + y0,
      trig('x : y = $m : ${m2Raseo(nn)} x = ${m}k, y = ${nn}k로 놓아요. 둘째 식에 넣으면 k = ${yo(t)}. 그래서 x = $x0, y = $y0이고 a + b = ${yo(x0 + y0)}.', '비례식은 「내항의 곱 = 외항의 곱」이나 x = mk, y = nk로 바꿔요.', '비가 m : n이면 x ÷ m = y ÷ n이라서 그 공통값을 k로 두면 미지수가 하나로 줄어요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv4Count(Random r) {
  final a = rnd(r, 1, 6), b = rnd(r, 1, 6), c = rnd(r, 15, 60);
  var cnt = 0;
  for (var xx = 1; xx < c; xx++) {
    if ((c - a * xx) > 0 && (c - a * xx) % b == 0) cnt++;
  }
  if (cnt == 0) return _lv4Count(r);
  return m1Num('x, y가 자연수일 때, 일차방정식 ${_eq(a, b, c)}의 해 (x, y)의 개수는?', cnt,
      trig('계수가 큰 쪽 문자에 1부터 차례로 넣으면서 다른 문자가 자연수가 되는 경우를 세면 $cnt개예요.', '자연수 해는 계수가 큰 문자부터 넣어 범위를 좁혀요.', '계수가 큰 문자는 조금만 커져도 합을 넘어서 가능한 값이 적어요. 그래서 그 문자부터 넣으면 빠르게 셀 수 있어요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
}

ElemAdvancedItem _lv4Percent(Random r) {
  return retry(() {
    final (p, q) = (pick<int>(r, const [5, 10, 20, 25]), pick<int>(r, const [4, 5, 10, 20]));
    final bx = rnd(r, 4, 40) * 20, by = rnd(r, 4, 40) * 20;
    final dlt = bx * p ~/ 100 - by * q ~/ 100;
    if (dlt == 0 || bx * p % 100 != 0 || by * q % 100 != 0) return null;
    final ans = bx + bx * p ~/ 100;
    return m1Num('작년 이 학교의 학생은 ${bx + by}명이었다. 올해는 작년보다 남학생이 $p % 늘고 여학생이 $q % 줄어서 전체 학생이 ${dlt.abs()}명 ${dlt > 0 ? '늘었다' : '줄었다'}. 올해 남학생은 몇 명인가?', ans,
        trig('작년 남학생을 x명, 여학생을 y명이라 하면 x + y = ${bx + by}, ${qs(simp(p, 100))}x − ${qs(simp(q, 100))}y = ${yo(mn(dlt))}. 연립하면 x = ${yo(bx)}. 올해는 $p % 늘어 $bx + ${bx * p ~/ 100} = $ans명이에요.',
            '증가 · 감소는 「작년」을 미지수로 두고, 답을 낼 때 올해로 바꿔요.', '증가율은 기준이 되는 작년 양에 대한 비율이라 작년을 미지수로 두어야 식이 깔끔해요.', '구한 해를 두 식에 모두 넣어 성립하는지 확인해요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem _lv4Hap(Random r) => m1Hap('다음에 대하여', _uniq(r, [(t) => _kindStmt(r, t), (t) => _natStmt(r, t), (t) => _solStmt(r, t), (t) => _kindStmt(r, t)]), '해의 개수, 자연수 해, 해의 확인을 각각 다른 방법으로 판단해요.');

ElemAdvancedItem _lv4Compare(Random r) {
  return retry(() {
    final (p, q) = (pick<int>(r, const [5, 10, 20, 25]), pick<int>(r, const [4, 5, 10, 20]));
    final bx = rnd(r, 4, 40) * 20, by = rnd(r, 4, 40) * 20;
    final dlt = bx * p ~/ 100 - by * q ~/ 100;
    if (dlt == 0 || bx * p % 100 != 0 || by * q % 100 != 0) return null;
    final ans = bx + bx * p ~/ 100;
    final good1 = '작년 남학생을 x명이라 하고 연립하면 x = $bx이므로 올해 남학생은 $bx × ${100 + p} ÷ 100 = $ans명이다. 따라서 답은 $ans이다.';
    final good2 = '올해 남학생을 X명이라 하면 작년은 X × 100 ÷ ${100 + p}명이고, 이것으로 식을 세우면 X = $ans이다. 따라서 답은 $ans이다.';
    final bad = '남학생을 x명이라 하고 연립하여 x = ${m1Eul(bx)} 얻었으므로 남학생은 $bx명이다. 따라서 답은 $bx이다.';
    final sound = rnd(r, 0, 2);
    return m1Compare('작년 이 학교의 학생은 ${bx + by}명이었다. 올해는 작년보다 남학생이 $p % 늘고 여학생이 $q % 줄어서 전체 학생이 ${dlt.abs()}명 ${dlt > 0 ? '늘었다' : '줄었다'}. 올해 남학생은 몇 명인가?',
        sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$ans',
        trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(ans)}.' : '연립해서 나온 x는 작년 남학생 수예요. 묻는 것은 올해라 $p %를 늘려야 해요. 바른 답은 ${yo(ans)}.', '미지수가 무엇을 뜻하는지 끝까지 기억해요.', '작년을 x로 두었다면 마지막에 올해 값으로 바꿔야 묻는 답이 돼요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem m2SystemLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Ratio(r),
      1 => _lv4Count(r),
      2 => _lv4Percent(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2SystemLadder = ElemAdvancedLadder(
  unitId: 'm2-system',
  treeId: '중2-연립-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '연립방정식의 해 · 해가 주어진 상수 · 개수와 나이 활용',
      summary: '가감법과 대입법으로 해를 구하고, 해에서 상수를 찾고, 다리 수 · 동전 · 나이 문제를 연립방정식으로 풀어요.',
      typeTitles: const ['연립방정식의 해', '해가 주어질 때 상수', '다리 수 · 동전 · 나이', '〈보기〉 해와 해의 개수', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2SystemLv2,
      guideSource: m2SystemGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '해가 같은 연립방정식 · 계수가 바뀐 식 · 속력과 농도',
      summary: '해가 같은 두 연립방정식에서 상수를 찾고, a, b가 미지수가 되는 식을 풀고, 속력 · 농도 문제를 다뤄요.',
      typeTitles: const ['해가 같은 두 연립방정식', '계수가 바뀐 연립방정식', '속력 · 농도', '〈보기〉 해가 없거나 무수히 많음', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2SystemLv3,
      guideSource: m2SystemGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '비례식 연립 · 자연수 해의 개수 · 증가와 감소',
      summary: '비례식과 분수 계수가 섞인 연립방정식, 자연수 해의 개수, 작년 대비 증가 · 감소 문제를 풀어요.',
      typeTitles: const ['비례식이 있는 연립방정식', '자연수 해의 개수', '증가 · 감소 활용', '〈보기〉 여러 연립방정식', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2SystemLv4,
      guideSource: m2SystemGuideLv4,
    ),
  ],
);
