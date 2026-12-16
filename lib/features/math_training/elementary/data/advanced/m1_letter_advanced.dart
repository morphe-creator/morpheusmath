/// 중1 「문자와 식」(대단원 `m1-letter`, 저장 기준 `중1-문식-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 식의 값(음수 · 분수 대입), 괄호가 있는 일차식의 계산, 문자를 사용한 식 세우기, 〈보기〉(곱셈 · 나눗셈 기호 생략 · 동류항 · 차수), 풀이 비교(분배법칙).
/// - Lv 3 심화: 잘못 계산한 식에서 바른 식 찾기, 분수 꼴 일차식의 계산, 성냥개비 규칙, 〈보기〉(A, B 식의 계산), 풀이 비교.
/// - Lv 4 최상위: A, B를 대입한 식의 계산, 역수 · 비례 관계를 이용한 식의 값, 바둑돌 규칙, 〈보기〉(대입한 값), 풀이 비교.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_letter_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 0이 아닌 정수.
int _nz(Random r, int lo, int hi) => retry(() => rnd(r, lo, hi), (int v) => v != 0);

/// 이차 이하 다항식 [x²의 계수, x의 계수, 상수항].
typedef P3 = List<int>;

String _pt(P3 p) => poly([(p[0], 'x²'), (p[1], 'x'), (p[2], '')]);
P3 _padd(P3 a, P3 b, [int k = 1]) => [a[0] + k * b[0], a[1] + k * b[1], a[2] + k * b[2]];
P3 _pmul(P3 a, int k) => [k * a[0], k * a[1], k * a[2]];
bool _peq(P3 a, P3 b) => a[0] == b[0] && a[1] == b[1] && a[2] == b[2];
bool _pzero(P3 a) => a[0] == 0 && a[1] == 0 && a[2] == 0;
int _pval(P3 a, int x) => a[0] * x * x + a[1] * x + a[2];

/// 일차식 또는 이차식(항이 2개 이상).
P3 _rp(Random r, {bool quad = true}) => retry(
    () => [quad && r.nextBool() ? _nz(r, -4, 4) : 0, _nz(r, -7, 7), _nz(r, -9, 9)], (P3 p) => !_pzero(p));

/// 한 계수만 살짝 바꾼 식(거짓 문장용).
P3 _perturb(Random r, P3 p) => retry(() {
      final q = [...p];
      final k = rnd(r, 0, 2);
      if (k == 0 && q[0] == 0) return q;
      q[k] = r.nextBool() ? -q[k] : q[k] + pick(r, const [-2, -1, 1, 2]);
      return q;
    }, (P3 q) => !_peq(q, p) && !_pzero(q));

/// 정수 답: 0 이상이면 단답, 음수면 5지선다.
ElemAdvancedItem _intAns(Random r, String prompt, int v, List<int> wrong, String expl) =>
    v >= 0 ? m1Num(prompt, v, expl) : m1IntChoice(r, prompt, v, wrong, expl);

/// 식 5지선다: 정답 식과 값이 다른 오답 식을 고른다.
ElemAdvancedItem _polyChoice(Random r, String prompt, P3 ans, List<P3> wrong, String expl) {
  final ws = <P3>[];
  for (final w in [...wrong, _padd(ans, [0, 0, 1]), _padd(ans, [0, 1, 0]), _padd(ans, [0, 0, -2]), _pmul(ans, -1)]) {
    if (_pzero(w) || _peq(w, ans) || ws.any((v) => _peq(v, w))) continue;
    ws.add(w);
  }
  return m1Choice(r, prompt, _pt(ans), ws.map(_pt), expl);
}

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Value(Random r) {
  switch (rnd(r, 0, 2)) {
    case 0:
      final x = _nz(r, -5, 5), y = _nz(r, -5, 5);
      final forms = [
        [('x²', x * x), ('xy', x * y), ('y²', y * y)],
        [('x²', x * x), ('xy', x * y), ('y', y)],
        [('x', x), ('xy', x * y), ('y²', y * y)],
        [('x²', x * x), ('y²', y * y), ('x', x)],
      ];
      final f = pick(r, forms);
      final c = [_nz(r, -4, 4), _nz(r, -4, 4), _nz(r, -4, 4)];
      final expr = poly([for (var k = 0; k < 3; k++) (c[k], f[k].$1)]);
      final v = c[0] * f[0].$2 + c[1] * f[1].$2 + c[2] * f[2].$2;
      final flip = (f[0].$1 == 'x²' ? -c[0] * x * x : c[0] * f[0].$2) + c[1] * f[1].$2 + c[2] * f[2].$2;
      final vals = [for (var k = 0; k < 3; k++) '${f[k].$1} = ${mn(f[k].$2)}'].join(', ');
      final sum = [for (var k = 0; k < 3; k++) '${pn(c[k])} × ${pn(f[k].$2)}'].join(' + ');
      return m1QAns(r, 'x = ${mn(x)}, y = ${mn(y)}일 때, $expr의 값은?', qn(v), [qn(-v), qn(flip), qn(v + 2), qn(v - 2)],
          trig('먼저 ${yo(vals)}. 그래서 $sum = ${yo(mn(v))}.',
              '음수를 대입할 때는 괄호를 씌워요. (−2)² = 4지만 −2² = −4예요.', 'x²은 x를 통째로 두 번 곱한다는 뜻이라 음수를 넣을 때 괄호가 있어야 부호까지 함께 곱해져요.'));
    case 1:
      final d = pick(r, const [2, 3]);
      final p = retry(() => _nz(r, -5, 5), (int v) => gcd(v.abs(), d) == 1);
      final k1 = _nz(r, -3, 3), k2 = _nz(r, -4, 4), cst = _nz(r, -6, 6);
      final a = k1 * d * d, b = k2 * d;
      final v = k1 * p * p + k2 * p + cst;
      final expr = poly([(a, 'x²'), (b, 'x'), (cst, '')]);
      return m1QAns(r, 'x = ${fr(p, d)}일 때, $expr의 값은?', qn(v), [qn(-v), qn(-k1 * p * p + k2 * p + cst), qn(v + 1), qn(v - 1)],
          trig('x² = ${fr(p * p, d * d)}이니 ${mn(a)} × ${fr(p * p, d * d)} = ${mn(k1 * p * p)}, ${mn(b)} × ${qp(qn(p, d))} = ${yo(mn(k2 * p))}. 더하면 ${mn(k1 * p * p)} + ${pn(k2 * p)} + ${pn(cst)} = ${yo(mn(v))}.',
              '분수를 대입할 때는 분모가 약분되도록 계수와 먼저 곱해요.', '계수와 분모를 먼저 약분하면 큰 수를 곱하지 않아도 되고, 결과는 같아요.'));
    default:
      final a = _nz(r, -5, 5), b = _nz(r, -5, 5);
      final c1 = _nz(r, -3, 3), c2 = _nz(r, -3, 3), e = _nz(r, -3, 3);
      final sq = r.nextBool();
      final numT = sq ? poly([(1, 'a²'), (c2, 'b')]) : poly([(c1, 'a'), (c2, 'b')]);
      final numV = sq ? a * a + c2 * b : c1 * a + c2 * b;
      final denV = a + e * b;
      if (denV == 0 || numV == 0) return _lv2Value(r);
      final den = poly([(1, 'a'), (e, 'b')]);
      final v = qn(numV, denV);
      return m1QAns(r, 'a = ${mn(a)}, b = ${mn(b)}일 때, {$numT/$den}의 값은?', v, [qneg(v), qn(denV, numV), qadd(v, qn(1))],
          trig('분자 $numT = ${mn(numV)}, 분모 $den = ${mn(denV)}이니 값은 ${yo(fr(numV, denV))}.',
              '분수 꼴의 식은 분자와 분모를 따로 계산한 다음 나눠요.', '분수 꼴의 식은 (분자) ÷ (분모)라서 분자와 분모를 각각 계산한 뒤 나눠도 값이 같아요.'));
  }
}

