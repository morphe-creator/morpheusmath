/// 중1 「정수와 유리수」(대단원 `m1-integer`, 저장 기준 `중1-정유-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 절댓값 조건으로 값 찾기, 두 수 사이의 정수 · 절댓값 범위, 거듭제곱이 섞인 사칙계산, 〈보기〉, 풀이 비교(−3²과 (−3)²).
/// - Lv 3 심화: 잘못 계산한 값에서 바른 값 찾기, 부호 조건으로 값 찾기, (−1)ⁿ의 합 · 1 − 2 + 3 − …, 〈보기〉(부호 판단), 풀이 비교.
/// - Lv 4 최상위: 세 수를 뽑아 만든 가장 큰 곱, 수직선 위의 가운데 점 · 거리, 약속한 연산, 〈보기〉(수의 대소), 풀이 비교.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_integer_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m1_integer_abs_intersection_gap.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

/// 0이 아닌 기약분수(정수 아님).
Q _rf(Random r, {int max = 9, bool signed = true}) => retry(() {
      final d = rnd(r, 2, max), n = rnd(r, 1, max + 3);
      final q = qn(signed && r.nextBool() ? -n : n, d);
      return q;
    }, (Q q) => !qisInt(q) && q.$2 <= 12);

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Abs(Random r) {
  final p = rnd(r, 2, 12), q = rnd(r, 2, 12);
  switch (rnd(r, 0, 3)) {
    case 0:
      return m1Num('두 정수 a, b에 대하여 |a| = $p, |b| = $q일 때, a + b의 값 중 가장 큰 값은?', p + q,
          trig('a = $p 또는 −$p, b = $q 또는 −${yo(q)}. 가장 크게 하려면 둘 다 양수로 골라 $p + $q = ${yo(p + q)}.',
              '절댓값이 주어지면 수는 「+, −」 두 개씩이에요. 합이 가장 크려면 둘 다 양수예요.', '절댓값은 0에서의 거리라서 같은 거리에 있는 수가 양쪽에 하나씩 있고, 합이 가장 크려면 양수끼리 더해야 해요.'));
    case 1:
      return m1IntChoice(r, '두 정수 a, b에 대하여 |a| = $p, |b| = $q이고 a < 0 < b일 때, a − b의 값은?', -p - q, [p + q, p - q, q - p, -p + q],
          trig('a < 0이니 a = −$p, b > 0이니 b = ${yo(q)}. a − b = −$p − $q = ${yo(mn(-p - q))}.', '부호 조건으로 「+, −」 중 하나를 골라 먼저 수를 정해요.', '절댓값만으로는 부호가 두 가지라서, 부호 조건으로 하나를 골라야 수가 정해져요.'));
    case 2:
      if (p == q) return _lv2Abs(r);
      return m1IntChoice(r, '두 정수 a, b에 대하여 |a| = $p, |b| = $q이고 a > 0 > b일 때, a + b의 값은?', p - q, [p + q, -p - q, q - p],
          trig('a = $p, b = −${yo(q)}. a + b = $p + (−$q) = ${yo(mn(p - q))}.', '부호가 다른 두 수의 합은 절댓값의 차에 절댓값이 큰 쪽 부호를 붙여요.', '부호가 다른 두 수를 더하면 서로 지워지고 남는 크기는 절댓값의 차, 남는 쪽은 절댓값이 큰 수예요.'));
    default:
      return m1Num('두 정수 a, b에 대하여 |a| = $p, |b| = $q일 때, a − b의 값 중 가장 큰 값과 가장 작은 값의 차는?', 2 * (p + q),
          trig('a − b가 가장 큰 것은 a = $p, b = −$q일 때 ${p + q}, 가장 작은 것은 a = −$p, b = $q일 때 −${yo(p + q)}. 차는 ${p + q} − (−${p + q}) = ${yo(2 * (p + q))}.',
              '가장 큰 값 · 가장 작은 값은 부호를 정반대로 골라 만들어요.', 'a − b가 가장 크려면 a는 크게, b는 작게 골라야 하니 부호를 서로 반대로 정해요.'));
  }
}