ElemAdvancedItem _lv2Simplify(Random r) {
  final a1 = _nz(r, -5, 5), b1 = _nz(r, -7, 7), a2 = _nz(r, -5, 5), b2 = _nz(r, -7, 7);
  final m = rnd(r, 1, 5);
  final plus = r.nextBool();
  final div = r.nextInt(3) == 0;
  final k = div ? pick(r, const [-4, -3, -2, 2, 3, 4]) : rnd(r, 2, 5);
  final part1 = div ? '(${lin(k * a1, k * b1)}) ÷ ${pn(k)}' : '$k(${lin(a1, b1)})';
  final part2 = '${plus ? '+' : '−'} ${m == 1 ? '' : '$m'}(${lin(a2, b2)})';
  final expr = '$part1 $part2';
  final s = plus ? m : -m;
  final f1 = div ? 1 : k;
  final p = f1 * a1 + s * a2, q = f1 * b1 + s * b2;
  final asks = [('a + b', p + q), ('a − b', p - q), ('ab', p * q)];
  final (ask, v) = pick(r, asks);
  final first = div ? '$part1 = ${lin(a1, b1)}' : '$part1 = ${lin(k * a1, k * b1)}';
  return _intAns(r, '${m1Eul(expr)} 간단히 한 식이 ax + b일 때, $ask의 값은?', v, [p - q, p + q, -v, q - p],
      trig('$first, ${plus ? '' : '−'}${m == 1 ? '' : '$m'}(${lin(a2, b2)}) = ${yo(lin(s * a2, s * b2))}. 동류항끼리 모으면 ${lin(p, q)}이니 a = ${mn(p)}, b = ${mn(q)}, $ask = ${yo(mn(v))}.',
          '괄호 앞의 수(부호까지)를 괄호 안 모든 항에 곱하고, 나눗셈은 역수의 곱셈으로 바꿔요.', '분배법칙 a(b + c) = ab + ac에서 a의 부호까지 곱해야 하고, 나누기는 역수를 곱하는 것과 같아요.'));
}

ElemAdvancedItem _lv2Model(Random r) {
  switch (rnd(r, 0, 5)) {
    case 0:
      final p = rnd(r, 2, 15) * 100, q = retry(() => rnd(r, 2, 15) * 100, (int v) => v != p);
      return m1Choice(r, '한 개에 $p원인 사과 x개와 한 개에 $q원인 배 y개를 샀을 때, 내야 하는 금액(원)을 문자를 사용한 식으로 나타낸 것은?',
          poly([(p, 'x'), (q, 'y')]), [poly([(q, 'x'), (p, 'y')]), '${p + q}xy', '${p * q}xy', poly([(p, 'x'), (-q, 'y')]), poly([(p + q, 'x'), (p + q, 'y')])],
          trig('(한 개의 값) × (개수)를 더해요. 사과는 ${p}x원, 배는 ${q}y원이에요.', '「한 개의 값 × 개수」처럼 말로 식을 먼저 세운 뒤 문자를 넣어요.', '문자는 「모르는 수 자리」라서 숫자로 하던 식에서 그 자리만 문자로 바꾸면 식이 돼요.'));
    case 1:
      final big = pick(r, const [1000, 2000, 5000, 10000]), k = rnd(r, 2, 9);
      return m1Choice(r, '$big원을 내고 한 개에 x원인 과자 $k개를 샀을 때, 거스름돈(원)을 문자를 사용한 식으로 나타낸 것은?', '$big − ${k}x',
          ['${k}x − $big', '$big − x', '${big - k}x', '$big + ${k}x', '${big}x − $k'],
          trig('과자값은 ${k}x원이니 거스름돈은 ($big − ${k}x)원이에요.', '거스름돈 = 낸 돈 − 물건값이에요.', '낸 돈에서 물건값을 빼고 남는 돈이 거스름돈이에요.'));
    case 2:
      final pc = pick(r, const [10, 15, 20, 25, 30, 35, 40, 45, 60]);
      return m1Choice(r, '정가가 x원인 물건을 정가의 $pc% 할인하여 팔 때, 판매 가격(원)을 문자를 사용한 식으로 나타낸 것은?', linFr(100 - pc, 100, 0, 1),
          [linFr(pc, 100, 0, 1), 'x − $pc', '${100 - pc}x', linFr(100 + pc, 100, 0, 1), linFr(100, 100 - pc, 0, 1)],
          trig('$pc% 할인하면 정가의 ${100 - pc}%만 내니 x × ${fr(100 - pc, 100)} = ${linFr(100 - pc, 100, 0, 1)}(원)이에요.',
              'a% 할인한 가격은 정가 × (1 − {a/100})이에요.', 'a% 할인하면 정가의 a%가 빠지고 (100 − a)%가 남으니 정가 × (1 − {a/100})이에요.'));
    case 3:
      final dist = pick(r, const [6, 8, 10, 12, 15, 18, 20, 24, 30, 36, 40, 45]);
      return m1Choice(r, '$dist km 떨어진 곳까지 시속 x km로 갈 때, 걸리는 시간(시간)을 문자를 사용한 식으로 나타낸 것은?', '{$dist/x}',
          ['${dist}x', '{x/$dist}', '$dist − x', '$dist + x', '{${dist * 2}/x}'],
          trig('시간 = 거리 ÷ 속력이니 $dist ÷ x = {$dist/x}(시간)이에요.', '거리 · 속력 · 시간은 「거리 = 속력 × 시간」 하나만 외우고 나머지는 변형해요.', '거리 = 속력 × 시간에서 양변을 속력으로 나누면 시간, 시간으로 나누면 속력이 나와요.'));
    case 4:
      final k = rnd(r, 2, 9);
      final longer = r.nextBool();
      return m1Choice(r, '가로의 길이가 x cm이고 세로의 길이가 가로의 길이보다 $k cm ${longer ? '긴' : '짧은'} 직사각형의 둘레의 길이(cm)를 문자를 사용한 식으로 나타낸 것은?',
          lin(4, longer ? 2 * k : -2 * k), [lin(2, longer ? k : -k), lin(4, longer ? k : -k), lin(2, longer ? 2 * k : -2 * k), lin(4, longer ? -2 * k : 2 * k), lin(4, longer ? 4 * k : -4 * k)],
          trig('세로는 (x ${longer ? '+' : '−'} $k) cm이니 둘레는 2 × (x + x ${longer ? '+' : '−'} $k) = ${lin(4, longer ? 2 * k : -2 * k)}(cm)이에요.',
              '직사각형의 둘레는 2 × (가로 + 세로)예요.', '직사각형은 가로와 세로가 두 개씩이라 둘레는 2 × (가로 + 세로)예요.'));
    default:
      final pc = pick(r, const [3, 4, 5, 6, 8, 12, 15, 20, 25]);
      return m1Choice(r, '농도가 $pc%인 소금물 x g에 들어 있는 소금의 양(g)을 문자를 사용한 식으로 나타낸 것은?', linFr(pc, 100, 0, 1),
          ['${pc}x', linFr(100, pc, 0, 1), linFr(100 - pc, 100, 0, 1), lin(1, pc), '${pc * 100}x'],
          trig('소금의 양 = 소금물의 양 × ${fr(pc, 100)}이니 ${linFr(pc, 100, 0, 1)}(g)이에요.', '농도 a%는 「100 g 중 a g」이라는 뜻이에요.', '농도는 소금물 100 g에 든 소금의 양이라서 소금의 양 = 소금물의 양 × {(농도)/100}이에요.'));
  }
}