ElemAdvancedItem _lv2Between(Random r) {
  if (r.nextBool()) {
    final a = retry(() => _rf(r), (Q q) => q.$1 < 0), b = retry(() => _rf(r), (Q q) => q.$1 > 0);
    final lo = qceil(a), hi = qfloor(b);
    final c = hi - lo + 1;
    return m1Num('수직선 위에서 ${qs(a)}와 ${qs(b)} 사이에 있는 정수의 개수는?'.replaceFirst('${qs(a)}와', m1Wa(qs(a))), c,
        trig('${qs(a)}보다 큰 가장 작은 정수는 ${mn(lo)}, ${qs(b)}보다 작은 가장 큰 정수는 ${yo(hi)}. ${mn(lo)}부터 $hi까지 $c개예요.',
            '분수를 정수 부분으로 어림해 양 끝 정수를 먼저 찾아요(0도 정수예요).', '두 수 사이의 정수는 양 끝의 바로 안쪽 정수부터 세면 되고, 0도 정수라서 빠뜨리지 않아요.'));
  }
  final a = retry(() => _rf(r, signed: false), (Q q) => qcmp(q, qn(1)) > 0);
  final k = qfloor(a);
  final c = 2 * k + 1;
  return m1Num('절댓값이 ${qs(a)}보다 작은 정수의 개수는?', c,
      trig('|x| < ${qs(a)}인 정수는 −$k부터 $k까지예요. 0을 포함해 $k × 2 + 1 = $c개예요.', '절댓값이 k보다 작은 정수는 수직선에서 0으로부터 거리가 k보다 작은 정수예요.', '|x|는 0에서 x까지의 거리라 |x| < k는 0에서 거리가 k보다 가까운 점들이에요.'));
}

/// (식 글, 값, 풀이 과정) — 거듭제곱 · 괄호 · 사칙이 섞인 식.
(String, Q, String) _expr(Random r) {
  switch (rnd(r, 0, 3)) {
    case 0:
      final base = rnd(r, 2, 3), e = rnd(r, 2, 3);
      final f = _rf(r, max: 6);
      final d = rnd(r, 2, 9);
      final g = _rf(r, max: 5);
      final p1 = qmul(qpow(qn(-base), e), f), p2 = qdiv(qn(-d), g);
      final v = qsub(p1, p2);
      return ('(−$base)${sup(e)} × ${qp(f)} − (−$d) ÷ ${qp(g)}', v,
          '(−$base)${sup(e)} = ${mn(ipow(-base, e))}이니 앞의 곱은 ${qs(p1)}, 뒤의 나눗셈은 (−$d) ÷ ${qp(g)} = ${qs(p2)}. 따라서 ${qp(p1)} − ${qp(p2)} = ${yo(qs(v))}.');
    case 1:
      final a = _rf(r), b = _rf(r), c = rnd(r, 2, 6);
      final p1 = qmul(b, qn(-c));
      final v = qsub(a, p1);
      return ('${qs(a)} − ${qp(b)} × (−$c)', v, '곱셈을 먼저 하면 ${qp(b)} × (−$c) = ${yo(qs(p1))}. 따라서 ${qs(a)} − ${qp(p1)} = ${yo(qs(v))}.');
    case 2:
      final k = rnd(r, 2, 4), a = rnd(r, 2, 5), f = _rf(r, max: 5);
      final p2 = qdiv(qpow(qn(-a), 2), f);
      final v = qadd(qneg(qn(ipow(k, 2))), p2);
      return ('−$k² + (−$a)² ÷ ${qp(f)}', v, '−$k² = −${k * k}, (−$a)² = ${a * a}이고 ${a * a} ÷ ${qp(f)} = ${yo(qs(p2))}. 따라서 −${k * k} + ${qp(p2)} = ${yo(qs(v))}.');
    default:
      final a = _rf(r, max: 6), b = _rf(r, max: 6), c = _rf(r, max: 6);
      final p1 = qsub(a, b);
      final v = qdiv(p1, c);
      return ('(${qs(a)} − ${qp(b)}) ÷ ${qp(c)}', v, '괄호 안은 ${qs(a)} − ${qp(b)} = ${yo(qs(p1))}. 따라서 ${qp(p1)} ÷ ${qp(c)} = ${yo(qs(v))}.');
  }
}

ElemAdvancedItem _lv2Calc(Random r) {
  final (e, v, how) = retry(() => _expr(r), ((String, Q, String) t) => t.$2.$2 <= 30 && t.$2.$1.abs() <= 300);
  return m1QAns(r, '$e의 값은?', v, [qneg(v), qadd(v, qn(1)), qsub(v, qn(1)), qmul(v, qn(2))],
      trig('괄호 안 계산 → 거듭제곱 → 곱셈 · 나눗셈 → 덧셈 · 뺄셈 순서로 계산해요. $how', '−k²은 −(k × k), (−k)²은 (−k) × (−k)예요. 괄호 위치부터 확인해요.', '거듭제곱은 바로 앞의 수에만 붙는 약속이라 −k²은 k²에 −를 붙인 것이고, (−k)²은 음수를 두 번 곱해 양수예요.'), forceChoice: !qisInt(v) || v.$1 < 0);
}

HapStmt _stCmp(Random r, bool truth) {
  final a = _rf(r), b = retry(() => _rf(r), (Q q) => !qeq(q, a));
  final lt = qcmp(a, b) < 0;
  final (x, y) = lt == truth ? (a, b) : (b, a);
  return (text: '${qs(x)} < ${qs(y)}이다.', truth: qcmp(x, y) < 0, why: '통분하여 비교하면 ${qs(x)} ${qcmp(x, y) < 0 ? '<' : '>'} ${yo(qs(y))}.');
}

HapStmt _stAbsSum(Random r, bool truth) {
  final a = _rf(r), b = _rf(r);
  final v = qadd(qabs(a), qabs(b));
  final shown = truth ? v : qabs(qadd(a, b)).$1 == v.$1 && qabs(qadd(a, b)).$2 == v.$2 ? qadd(v, qn(1)) : qabs(qadd(a, b));
  return (
    text: '|${qs(a)}| + |${qs(b)}| = ${qs(shown)}이다.',
    truth: qeq(shown, v),
    why: '절댓값을 먼저 구해 더하면 ${qs(qabs(a))} + ${qs(qabs(b))} = ${yo(qs(v))}.',
  );
}

HapStmt _stRecip(Random r, bool truth) {
  final a = _rf(r);
  final inv = qdiv(qn(1), a);
  final shown = truth ? inv : qneg(inv);
  return (text: '${qs(a)}의 역수는 ${qs(shown)}이다.', truth: qeq(shown, inv), why: '곱해서 1이 되는 수가 역수라 부호는 그대로이고 ${yo(qs(inv))}.');
}

HapStmt _stPow(Random r, bool truth) {
  final m = rnd(r, 2, 15), k = rnd(r, 2, 15);
  final v = (m.isEven ? 1 : -1) + (k.isEven ? 1 : -1);
  final shown = truth ? v : (v == 0 ? 2 : 0);
  return (text: '(−1)${sup(m)} + (−1)${sup(k)} = ${mn(shown)}이다.', truth: shown == v, why: '(−1)의 거듭제곱은 지수가 짝수면 1, 홀수면 −1이라 합은 ${yo(mn(v))}.');
}

ElemAdvancedItem _lv2Hap(Random r) => m1Hap(
      '유리수에 대하여',
      m1HapStmts(r, [(t) => _stCmp(r, t), (t) => _stAbsSum(r, t), (t) => _stRecip(r, t), (t) => _stPow(r, t)]),
      '음수끼리는 절댓값이 큰 쪽이 더 작아요. 〈보기〉는 한 줄씩 계산해서 확인해요.',
    );

ElemAdvancedItem _lv2Compare(Random r) {
  final k = rnd(r, 2, 5), a = rnd(r, 2, 4), c = pick(r, const [2, 4, 8]);
  final b = ipow(-a, 3);
  if (b % c != 0) return _lv2Compare(r);
  final right = -k * k + b ~/ c * -1;
  final bad = k * k + b ~/ c * -1;
  final q = '−$k² + (−$a)³ ÷ $c × (−1)의 값은?';
  final good = '−$k² = −${k * k}, (−$a)³ = ${mn(b)}이므로 −${k * k} + (${mn(b)}) ÷ $c × (−1) = −${k * k} + ${mn(-(b ~/ c))} = ${mn(right)}이다. 따라서 답은 ${mn(right)}이다.'
      .replaceAll('+ −', '− ');
  final good2 = '먼저 (−$a)³ ÷ $c × (−1) = ${mn(-(b ~/ c))}을 구하고 −$k²에 더하면 ${mn(right)}이다. 따라서 답은 ${mn(right)}이다.'
      .replaceFirst('${mn(-(b ~/ c))}을', m1Eul(mn(-(b ~/ c))))
      .replaceFirst('−$k²에', '−$k²에');
  final badS = '−$k² = ${k * k}이므로 ${k * k} + (${mn(b)}) ÷ $c × (−1) = ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare(q, sound == 1 ? badS : good, sound != 1, sound == 2 ? badS : good2, sound != 2, mn(right),
      trig(sound == 0 ? '두 풀이 모두 −$k² = ${m1Ro('−${k * k}')} 바르게 계산했어요. 답은 ${yo(mn(right))}.' : '−$k²은 −($k × $k) = −${yo(k * k)}. (−$k)²과 헷갈렸어요. 바른 답은 ${yo(mn(right))}.',
          '거듭제곱은 바로 앞의 수에만 붙어요. 부호까지 제곱하려면 괄호가 있어야 해요.', '괄호가 없으면 거듭제곱이 숫자에만 붙고 부호는 따로 남아요.'));
}