HapStmt _stDiv(Random r, bool t) {
  final k = rnd(r, 2, 9);
  if (r.nextBool()) {
    return (text: 'x ÷ $k × y = ${t ? '{xy/$k}' : '{x/${k}y}'}이다.', truth: t, why: 'x ÷ $k × y = x × {1/$k} × y = {xy/$k}이에요.');
  }
  return (text: 'x ÷ $k ÷ y = ${t ? '{x/${k}y}' : '{xy/$k}'}이다.', truth: t, why: 'x ÷ $k ÷ y = x × {1/$k} × {1/y} = {x/${k}y}이에요.');
}

HapStmt _stBracket(Random r, bool t) {
  final k = rnd(r, 2, 6), a = _nz(r, -5, 5), b = _nz(r, -7, 7);
  final right = lin(-k * a, -k * b), wrong = lin(-k * a, k * b);
  return (text: '−$k(${lin(a, b)}) = ${t ? right : wrong}이다.', truth: t, why: '괄호 안 모든 항에 −$k를 곱하면 ${yo(right)}.');
}

HapStmt _stLike(Random r, bool t) {
  final c = _nz(r, -6, 6), d = retry(() => _nz(r, -6, 6), (int v) => v != c), k = rnd(r, 2, 7);
  final trues = [(term(c, 'xy'), term(d, 'yx')), (term(c, 'x²'), term(d, 'x²')), (term(c, 'x'), '{x/$k}'), (term(c, 'a'), term(d, 'a'))];
  final falses = [(term(c, 'x²'), term(d, 'x')), (term(c, 'xy'), term(d, 'x')), (term(c, 'x'), term(d, 'y')), (term(c, 'a²'), term(d, 'a')), (term(c, 'x'), '{$k/x}')];
  final (u, v) = t ? pick(r, trues) : pick(r, falses);
  return (text: '${m1Wa(u)} ${m1Eun(v)} 동류항이다.', truth: t, why: t ? '문자와 차수가 각각 같아서 동류항이에요.' : (v.contains('{') ? '분모에 문자가 있는 식은 다항식의 항이 아니라서 동류항이 아니에요.' : '문자나 차수가 달라서 동류항이 아니에요.'));
}

HapStmt _stDegree(Random r, bool t) {
  final quad = r.nextBool();
  final p = quad ? [_nz(r, -5, 5), _nz(r, -7, 7), _nz(r, -9, 9)] : [0, _nz(r, -7, 7), _nz(r, -9, 9)];
  final deg = quad ? 2 : 1;
  final say = t ? deg : (quad ? pick(r, const [1, 3]) : 2);
  return (text: '다항식 ${_pt(p)}의 차수는 $say이다.', truth: t, why: '차수가 가장 큰 항의 차수가 다항식의 차수라서 ${yo(deg)}.');
}

HapStmt _stLinear(Random r, bool t) {
  final k = rnd(r, 2, 7), m = rnd(r, 1, 9);
  final op = r.nextBool() ? '+' : '−';
  if (t) {
    final e = r.nextBool() ? '{x/$k} $op $m' : '${m}x² + ${k}x − ${m}x²';
    return (text: '${m1Eun(e)} 일차식이다.', truth: true, why: '정리하면 차수가 1인 다항식이라 일차식이에요.');
  }
  final e = r.nextBool() ? '{$k/x} $op $m' : '$k(x $op $m) − ${k}x';
  return (text: '${m1Eun(e)} 일차식이다.', truth: false, why: e.startsWith('{') ? '분모에 문자가 있으면 다항식이 아니라서 일차식이 아니에요.' : '정리하면 x가 없어지고 상수만 남아서 일차식이 아니에요.');
}

ElemAdvancedItem _lv2Hap(Random r) => m1Hap(
      '문자를 사용한 식에 대하여',
      m1HapStmts(r, [(t) => _stDiv(r, t), (t) => _stBracket(r, t), (t) => _stLike(r, t), (t) => _stDegree(r, t), (t) => _stLinear(r, t)]),
      '한 줄씩 기호를 생략해 보거나 괄호를 풀어 정리한 뒤 판단해요.',
    );