ElemAdvancedItem m1IntegerLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Abs(r),
      1 => _lv2Between(r),
      2 => _lv2Calc(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Wrong(Random r) {
  final q = _rf(r, max: 6), res = _rf(r, max: 6);
  if (r.nextBool()) {
    final add = r.nextBool();
    // add: 더해야 할 것을 뺐다 → x − q = res → x + q = res + 2q
    final right = add ? qadd(res, qmul(q, qn(2))) : qsub(res, qmul(q, qn(2)));
    return m1QAns(r, '어떤 수에 ${m1Eul(qs(q))} ${add ? '더해야 할 것을 잘못하여 뺐더니' : '빼야 할 것을 잘못하여 더했더니'} ${m1I(qs(res))} 되었다. 바르게 계산한 값은?', right,
        [add ? qadd(res, q) : qsub(res, q), qneg(right), res, qmul(res, qn(2))],
        trig('어떤 수는 ${add ? '${qs(res)} + ${qp(q)}' : '${qs(res)} − ${qp(q)}'} = ${yo(qs(add ? qadd(res, q) : qsub(res, q)))}. 바르게 하면 ${yo(qs(right))}.',
            '먼저 잘못한 계산을 거꾸로 돌려 「어떤 수」를 찾고, 그다음 바르게 계산해요.', '덧셈과 뺄셈, 곱셈과 나눗셈은 서로 반대 계산이라 잘못한 계산을 거꾸로 하면 어떤 수로 되돌아가요.'),
        forceChoice: true);
  }
  final right = qmul(qmul(res, q), q);
  return m1QAns(r, '어떤 수에 ${m1Eul(qs(q))} 곱해야 할 것을 잘못하여 나누었더니 ${m1I(qs(res))} 되었다. 바르게 계산한 값은?', right,
      [qmul(res, q), qdiv(res, q), qneg(right), qmul(res, qmul(q, qn(2)))],
      trig('어떤 수는 ${qs(res)} × ${qp(q)} = ${yo(qs(qmul(res, q)))}. 바르게 곱하면 ${qs(qmul(res, q))} × ${qp(q)} = ${yo(qs(right))}.', '나눗셈을 거꾸로 돌리면 곱셈이에요. 「어떤 수」부터 구해요.', '나눗셈과 곱셈은 서로 반대 계산이라, 잘못 나눈 결과에 다시 곱하면 어떤 수로 돌아가요.'),
      forceChoice: true);
}

ElemAdvancedItem _lv3Signs(Random r) {
  final p = rnd(r, 2, 12), q = rnd(r, 2, 12);
  if (p == q) return _lv3Signs(r);
  switch (rnd(r, 0, 2)) {
    case 0:
      // ab < 0, a − b > 0 → a > 0 > b
      return m1IntChoice(r, '두 수 a, b에 대하여 a × b < 0, a − b > 0이고 |a| = $p, |b| = $q일 때, a + b의 값은?', p - q, [q - p, p + q, -p - q],
          trig('a × b < 0이니 부호가 서로 달라요. a − b > 0이니 a > b, 즉 a > 0 > b예요. a = $p, b = −$q이니 a + b = ${yo(mn(p - q))}.', '곱의 부호로 「같은 부호인지 다른 부호인지」를, 차의 부호로 「어느 쪽이 큰지」를 정해요.', '두 수의 곱이 음수면 부호가 다르고, 차가 양수면 앞의 수가 더 커요. 둘을 합치면 어느 쪽이 양수인지 정해져요.'));
    case 1:
      // ab > 0, a + b < 0 → 둘 다 음수
      return m1IntChoice(r, '두 수 a, b에 대하여 a × b > 0, a + b < 0이고 |a| = $p, |b| = $q일 때, a − b의 값은?', -p + q, [p - q, p + q, -p - q],
          trig('a × b > 0이니 부호가 같고, a + b < 0이니 둘 다 음수예요. a = −$p, b = −$q이니 a − b = −$p + $q = ${yo(mn(q - p))}.', '곱 > 0이면 같은 부호, 그중 합 < 0이면 둘 다 음수예요.', '같은 부호끼리 더하면 그 부호가 그대로 남아서, 합이 음수면 둘 다 음수예요.'));
    default:
      // a ÷ b < 0, a < b → a < 0 < b
      return m1IntChoice(r, '두 수 a, b에 대하여 a ÷ b < 0, a < b이고 |a| = $p, |b| = $q일 때, a × b의 값은?', -p * q, [p * q, p - q, -p - q],
          trig('a ÷ b < 0이니 부호가 다르고 a < b이니 a < 0 < b예요. a = −$p, b = ${yo(q)}. a × b = ${yo(mn(-p * q))}.', '나눗셈의 부호 규칙은 곱셈과 같아요.', '나눗셈은 역수의 곱셈이고 역수는 부호가 같으니, 나눗셈의 부호도 곱셈과 똑같이 정해져요.'));
  }
}

ElemAdvancedItem _lv3Series(Random r) {
  if (r.nextBool()) {
    final n = rnd(r, 15, 120);
    final v = n.isEven ? 0 : -1;
    return m1IntChoice(r, '(−1) + (−1)² + (−1)³ + … + (−1)${sup(n)}의 값은?', v, [1, -n, n, v == 0 ? -1 : 0],
        trig('(−1) + (−1)² = 0처럼 두 개씩 묶으면 0이에요. 항이 $n개라 ${n.isEven ? '모두 묶여 0이에요' : '맨 끝 (−1)${sup(n)} = −1이 남아 −1이에요'}.',
            '부호가 번갈아 나오는 합은 두 개씩 묶어 0을 만들고 남는 항만 봐요.', '(−1)은 홀수 번 곱하면 −1, 짝수 번 곱하면 1이라서 이웃한 두 항을 묶으면 0이 돼요.'));
  }
  final n = rnd(r, 20, 150);
  final v = n.isEven ? -n ~/ 2 : (n + 1) ~/ 2;
  final tail = n.isEven ? '+ ${n - 1} − $n' : '− ${n - 1} + $n';
  return m1IntChoice(r, '1 − 2 + 3 − 4 + … $tail의 값은?', v, [-v, n.isEven ? -n : n, n.isEven ? -(n ~/ 2) + 1 : (n - 1) ~/ 2],
      trig(n.isEven
          ? '(1 − 2) + (3 − 4) + … + (${n - 1} − $n)처럼 두 개씩 묶으면 −1이 ${n ~/ 2}묶음이라 ${yo(mn(v))}.'
          : '${m1I('(1 − 2) + … + (${n - 2} − ${n - 1})')} −1 × ${(n - 1) ~/ 2}이고 마지막 ${m1Eul(n)} 더하면 ${yo(mn(v))}.',
          '두 개씩 묶을 때 묶음의 수와 남는 항이 있는지 꼭 세요.', '항의 개수가 짝수면 남는 항이 없고, 홀수면 마지막 한 항이 남아서 결과가 달라져요.'));
}

/// 부호 조건 판단(〈보기〉): 조건 글과 판단 함수.
const _signConds = [
  ('a < 0 < b, |a| > |b|', -5, 3),
  ('a < 0 < b, |a| < |b|', -2, 7),
  ('a > 0 > b, |a| > |b|', 6, -2),
  ('a > 0 > b, |a| < |b|', 3, -8),
  ('a < b < 0', -7, -3),
  ('0 < a < b', 2, 9),
];

ElemAdvancedItem _lv3Hap(Random r) {
  final (cond, a, b) = pick(r, _signConds);
  final cands = <(String, bool)>[
    ('a + b < 0이다.', a + b < 0),
    ('a + b > 0이다.', a + b > 0),
    ('a − b > 0이다.', a - b > 0),
    ('a − b < 0이다.', a - b < 0),
    ('a × b < 0이다.', a * b < 0),
    ('a × b > 0이다.', a * b > 0),
    ('b − a > 0이다.', b - a > 0),
    ('|a| − |b| > 0이다.', a.abs() - b.abs() > 0),
    ('a ÷ b < 0이다.', a * b < 0),
    ('a² < b²이다.', a * a < b * b),
  ];
  final want = m1Target(r);
  cands.shuffle(r);
  final out = <HapStmt>[];
  for (final w in want) {
    final c = cands.firstWhere((c) => c.$2 == w && !out.any((o) => o.text == c.$1));
    out.add((text: c.$1, truth: c.$2, why: '예를 들어 a = ${mn(a)}, b = ${mn(b)}처럼 조건에 맞는 수를 넣어 보면 ${c.$2 ? '항상 성립해요' : '성립하지 않아요'}.'));
  }
  return m1Hap('두 수 a, b가 ${m1Eul(cond)} 만족할 때,', out, '부호 문제는 조건에 맞는 수를 하나 골라 넣어 보면 빨라요. 다만 「항상」인지는 부호 규칙으로 확인해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final q = _rf(r, max: 6), res = _rf(r, max: 6);
  final x = qadd(res, q), right = qadd(x, q), bad = qadd(res, q);
  if (qeq(right, bad)) return _lv3Compare(r);
  final good1 = '어떤 수를 □라 하면 □ − ${qp(q)} = ${qs(res)}이므로 □ = ${qs(x)}, 바르게 계산하면 ${qs(x)} + ${qp(q)} = ${qs(right)}이다. 따라서 답은 ${qs(right)}이다.';
  final good2 = '더할 것을 뺐으니 바른 값은 잘못 나온 값보다 ${qp(q)}의 2배만큼 크다. ${qs(res)} + ${qp(q)} × 2 = ${qs(right)}이다. 따라서 답은 ${qs(right)}이다.';
  final badS = '잘못 뺀 ${m1Eul(qp(q))} 다시 더하면 되므로 ${qs(res)} + ${qp(q)} = ${qs(bad)}이다. 따라서 답은 ${qs(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('어떤 수에 ${m1Eul(qs(q))} 더해야 할 것을 잘못하여 뺐더니 ${m1I(qs(res))} 되었다. 바르게 계산한 값은?', sound == 1 ? badS : good1, sound != 1,
      sound == 2 ? badS : good2, sound != 2, qs(right),
      trig(sound == 0 ? '두 풀이 모두 옳아요. 답은 ${yo(qs(right))}.' : '잘못 뺀 것을 되돌리면 「어떤 수」가 나올 뿐이에요. 거기에 한 번 더 더해야 바른 값이에요. 답은 ${yo(qs(right))}.',
          '「잘못 계산 → 어떤 수 → 바른 계산」 두 단계를 꼭 나눠요.', '「어떤 수」를 구하지 않고 바로 고치면 잘못한 계산의 영향이 남아서 답이 틀려요.'));
}

ElemAdvancedItem m1IntegerLv3(Random r, int i) => switch (i % (m1AbsIntersectionActive ? 6 : 5)) {
      0 => _lv3Wrong(r),
      1 => _lv3Signs(r),
      2 => _lv3Series(r),
      3 => _lv3Hap(r),
      4 => _lv3Compare(r),
      _ => m1IntegerAbsIntersection(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4MaxProd(Random r) {
  final nums = retry(() {
    final s = <int>{};
    while (s.length < 5) {
      final v = rnd(r, -9, 9);
      if (v != 0) s.add(v);
    }
    return s.toList();
  }, (List<int> l) => l.where((v) => v < 0).length >= 2 && l.where((v) => v > 0).isNotEmpty);
  nums.shuffle(r);
  var best = -100000, worst = 100000;
  for (var i = 0; i < 5; i++) {
    for (var j = i + 1; j < 5; j++) {
      for (var k = j + 1; k < 5; k++) {
        final p = nums[i] * nums[j] * nums[k];
        best = max(best, p);
        worst = min(worst, p);
      }
    }
  }
  final shown = nums.map(mn).join(', ');
  if (r.nextBool()) {
    return m1Num('다섯 수 $shown 중 서로 다른 세 수를 뽑아 곱한 값 중 가장 큰 값은?', best,
        trig('곱이 가장 크려면 양수여야 하니 「음수 2개 + 양수 1개」 또는 「양수 3개」를 비교해요. 절댓값이 큰 것끼리 고르면 가장 큰 값은 ${yo(best)}.', '곱의 부호를 먼저 정하고(음수의 개수), 그다음 절댓값을 크게 해요.', '곱의 부호는 음수의 개수로, 크기는 절댓값의 곱으로 정해져요. 그래서 부호를 먼저 맞추고 절댓값이 큰 수를 골라요.'));
  }
  return m1IntChoice(r, '다섯 수 $shown 중 서로 다른 세 수를 뽑아 곱한 값 중 가장 작은 값은?', worst, [best, -best, worst + 6, worst - 6],
      trig('곱이 가장 작으려면 음수여야 하니 「음수 1개 + 양수 2개」 또는 「음수 3개」를 비교해요. 절댓값이 가장 큰 음수 곱은 ${yo(mn(worst))}.', '가장 작은 값은 「절댓값이 가장 큰 음수」예요. 음수 개수가 홀수가 되게 골라요.', '음수 중에서는 절댓값이 클수록 작은 수라서, 곱을 음수로 만든 뒤 절댓값을 가장 크게 해요.'));
}

ElemAdvancedItem _lv4Mid(Random r) {
  final a = retry(() => _rf(r), (Q q) => q.$1 < 0), b = retry(() => _rf(r), (Q q) => q.$1 > 0);
  if (r.nextBool()) {
    final m = qdiv(qadd(a, b), qn(2));
    return m1QAns(r, '수직선 위에서 ${m1Wa(qs(a))} ${qs(b)}를 나타내는 두 점으로부터 같은 거리에 있는 점이 나타내는 수는?'.replaceFirst('${qs(b)}를', m1Eul(qs(b))), m,
        [qadd(a, b), qdiv(qsub(b, a), qn(2)), qneg(m), qsub(b, a)],
        trig('두 점의 가운데 점이에요. (${qs(a)} + ${qs(b)}) ÷ 2 = ${yo(qs(m))}.', '같은 거리에 있는 점 = 가운데 점 = 두 수의 합 ÷ 2예요.', '두 점에서 같은 거리에 있는 점은 한가운데이고, a + {1/2}(b − a) = {1/2}(a + b)라서 두 수의 평균이에요.'),
        forceChoice: true);
  }
  final d = qsub(b, a);
  final third = qadd(a, qdiv(d, qn(3)));
  return m1QAns(r, '수직선 위에서 ${m1Wa(qs(a))} ${qs(b)}를 나타내는 두 점 사이를 삼등분하는 두 점 중 ${qs(a)}에 가까운 점이 나타내는 수는?'.replaceFirst('${qs(b)}를', m1Eul(qs(b))),
      third, [qadd(a, qdiv(d, qn(2))), qsub(b, qdiv(d, qn(3))), qdiv(d, qn(3)), qneg(third)],
      trig('두 점 사이의 거리는 ${qs(b)} − ${qp(a)} = ${yo(qs(d))}. 그 {1/3}만큼 ${qs(a)}에서 오른쪽으로 가면 ${yo(qs(third))}.', '삼등분점은 「왼쪽 끝 + 거리 × {1/3}」로 구해요.', '두 점 사이를 세 칸으로 똑같이 나누면 한 칸은 거리의 {1/3}이라서 왼쪽 끝에서 한 칸만큼 가요.'),
      forceChoice: true);
}

/// 약속한 연산: (규칙 글, 계산 함수).
final List<(String, Q Function(Q, Q))> _rules = [
  ('a ◎ b = a × b − (a + b)', (a, b) => qsub(qmul(a, b), qadd(a, b))),
  ('a ◎ b = (a − b) ÷ 2', (a, b) => qdiv(qsub(a, b), qn(2))),
  ('a ◎ b = a² − b', (a, b) => qsub(qmul(a, a), b)),
  ('a ◎ b = 2 × a + b', (a, b) => qadd(qmul(qn(2), a), b)),
];

ElemAdvancedItem _lv4Rule(Random r) {
  final (rule, f) = pick(r, _rules);
  final x = qn(rnd(r, -6, 6)), y = r.nextBool() ? qn(rnd(r, -5, 5)) : _rf(r, max: 4), z = qn(rnd(r, -5, 5));
  final inner = f(y, z);
  final v = f(x, inner);
  if (v.$2 > 12 || v.$1.abs() > 400) return _lv4Rule(r);
  return m1QAns(r, '두 수 a, b에 대하여 $rule로 약속할 때, ${qp(x)} ◎ (${qp(y)} ◎ ${qp(z)})의 값은?', v, [f(f(x, y), z), qneg(v), qadd(v, qn(1)), inner],
      trig('괄호 안부터 계산하면 ${qp(y)} ◎ ${qp(z)} = ${yo(qs(inner))}. 다시 ${qp(x)} ◎ ${qp(inner)}를 계산하면 ${yo(qs(v))}.'.replaceFirst('${qp(inner)}를', m1Eul(qp(inner))),
          '약속한 연산은 a, b 자리에 괄호를 씌워 그대로 넣어요. 음수는 꼭 괄호로 넣어요.', '약속한 연산은 자리마다 무엇을 넣는지 정한 규칙이라, 괄호를 씌워 넣어야 부호와 계산 순서가 바뀌지 않아요.'),
      forceChoice: !qisInt(v) || v.$1 < 0);
}

ElemAdvancedItem _lv4Hap(Random r) {
  final nums = retry(() {
    final s = <Q>[];
    while (s.length < 5) {
      final q = r.nextInt(3) == 0 ? qn(rnd(r, -6, 6)) : _rf(r, max: 7);
      if (!s.any((t) => qeq(t, q) || qeq(qabs(t), qabs(q)))) s.add(q);
    }
    return s;
  }, (List<Q> l) => l.any((q) => q.$1 < 0) && l.any((q) => q.$1 > 0));
  final sorted = [...nums]..sort(qcmp);
  final byAbs = [...nums]..sort((a, b) => qcmp(qabs(a), qabs(b)));
  final negs = nums.where((q) => q.$1 < 0).length;
  final ints = nums.where(qisInt).length;
  final makers = <HapStmt Function(bool)>[
    (t) {
      final c = t ? sorted.first : sorted[1];
      return (text: '가장 작은 수는 ${qs(c)}이다.', truth: qeq(c, sorted.first), why: '작은 수부터 늘어놓으면 ${yo(sorted.map(qs).join(' < '))}.');
    },
    (t) {
      final c = t ? byAbs.last : sorted.last;
      final ok = qeq(c, byAbs.last);
      if (!t && ok) return (text: '절댓값이 가장 큰 수는 ${qs(byAbs[3])}이다.', truth: false, why: '절댓값이 가장 큰 수는 ${yo(qs(byAbs.last))}.');
      return (text: '절댓값이 가장 큰 수는 ${qs(c)}이다.', truth: ok, why: '절댓값이 가장 큰 수는 ${yo(qs(byAbs.last))}.');
    },
    (t) {
      final c = t ? negs : negs + 1;
      return (text: '음수는 $c개이다.', truth: c == negs, why: '음수는 $negs개예요.');
    },
    (t) {
      final c = t ? ints : ints + 1;
      return (text: '정수는 $c개이다.', truth: c == ints, why: '정수는 $ints개예요(분수 꼴이라도 약분하면 정수인지 확인해요).');
    },
    (t) {
      final c = t ? sorted[1] : sorted[2];
      return (text: '두 번째로 작은 수는 ${qs(c)}이다.', truth: qeq(c, sorted[1]), why: '작은 수부터 ${yo(sorted.map(qs).join(' < '))}.');
    },
  ];
  return m1Hap('다섯 수 ${nums.map(qs).join(', ')}에 대하여', m1HapStmts(r, makers), '수직선 위에 대강 찍어 보면 대소 · 절댓값을 한눈에 볼 수 있어요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final n = rnd(r, 21, 120);
  final v = n.isEven ? -n ~/ 2 : (n + 1) ~/ 2;
  final bad = n.isEven ? -n : (n - 1) ~/ 2;
  final tail = n.isEven ? '+ ${n - 1} − $n' : '− ${n - 1} + $n';
  final good1 = n.isEven
      ? '(1 − 2) + (3 − 4) + …처럼 두 개씩 묶으면 −1이 ${n ~/ 2}묶음이므로 ${mn(v)}이다. 따라서 답은 ${mn(v)}이다.'
      : '1 + (−2 + 3) + (−4 + 5) + …처럼 묶으면 1에 1이 ${(n - 1) ~/ 2}묶음 더해져 ${mn(v)}이다. 따라서 답은 ${mn(v)}이다.';
  final good2 = n.isEven
      ? '홀수의 합에서 짝수의 합을 빼면 (1 + 3 + … + ${n - 1}) − (2 + 4 + … + $n) = −1 × ${n ~/ 2} = ${mn(v)}이다. 따라서 답은 ${mn(v)}이다.'
      : '${m1Eun('(1 − 2) + … + (${n - 2} − ${n - 1})')} −1이 ${(n - 1) ~/ 2}묶음이고 여기에 ${m1Eul(n)} 더하면 ${mn(v)}이다. 따라서 답은 ${mn(v)}이다.';
  final badS = n.isEven
      ? '두 개씩 묶으면 −1이 $n묶음이므로 ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.'
      : '(−2 + 3) + (−4 + 5) + … + (−${n - 1} + $n)처럼 묶으면 1이 ${(n - 1) ~/ 2}묶음이므로 ${mn(bad)}이다. 따라서 답은 ${mn(bad)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('1 − 2 + 3 − 4 + … $tail의 값은?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, mn(v),
      trig(sound == 0 ? '두 풀이 모두 묶음의 수를 바르게 셌어요. 답은 ${yo(mn(v))}.' : '묶음의 수(항의 수 ÷ 2)와 남는 항을 정확히 세야 해요. 바른 답은 ${yo(mn(v))}.',
          '항이 n개이면 두 개씩 묶은 묶음은 n ÷ 2개예요. 홀수 개면 한 항이 남아요.', '두 개씩 묶으면 묶음 수는 항의 개수의 절반이고, 홀수 개면 짝이 없는 항이 하나 남아요.'));
}

ElemAdvancedItem m1IntegerLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4MaxProd(r),
      1 => _lv4Mid(r),
      2 => _lv4Rule(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m1IntegerLadder = ElemAdvancedLadder(
  unitId: 'm1-integer',
  treeId: '중1-정유-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '절댓값 조건 · 두 수 사이의 정수 · 거듭제곱이 섞인 계산',
      summary: '절댓값 조건으로 수를 정하고, 두 유리수 사이의 정수를 세고, 거듭제곱 · 괄호가 섞인 식을 순서대로 계산해요.',
      typeTitles: const ['절댓값 조건', '두 수 사이의 정수', '혼합 계산', '〈보기〉 판단', '풀이 1 vs 풀이 2'],
      seconds: 75,
      gen: m1IntegerLv2,
      guideSource: m1IntegerGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '잘못 계산한 값 · 부호 조건 · 번갈아 나오는 합 · 절댓값 범위',
      summary: '잘못 계산한 값에서 바른 값을 찾고, 곱 · 합 · 차의 부호로 수를 정하고, 부호가 번갈아 나오는 합을 묶어서 구하고, 두 범위 조건을 동시에 만족하는 정수를 세어요.',
      typeTitles: ['잘못 계산한 값', '부호 조건', '번갈아 나오는 합', '〈보기〉 부호 판단', '풀이 1 vs 풀이 2', if (m1AbsIntersectionActive) '절댓값 범위와 수 범위의 공통 정수'],
      seconds: 95,
      gen: m1IntegerLv3,
      guideSource: m1IntegerGuideLv3 + (m1AbsIntersectionActive ? m1AbsIntersectionGuide : ''),
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '가장 큰 곱 · 수직선 위의 점 · 약속한 연산',
      summary: '세 수를 뽑아 곱을 가장 크게(작게) 만들고, 수직선 위의 가운데 점 · 삼등분점을 구하고, 약속한 연산을 괄호 안부터 계산해요.',
      typeTitles: const ['가장 큰 곱 · 가장 작은 곱', '가운데 점 · 삼등분점', '약속한 연산', '〈보기〉 수의 대소', '풀이 1 vs 풀이 2'],
      seconds: 115,
      gen: m1IntegerLv4,
      guideSource: m1IntegerGuideLv4,
    ),
  ],
);