ElemAdvancedItem _lv2Compare(Random r) {
  final k = rnd(r, 2, 5), m = rnd(r, 2, 5);
  final a1 = _nz(r, -5, 5), b1 = _nz(r, -7, 7), a2 = _nz(r, -5, 5), b2 = _nz(r, -7, 7);
  final p = k * a1 - m * a2, q = k * b1 - m * b2;
  if (p == 0 || q == 0) return _lv2Compare(r);
  final right = lin(p, q);
  final e1 = '$k(${lin(a1, b1)})', e2 = '$m(${lin(a2, b2)})';
  final good1 = '$e1 = ${lin(k * a1, k * b1)}, −$e2 = ${lin(-m * a2, -m * b2)}이므로 동류항끼리 모으면 $right이다. 따라서 답은 $right이다.';
  final good2 = 'x의 계수는 $k × ${pn(a1)} − $m × ${pn(a2)} = ${mn(p)}, 상수항은 $k × ${pn(b1)} − $m × ${pn(b2)} = ${mn(q)}이다. 따라서 답은 $right이다.';
  final badKind = r.nextBool();
  final bq = badKind ? k * b1 + m * b2 : b1 - m * b2;
  final bad = badKind
      ? '$e1 = ${lin(k * a1, k * b1)}, −$e2 = ${lin(-m * a2, m * b2)}이므로 동류항끼리 모으면 ${lin(p, bq)}이다. 따라서 답은 ${lin(p, bq)}이다.'
      : '$e1 = ${lin(k * a1, b1)}, −$e2 = ${lin(-m * a2, -m * b2)}이므로 동류항끼리 모으면 ${lin(p, bq)}이다. 따라서 답은 ${lin(p, bq)}이다.';
  if (bq == q) return _lv2Compare(r);
  final sound = rnd(r, 0, 2);
  final why = badKind ? '괄호 앞의 −${m1Eul(m)} 상수항에도 곱해야 하는데 부호를 놓쳤어요' : '괄호 앞의 ${m1Eul(k)} 상수항에도 곱해야 하는데 빠뜨렸어요';
  return m1Compare('$e1 − ${m1Eul(e2)} 간단히 하면?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, right,
      trig(sound == 0 ? '두 풀이 모두 분배법칙을 바르게 썼어요. 답은 ${yo(right)}.' : '$why. 바른 답은 ${yo(right)}.',
          '분배법칙은 괄호 앞의 수를 「부호까지」 괄호 안 「모든 항」에 곱하는 거예요.', '괄호 앞의 수는 괄호 안 모든 항에 각각 곱해지는 것이라 부호와 항 하나라도 빠지면 다른 식이 돼요.'));
}

ElemAdvancedItem m1LetterLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Value(r),
      1 => _lv2Simplify(r),
      2 => _lv2Model(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

/// (더할 식 P, 잘못 계산한 결과 R, 바른 결과 C, 어떤 다항식 X, 덧셈을 뺄셈으로 했는지)
(P3, P3, P3, P3, bool) _wrongSetup(Random r) => retry(() {
      final p = _rp(r), x = _rp(r);
      final addMistake = r.nextBool();
      final res = addMistake ? _padd(x, p, -1) : _padd(x, p);
      final c = addMistake ? _padd(x, p) : _padd(x, p, -1);
      return (p, res, c, x, addMistake);
    }, ((P3, P3, P3, P3, bool) s) => !_pzero(s.$2) && !_pzero(s.$3) && s.$1[1] != 0 && s.$1[2] != 0);

String _wrongQ((P3, P3, P3, P3, bool) s) =>
    '어떤 다항식에 ${m1Eul(_pt(s.$1))} ${s.$5 ? '더해야 할 것을 잘못하여 뺐더니' : '빼야 할 것을 잘못하여 더했더니'} ${m1I(_pt(s.$2))} 되었다. 바르게 계산한 식은?';

ElemAdvancedItem _lv3Wrong(Random r) {
  final s = _wrongSetup(r);
  final (p, res, c, x, add) = s;
  return _polyChoice(r, _wrongQ(s), c, [x, add ? _padd(res, p, -1) : _padd(res, p), _padd(res, p, add ? -2 : 2), _padd(c, [0, 0, -2 * p[2]])],
      trig(add
          ? '어떤 다항식을 M이라 하면 M − (${_pt(p)}) = ${_pt(res)}이니 M = ${yo(_pt(x))}. 바르게 더하면 ${_pt(x)} + (${_pt(p)}) = ${yo(_pt(c))}.'
          : '어떤 다항식을 M이라 하면 M + (${_pt(p)}) = ${_pt(res)}이니 M = ${yo(_pt(x))}. 바르게 빼면 ${_pt(x)} − (${_pt(p)}) = ${yo(_pt(c))}.',
          '잘못한 계산을 거꾸로 돌려 「어떤 다항식」을 먼저 구한 다음, 바르게 한 번 더 계산해요.', '덧셈과 뺄셈은 서로 반대 계산이라 잘못한 계산을 거꾸로 하면 어떤 다항식이 나오고, 그다음에 바르게 계산해요.'));
}

ElemAdvancedItem _lv3Frac(Random r) {
  final (m, n) = retry(() => (rnd(r, 2, 6), rnd(r, 2, 6)), ((int, int) v) => v.$1 != v.$2);
  final a1 = _nz(r, -5, 5), b1 = _nz(r, -7, 7), a2 = _nz(r, -5, 5), b2 = _nz(r, -7, 7);
  if (gcd(gcd(a1.abs(), b1.abs()), m) != 1 || gcd(gcd(a2.abs(), b2.abs()), n) != 1) return _lv3Frac(r);
  final plus = r.nextBool();
  final s = plus ? 1 : -1;
  final coef = qadd(qn(a1, m), qmul(qn(s), qn(a2, n))), cst = qadd(qn(b1, m), qmul(qn(s), qn(b2, n)));
  if (coef.$1 == 0 || cst.$1 == 0) return _lv3Frac(r);
  final expr = '{${lin(a1, b1)}/$m} ${plus ? '+' : '−'} {${lin(a2, b2)}/$n}';
  final asks = [('x의 계수와 상수항의 합', qadd(coef, cst)), ('x의 계수', coef), ('상수항', cst), ('x의 계수와 상수항의 곱', qmul(coef, cst))];
  final (ask, v) = pick(r, asks);
  final l = lcm(m, n), u = l ~/ m, w = l ~/ n;
  final nx = u * a1 + s * w * a2, nc = u * b1 + s * w * b2;
  final res = linFr(nx, l, nc, l);
  return m1QAns(r, '${m1Eul(expr)} 간단히 했을 때, ${m1Eun(ask)}?', v,
      [qneg(v), qsub(coef, cst), qadd(qn(a1 + s * a2, m * n), cst)],
      trig('분모 $m, $n의 최소공배수 ${m1Ro(l)} 통분하면 {${u == 1 ? '' : '$u'}(${lin(a1, b1)}) ${plus ? '+' : '−'} ${w == 1 ? '' : '$w'}(${lin(a2, b2)})/$l} = {${lin(nx, nc)}/$l}이니 ${yo(res)}. 그래서 ${m1Eun(ask)} ${yo(qs(v))}.',
          '분수 꼴의 일차식은 통분해서 분자끼리 계산하고, 분자의 각 항에 곱하는 수를 빠뜨리지 않아요.', '분모가 같아야 분자끼리 더하거나 뺄 수 있어서 통분하고, 분자에 곱하는 수는 분자 전체에 곱해야 해요.'));
}

const List<(String, int)> _shapes = [('정삼각형', 3), ('정사각형', 4), ('정오각형', 5), ('정육각형', 6)];

ElemAdvancedItem _lv3Pattern(Random r) {
  final v = rnd(r, 0, 6);
  if (v == 6) {
    final n = rnd(r, 8, 60);
    final ans = 5 * n + 2;
    return m1Num('성냥개비로 정사각형을 이어 붙여 2줄짜리 직사각형 모양을 만들려고 한다. 이웃한 정사각형은 한 변을 함께 쓴다. 한 줄에 정사각형이 $n개씩일 때 필요한 성냥개비의 개수는?', ans,
        trig('가로 막대는 3줄에 $n개씩 ${3 * n}개, 세로 막대는 ${n + 1}개씩 2줄에 ${2 * n + 2}개예요. 모두 ${yo(ans)}.', '가로 막대와 세로 막대를 따로 세면 겹치는 걸 걱정하지 않아도 돼요.', '가로와 세로 막대는 겹치지 않는 두 묶음이라 따로 세어 더하면 빠짐도 중복도 없어요.'));
  }
  final (name, s) = pick(r, _shapes);
  if (v <= 2) {
    final n = rnd(r, 8, 80);
    final ans = (s - 1) * n + 1;
    return m1Num('성냥개비로 $name을 한 줄로 이어 붙여 만들려고 한다. 이웃한 두 $name은 한 변을 함께 쓴다. $name $n개를 만드는 데 필요한 성냥개비의 개수는?', ans,
        trig('처음 하나에 $s개, 그다음부터는 하나 붙일 때마다 ${s - 1}개씩 더 필요해요. $s + ${s - 1} × ${n - 1} = ${yo(ans)}.',
            '규칙은 「처음 것 + 늘어나는 양 × (개수 − 1)」로 식을 세워요. 정리하면 ${s - 1}n + 1이에요.', '처음 모양에 같은 양이 계속 더해지니, n번째에는 늘어나는 양이 (n − 1)번 더해져요.'));
  }
  if (v <= 4) {
    final n = rnd(r, 8, 80);
    final total = (s - 1) * n + 1;
    return m1Num('성냥개비 $total개를 모두 사용하여 $name을 한 줄로 이어 붙여 만들었다. 이웃한 두 $name이 한 변을 함께 쓸 때, 만든 $name의 개수는?', n,
        trig('$name n개에는 성냥개비 (${s - 1}n + 1)개가 필요하니 ${s - 1}n + 1 = $total, n = ${yo(n)}.', '필요한 개수를 n에 대한 식으로 세운 다음 거꾸로 n을 구해요.', '규칙을 n에 대한 일차식으로 쓰면, 개수가 주어졌을 때 일차방정식으로 거꾸로 풀 수 있어요.'));
  }
  return m1Choice(r, '성냥개비로 $name을 한 줄로 이어 붙여 만들려고 한다. 이웃한 두 $name은 한 변을 함께 쓴다. $name n개를 만드는 데 필요한 성냥개비의 개수를 n에 대한 식으로 나타낸 것은?',
      '${s - 1}n + 1', ['${s}n', '${s}n + 1', '${s - 1}n', '${s}n − 1', '${s - 1}n + 2'],
      trig('처음 하나에 $s개, 하나 붙일 때마다 ${s - 1}개씩 늘어요. $s + ${s - 1}(n − 1) = ${s - 1}n + 1이에요.', 'n = 1, 2, 3을 넣어 보고 식이 맞는지 확인해요.', '식이 규칙을 제대로 나타내면 작은 n에서 실제로 센 개수와 같아야 해요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  final a = retry(() => [_nz(r, -4, 4), _nz(r, -6, 6), _nz(r, -8, 8)], (P3 p) => true);
  final b = retry(() => [rnd(r, -4, 4), _nz(r, -6, 6), _nz(r, -8, 8)], (P3 p) => !_peq(p, a) && p[0] != -a[0]);
  final k = rnd(r, 2, 4), x0 = _nz(r, -3, 3);
  HapStmt eqS(String lhs, P3 right, bool t) {
    final shown = t ? right : _perturb(r, right);
    return (text: '$lhs = ${_pt(shown)}이다.', truth: t, why: 'A, B를 대입해 정리하면 $lhs = ${yo(_pt(right))}.');
  }

  final makers = <HapStmt Function(bool)>[
    (t) => eqS('A + B', _padd(a, b), t),
    (t) => eqS('${k}A − B', _padd(_pmul(a, k), b, -1), t),
    (t) => eqS('A − (B − A)', _padd(_pmul(a, 2), b, -1), t),
    (t) {
      final c = a[1] - k * b[1];
      final int say = t ? c : c + pick(r, const [-2, -1, 1, 2]);
      return (text: 'A − ${k}B의 x의 계수는 ${mn(say)}이다.', truth: t, why: 'A − ${k}B의 x의 계수는 ${mn(a[1])} − $k × ${pn(b[1])} = ${yo(mn(c))}.');
    },
    (t) {
      final d = _padd(a, b, -1);
      final v = _pval(d, x0);
      final int say = t ? v : v + pick(r, const [-2, -1, 1, 2]);
      return (text: 'x = ${mn(x0)}일 때, A − B의 값은 ${mn(say)}이다.', truth: t, why: 'A − B = ${_pt(d)}에 x = ${m1Eul(mn(x0))} 넣으면 ${yo(mn(v))}.');
    },
  ];
  return m1Hap('A = ${_pt(a)}, B = ${_pt(b)}일 때,', m1HapStmts(r, makers), 'A, B로 된 식을 먼저 간단히 한 다음 대입하면 계산이 줄어요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final s = _wrongSetup(r);
  final (p, res, c, x, add) = s;
  final pt = _pt(p), rt = _pt(res), ct = _pt(c), xt = _pt(x);
  final good1 = add
      ? '어떤 다항식을 M이라 하면 M − ($pt) = $rt이므로 M = $rt + ($pt) = $xt이다. 바르게 더하면 $xt + ($pt) = $ct이다. 따라서 답은 $ct이다.'
      : '어떤 다항식을 M이라 하면 M + ($pt) = $rt이므로 M = $rt − ($pt) = $xt이다. 바르게 빼면 $xt − ($pt) = $ct이다. 따라서 답은 $ct이다.';
  final good2 = add
      ? '잘못 뺀 것을 되돌리고 한 번 더 더해야 하므로 $rt + 2($pt) = $ct이다. 따라서 답은 $ct이다.'
      : '잘못 더한 것을 되돌리고 한 번 더 빼야 하므로 $rt − 2($pt) = $ct이다. 따라서 답은 $ct이다.';
  final bad = add
      ? '잘못 뺐으니 결과에 한 번 더하면 바른 식이 되므로 $rt + ($pt) = $xt이다. 따라서 답은 $xt이다.'
      : '잘못 더했으니 결과에서 한 번 빼면 바른 식이 되므로 $rt − ($pt) = $xt이다. 따라서 답은 $xt이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare(_wrongQ(s), sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, ct,
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(ct)}.' : '한 번만 되돌리면 「어떤 다항식」 ${m1I(xt)} 나올 뿐이에요. 바른 답은 ${yo(ct)}.',
          '잘못한 계산 → 어떤 다항식 → 바른 계산, 두 단계를 꼭 거쳐요.', '어떤 다항식을 구하지 않고 바로 고치면 잘못한 계산의 흔적이 남아서 틀려요.'));
}

ElemAdvancedItem m1LetterLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Wrong(r),
      1 => _lv3Frac(r),
      2 => _lv3Pattern(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

/// (식 글, A의 계수, B의 계수, 잘못 푼 계수 후보)
(String, Q, Q, List<(Q, Q)>) _tmpl(Random r) {
  final p = rnd(r, 2, 5), q = rnd(r, 2, 4);
  switch (rnd(r, 0, 4)) {
    case 0:
      return ('${p}A − $q(B − A)', qn(p + q), qn(-q), [(qn(p - q), qn(-q)), (qn(p + q), qn(q)), (qn(p), qn(-q))]);
    case 1:
      return ('A − $q(A − ${p}B) + B', qn(1 - q), qn(p * q + 1), [(qn(1 + q), qn(p * q + 1)), (qn(1 - q), qn(1 - p * q)), (qn(1 - q), qn(p * q))]);
    case 2:
      return ('$p(A + B) − $q(A − B)', qn(p - q), qn(p + q), [(qn(p - q), qn(p - q)), (qn(p + q), qn(p - q)), (qn(p - q), qn(p))]);
    case 3:
      return ('${p}A − (A − ${q}B) − B', qn(p - 1), qn(q - 1), [(qn(p - 1), qn(-q - 1)), (qn(p + 1), qn(q - 1)), (qn(p - 1), qn(q + 1))]);
    default:
      final (m, n) = pick(r, const [(2, 3), (3, 2), (2, 5), (3, 4), (4, 3), (3, 5)]);
      return ('{A + B/$m} − {A − B/$n}', qsub(qn(1, m), qn(1, n)), qadd(qn(1, m), qn(1, n)),
          [(qadd(qn(1, m), qn(1, n)), qsub(qn(1, m), qn(1, n))), (qsub(qn(1, m), qn(1, n)), qsub(qn(1, m), qn(1, n))), (qn(0), qn(2, m + n))]);
  }
}

ElemAdvancedItem _lv4Nested(Random r) {
  final a1 = _nz(r, -5, 5), b1 = _nz(r, -7, 7), a2 = _nz(r, -5, 5), b2 = _nz(r, -7, 7);
  final (t, al, be, bads) = _tmpl(r);
  (Q, Q) res(Q x, Q y) => (qadd(qmul(x, qn(a1)), qmul(y, qn(a2))), qadd(qmul(x, qn(b1)), qmul(y, qn(b2))));
  String show((Q, Q) c) => linFr(c.$1.$1, c.$1.$2, c.$2.$1, c.$2.$2);
  final ans = res(al, be);
  if (ans.$1.$1 == 0 || ans.$2.$1 == 0) return _lv4Nested(r);
  final ws = <String>[for (final (x, y) in bads) show(res(x, y))];
  final ansT = show(ans);
  ws.addAll([show((qneg(ans.$1), ans.$2)), show((ans.$1, qneg(ans.$2))), show((qadd(ans.$1, qn(1)), ans.$2)), show((ans.$1, qadd(ans.$2, qn(2))))]);
  final abText = _abText(al, be);
  return m1Choice(r, 'A = ${lin(a1, b1)}, B = ${lin(a2, b2)}일 때, ${m1Eul(t)} x에 대한 식으로 간단히 하면?', ansT,
      [for (final w in ws) if (w != ansT && w != '0') w],
      trig('먼저 A, B에 대한 식으로 정리하면 ${yo(abText)}. 여기에 A, B를 넣으면 ${yo(ansT)}.',
          '긴 식은 바로 대입하지 말고 A, B에 대한 식으로 먼저 간단히 해요. 괄호 앞이 −이면 괄호 안 부호가 모두 바뀌어요.', 'A, B를 한 글자처럼 보고 먼저 정리하면 대입할 자리가 줄어 괄호와 부호 실수가 줄어요.'));
}

/// αA + βB 화면 글.
String _abText(Q al, Q be) {
  String co(Q c, String v) {
    final (n, d) = c;
    final body = d == 1 ? (n.abs() == 1 ? v : '${n.abs()}$v') : '{${n.abs()}/$d}$v';
    return body;
  }

  final parts = <String>[];
  if (al.$1 != 0) parts.add('${al.$1 < 0 ? '−' : ''}${co(al, 'A')}');
  if (be.$1 != 0) {
    final s = co(be, 'B');
    parts.add(parts.isEmpty ? '${be.$1 < 0 ? '−' : ''}$s' : '${be.$1 < 0 ? '− ' : '+ '}$s');
  }
  return parts.isEmpty ? '0' : parts.join(' ');
}

ElemAdvancedItem _lv4Value(Random r) {
  if (r.nextBool()) {
    final p = rnd(r, 2, 9), q = rnd(r, 2, 9);
    final s1 = r.nextBool() ? 1 : -1, s2 = r.nextBool() ? 1 : -1;
    final ca = _nz(r, -5, 5), cb = _nz(r, -5, 5);
    final plus = r.nextBool();
    final v = ca * s1 * p + (plus ? 1 : -1) * cb * s2 * q;
    final xs = '${s1 < 0 ? '−' : ''}{1/$p}', ys = '${s2 < 0 ? '−' : ''}{1/$q}';
    final ta = ca < 0 ? '−{${-ca}/x}' : '{$ca/x}';
    final tb = '{${cb.abs()}/y}';
    final sgnB = (plus ? 1 : -1) * (cb < 0 ? -1 : 1);
    final expr = '$ta ${sgnB > 0 ? '+' : '−'} $tb';
    return m1QAns(r, 'x = $xs, y = $ys일 때, $expr의 값은?', qn(v), [qn(-v), qn(ca * s1 * p - (plus ? 1 : -1) * cb * s2 * q), qn(v + p)],
        trig('{1/x} = ${mn(s1 * p)}, {1/y} = ${yo(mn(s2 * q))}. 그래서 ${mn(ca)} × ${pn(s1 * p)} ${sgnB > 0 ? '+' : '−'} ${cb.abs()} × ${pn(s2 * q)} = ${yo(mn(v))}.',
            '분수를 그대로 대입하지 말고, 역수 {1/x}의 값을 먼저 구해 곱셈으로 바꿔요.', '{a/x} = a × {1/x}이라서 역수만 알면 번분수 없이 곱셈으로 끝나요.'));
  }
  final (p, q) = retry(() => (rnd(r, 1, 6), rnd(r, 1, 6)), ((int, int) v) => v.$1 != v.$2 && gcd(v.$1, v.$2) == 1);
  final c1 = _nz(r, -5, 5), c2 = _nz(r, -5, 5), c3 = _nz(r, -4, 4), c4 = _nz(r, -4, 4);
  final nv = c1 * q + c2 * p, dv = c3 * q + c4 * p;
  if (nv == 0 || dv == 0) return _lv4Value(r);
  final num = poly([(c1, 'x'), (c2, 'y')]), den = poly([(c3, 'x'), (c4, 'y')]);
  final v = qn(nv, dv);
  final lhs = p == 1 ? 'x' : '${p}x', rhs = q == 1 ? 'y' : '${q}y';
  return m1QAns(r, '$lhs = $rhs이고 xy ≠ 0일 때, {$num/$den}의 값은?', v, [if (c3 * p + c4 * q != 0) qn(c1 * p + c2 * q, c3 * p + c4 * q), qneg(v), qadd(v, qn(1)), qsub(v, qn(1))],
      trig('$lhs = $rhs이니 x = ${term(q, 'k')}, y = ${term(p, 'k')}(k ≠ 0)처럼 놓을 수 있어요. 분자는 ${term(nv, 'k')}, 분모는 ${term(dv, 'k')}이니 값은 ${yo(qs(v))}.',
          '두 문자의 비가 정해지면 「x = ○k, y = △k」로 놓고 k를 약분해요.', '비가 정해지면 두 수는 같은 수 k의 몇 배로 나타낼 수 있고, 분수 식에 넣으면 k가 약분되어 사라져요.'));
}

ElemAdvancedItem _lv4Pattern(Random r) {
  final (name, s) = pick(r, _shapes);
  switch (rnd(r, 0, 3)) {
    case 0:
      final n = rnd(r, 5, 60);
      final ans = s * (n - 1);
      return m1Num('바둑돌을 꼭짓점에도 놓으면서 한 변에 $n개씩 같은 간격으로 놓아 $name 모양의 테두리를 만들 때, 필요한 바둑돌의 개수는?', ans,
          trig('한 변에 $n개씩 $s변이면 ${n * s}개지만 꼭짓점 $s개는 두 번 세었어요. ${n * s} − $s = ${yo(ans)}.', '꼭짓점은 두 변에 함께 속하니 한 번씩 빼요. 식으로는 $s(n − 1)이에요.', '변마다 n개씩 세면 꼭짓점은 두 변에서 한 번씩, 모두 두 번 세어지니 꼭짓점 수만큼 빼요.'));
    case 1:
      final n = rnd(r, 5, 60);
      final total = s * (n - 1);
      return m1Num('바둑돌 $total개를 모두 사용하여 꼭짓점에도 놓으면서 한 변에 같은 개수씩 놓아 $name 모양의 테두리를 만들었다. 한 변에 놓인 바둑돌의 개수는?', n,
          trig('한 변에 n개씩이면 모두 $s(n − 1)개예요. $s(n − 1) = $total이니 n − 1 = ${total ~/ s}, n = ${yo(n)}.',
              '테두리 개수를 n에 대한 식으로 세우고 거꾸로 풀어요.', '개수를 n에 대한 식으로 쓰면 개수가 주어졌을 때 n을 구하는 일차방정식이 돼요.'));
    case 2:
      final a = rnd(r, 1, 9), d = rnd(r, 2, 9), n = rnd(r, 10, 60);
      final ans = a + (n - 1) * d;
      return m1Num('첫 번째 그림에는 바둑돌이 $a개 있고, 다음 그림으로 갈 때마다 바둑돌이 $d개씩 늘어난다. $n번째 그림의 바둑돌의 개수는?', ans,
          trig('n번째 그림은 $a + $d(n − 1)개예요. n = ${m1Eul(n)} 넣으면 $a + $d × ${n - 1} = ${yo(ans)}.', '「첫 번째 + 늘어나는 양 × (n − 1)」로 식을 세워요.', '첫 번째 그림에 일정한 양이 (n − 1)번 더해지면 n번째 그림이 돼요.'));
    default:
      final a = rnd(r, 1, 9), d = rnd(r, 2, 9), lim = rnd(r, 80, 400);
      var n = 1;
      while (a + (n - 1) * d < lim) {
        n++;
      }
      return m1Num('첫 번째 그림에는 바둑돌이 $a개 있고, 다음 그림으로 갈 때마다 바둑돌이 $d개씩 늘어난다. 바둑돌이 처음으로 $lim개 이상이 되는 그림은 몇 번째인가?', n,
          trig('n번째 그림은 ${lin(d, a - d, 'n')}개예요. n = ${n - 1}이면 ${a + (n - 2) * d}개, n = $n이면 ${a + (n - 1) * d}개라서 답은 $n번째예요.',
              '식을 세운 뒤 경계 근처의 n을 넣어 「처음으로」 넘는 곳을 확인해요.', '개수는 n이 커질수록 늘어나니, 처음으로 넘는 n은 경계 바로 근처의 자연수를 넣어 확인해야 정확해요.'));
  }
}

ElemAdvancedItem _lv4Hap(Random r) {
  final makers = <HapStmt Function(bool)>[
    (t) {
      final nn = rnd(r, 10, 99);
      final v = nn.isEven ? 0 : -1;
      final say = t ? v : (v == 0 ? pick(r, const [-1, 1]) : pick(r, const [0, 1]));
      return (text: 'x = −1일 때, x + x² + x³ + … + x${sup(nn)}의 값은 ${mn(say)}이다.', truth: t, why: '두 항씩 묶으면 (−1) + 1 = 0이고, 항이 $nn개라서 ${nn.isEven ? '남는 항이 없어 0이에요' : '마지막 −1이 남아 −1이에요'}.');
    },
    (t) {
      final m = rnd(r, 10, 99), nn = retry(() => rnd(r, 10, 99), (int v) => v != m);
      final v = (m.isEven ? 1 : -1) - (nn.isEven ? 1 : -1);
      final int say = t ? v : v + pick(r, const [-2, 2]);
      return (text: 'x = −1일 때, x${sup(m)} − x${sup(nn)}의 값은 ${mn(say)}이다.', truth: t, why: '(−1)의 짝수 제곱은 1, 홀수 제곱은 −1이라 ${mn(m.isEven ? 1 : -1)} − ${pn(nn.isEven ? 1 : -1)} = ${yo(mn(v))}.');
    },
    (t) {
      final p = rnd(r, 2, 9);
      final v = p + p * p;
      final say = t ? v : pick(r, [p * p, 2 * p, v + 1, v - 1]);
      return (text: 'x = {1/$p}일 때, {1/x} + {1/x²}의 값은 $say이다.', truth: t, why: '{1/x} = $p, {1/x²} = ${p * p}이니 합은 ${yo(v)}.');
    },
    (t) {
      final a = _nz(r, -5, 5), b = retry(() => _nz(r, -5, 5), (int v) => v != a);
      final v = qn(a - b, a * b);
      final shown = t ? v : retry(() => pick(r, [qneg(v), qn(a + b, a * b), qn(b - a, a + b == 0 ? 1 : a + b)]), (Q w) => !qeq(w, v));
      return (text: 'a = ${mn(a)}, b = ${mn(b)}일 때, {a − b/ab}의 값은 ${qs(shown)}이다.', truth: t, why: '분자 a − b = ${mn(a - b)}, 분모 ab = ${mn(a * b)}이니 ${yo(qs(v))}.');
    },
    (t) {
      final k = rnd(r, 2, 6), m = rnd(r, 2, 6), a = _nz(r, -5, 5), b = _nz(r, -7, 7);
      final right = lin(k - a + m, -b);
      if (k - a + m == 0) {
        return (text: '${k}x − (${lin(a, b)}) = ${t ? lin(k - a, -b) : lin(k - a, b)}이다.', truth: t, why: '괄호를 풀면 ${yo(lin(k - a, -b))}.');
      }
      final wrong = lin(k - a + m, b);
      return (text: '${k}x − (${lin(a, b)}) + ${m}x = ${t ? right : wrong}이다.', truth: t, why: '괄호 앞이 −라서 괄호 안 부호가 모두 바뀌어요. 정리하면 ${yo(right)}.');
    },
  ];
  return m1Hap('문자에 수를 대입한 값과 식의 계산에 대하여', m1HapStmts(r, makers), '(−1)의 거듭제곱은 지수의 짝홀만 보고, 분수 대입은 역수부터 구해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final a1 = _nz(r, -5, 5), b1 = _nz(r, -7, 7), a2 = _nz(r, -5, 5), b2 = _nz(r, -7, 7);
  final p = rnd(r, 2, 5), q = retry(() => rnd(r, 2, 4), (int v) => v != p);
  if (a1 == a2 && b1 == b2) return _lv4Compare(r);
  final rc = (p + q) * a1 - q * a2, rk = (p + q) * b1 - q * b2;
  final bc = (p - q) * a1 - q * a2, bk = (p - q) * b1 - q * b2;
  final right = lin(rc, rk), wrongE = lin(bc, bk);
  if ((rc == 0 && rk == 0) || right == wrongE) return _lv4Compare(r);
  final at = lin(a1, b1), bt = lin(a2, b2);
  final ba = lin(a2 - a1, b2 - b1);
  final good1 = 'B − A = $ba이므로 ${p}A − $q(B − A) = $p($at) − $q($ba) = $right이다. 따라서 답은 $right이다.';
  final good2 = '먼저 괄호를 풀면 ${p}A − ${q}B + ${q}A = ${term(p + q, 'A')} − ${q}B이다. 여기에 대입하면 $right이다. 따라서 답은 $right이다.';
  final bad = '먼저 괄호를 풀면 ${p}A − ${q}B − ${q}A = ${poly([(p - q, 'A'), (-q, 'B')])}이다. 여기에 대입하면 $wrongE이다. 따라서 답은 $wrongE이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('A = $at, B = $bt일 때, ${p}A − $q(B − A)를 x에 대한 식으로 간단히 하면?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, right,
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(right)}.' : '−$q(B − A) = −${q}B + ${q}A인데 −${q}A로 잘못 풀었어요. 바른 답은 ${yo(right)}.',
          '괄호 앞이 −이면 괄호 안 모든 항의 부호가 바뀌어요.', '−(A − B)는 −1을 곱한 것이라 분배법칙에 따라 모든 항의 부호가 바뀌어요.'));
}

ElemAdvancedItem m1LetterLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Nested(r),
      1 => _lv4Value(r),
      2 => _lv4Pattern(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1LetterLadder = ElemAdvancedLadder(
  unitId: 'm1-letter',
  treeId: '중1-문식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '식의 값 · 괄호가 있는 일차식 · 문자를 사용한 식',
      summary: '음수 · 분수를 대입해 식의 값을 구하고, 분배법칙으로 괄호를 풀어 동류항을 정리하고, 상황을 문자를 사용한 식으로 나타내요.',
      typeTitles: const ['식의 값', '일차식의 계산', '문자를 사용한 식', '〈보기〉 판단', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m1LetterLv2,
      guideSource: m1LetterGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '잘못 계산한 식 · 분수 꼴 일차식 · 성냥개비 규칙',
      summary: '잘못 계산한 식에서 바른 식을 찾고, 분수 꼴 일차식을 통분해 계산하고, 도형을 이어 붙이는 규칙을 식으로 나타내요.',
      typeTitles: const ['잘못 계산한 식', '분수 꼴 일차식', '성냥개비 규칙', '〈보기〉 A, B의 계산', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m1LetterLv3,
      guideSource: m1LetterGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: 'A, B를 대입한 식 · 역수와 비를 이용한 식의 값 · 바둑돌 규칙',
      summary: 'A, B에 대한 식을 먼저 정리한 뒤 대입하고, 역수 · 비를 이용해 식의 값을 구하고, 테두리 · 늘어나는 규칙을 식으로 세워요.',
      typeTitles: const ['A, B를 대입한 식', '역수 · 비와 식의 값', '바둑돌 규칙', '〈보기〉 대입한 값', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m1LetterLv4,
      guideSource: m1LetterGuideLv4,
    ),
  ],
);
