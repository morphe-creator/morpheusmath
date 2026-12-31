/// 중2 「일차부등식」(대단원 `m2-ineq`, 저장 기준 `중2-부등식-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 해 중 가장 큰 정수 · 자연수의 개수, 식의 값의 범위, 활용(개수 · 저금), 〈보기〉(부등식의 성질), 풀이 비교(이항).
/// - Lv 3 심화: 해가 주어질 때 상수, 자연수 해의 개수 조건, 활용(요금제 · 단체 입장), 〈보기〉(범위 변환), 풀이 비교(「~보다 저렴」).
/// - Lv 4 최상위: 해가 같은 두 부등식, 농도 활용, 소수 계수 부등식, 〈보기〉(문자 계수), 풀이 비교(물을 넣은 소금물).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m2_ineq_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const Map<String, String> _flip = {'<': '>', '>': '<', '≤': '≥', '≥': '≤'};
const List<String> _ops = ['<', '≤', '>', '≥'];

/// ax + b op cx + d 의 해: (방향, 경계). 방향은 x 기준 부호.
(String, Q) _solve(int a, int b, int c, int d, String op) {
  final k = a - c;
  final bound = simp(d - b, k);
  return (k > 0 ? op : _flip[op]!, bound);
}

String _sol(String op, Q k) => 'x $op ${qs(k)}';

/// 해 x op k 에서 질문 하나와 답.
(String, int) _ask(String op, Q k) {
  if (op == '<' || op == '≤') {
    final big = op == '≤' && qisInt(k) ? k.$1 : (qisInt(k) ? k.$1 - 1 : qfloor(k));
    if (big >= 1 && big <= 30) return ('자연수 x의 개수는?', big);
    return ('x의 값 중 가장 큰 정수는?', big);
  }
  final small = op == '≥' && qisInt(k) ? k.$1 : (qisInt(k) ? k.$1 + 1 : qceil(k));
  if (small <= 0) return ('x의 값 중 가장 작은 정수는?', small);
  return ('x의 값 중 가장 작은 자연수는?', small);
}

ElemAdvancedItem _ans(Random r, String prompt, int v, String exp) => m1QAns(r, prompt, qn(v), [qn(v + 1), qn(v - 1), qn(-v), qn(v + 2)], exp);

String _bat(String w, String j1, String j2) => m1Bat(w) ? j1 : j2;

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Solve(Random r) {
  final (a, b, c, d) = retry(() => (rnd(r, -5, 6), rnd(r, -9, 9), rnd(r, -4, 5), rnd(r, -9, 9)), ((int, int, int, int) v) => v.$1 != v.$3 && v.$1 != 0 && v.$2 != v.$4);
  final op = pick(r, _ops);
  final ie = '${lin(a, b)} $op ${lin(c, d)}';
  final (o2, k) = _solve(a, b, c, d, op);
  final (q, v) = _ask(o2, k);
  return _ans(r, '부등식 $ie${_bat(ie, '을', '를')} 만족하는 $q', v,
      trig('x항은 왼쪽, 상수항은 오른쪽으로 옮기면 ${term(a - c, 'x')} $op ${yo(mn(d - b))}. ${a - c < 0 ? '음수로 나누면 부등호 방향이 바뀌어서 ' : a - c == 1 ? '' : '양변을 ${m1Ro(a - c)} 나누면 '}${yo(_sol(o2, k))}. 그래서 답은 ${yo(mn(v))}.',
          '음수로 곱하거나 나눌 때만 부등호 방향이 바뀌어요.', '음수를 곱하면 수직선에서 0을 기준으로 위치가 뒤집혀 크기 순서가 바뀌어요. 양수로 곱하거나 나눌 때는 그대로예요.', '경계값과 그 바로 옆의 수를 넣어 부등식이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Range(Random r) {
  final lo = rnd(r, -5, 1), hi = rnd(r, lo + 2, lo + 7);
  final p = pick<int>(r, const [-4, -3, -2, 2, 3, 4]), q = rnd(r, -6, 6);
  final (lop, hop) = pick(r, const [('≤', '<'), ('<', '≤'), ('<', '<'), ('≤', '≤')]);
  final f = lin(p, q);
  final (fa, fb) = (p * lo + q, p * hi + q);
  // 증가면 그대로, 감소면 양 끝과 부등호를 바꾼다.
  final (A, B, aop, bop) = p > 0 ? (fa, fb, lop, hop) : (fb, fa, hop, lop);
  return _ans(r, '${mn(lo)} $lop x $hop ${mn(hi)}일 때, $f의 값의 범위는 a $aop $f $bop b이다. a + b의 값은?', A + B,
      trig('각 변에 ${m1Eul(mn(p))} ${q == 0 ? '곱해요' : q > 0 ? '곱하고 ${m1Eul(q)} 더해요' : '곱하고 ${m1Eul(-q)} 빼요'}.${p < 0 ? ' 음수를 곱하면 부등호 방향이 바뀌어요.' : ''} 그래서 ${mn(A)} $aop $f $bop ${mn(B)}이고 a + b = ${mn(A)} + ${pn(B)} = ${yo(mn(A + B))}.',
          '범위의 양 끝에 같은 계산을 하고, 음수를 곱하면 양 끝이 뒤바뀌어요.', '부등식의 각 변에 같은 계산을 해도 부등식이 유지되지만, 음수를 곱하면 크기 순서가 뒤집혀 양 끝이 바뀌어요.', '경계값과 그 바로 옆의 수를 넣어 부등식이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv2Word(Random r) {
  if (r.nextBool()) {
    final (p, q) = retry(() => (rnd(r, 8, 20) * 100, rnd(r, 3, 9) * 100), ((int, int) v) => v.$1 > v.$2);
    final n = rnd(r, 10, 20);
    final k = rnd(r, 2, n - 2);
    final m = q * n + (p - q) * k + 100 * rnd(r, 0, (p - q) ~/ 100 - 1);
    final ans = (m - q * n) ~/ (p - q);
    return m1Num('한 개에 $p원인 사과와 한 개에 $q원인 배를 합하여 $n개 사려고 한다. 전체 가격이 $m원 이하가 되게 하려면 사과는 최대 몇 개까지 살 수 있는가?', ans,
        trig('사과를 x개 사면 배는 ($n − x)개예요. ${p}x + $q($n − x) ≤ $m에서 ${p - q}x ≤ ${m - q * n}이라 x ≤ ${yo(qs(simp(m - q * n, p - q)))}. 그래서 최대 $ans개예요.',
            '전체 개수가 정해지면 한쪽을 x로 두고 다른 쪽을 (전체 − x)로 써요.', '두 가지 물건의 개수 합이 정해져 있으니 하나를 x로 두면 다른 하나는 남은 개수로 저절로 정해져요.', '답과 그보다 하나 작은 수를 넣어 답이 조건을 처음으로 만족하는 수인지 확인해요.'));
  }
  final (a, b) = (rnd(r, 1, 6) * 1000, rnd(r, 7, 15) * 1000);
  final (pa, pb) = retry(() => (rnd(r, 4, 9) * 500, rnd(r, 1, 6) * 500), ((int, int) v) => v.$1 > v.$2);
  final ans = (b - a) ~/ (pa - pb) + 1;
  return m1Num('형은 $a원, 동생은 $b원이 저금되어 있다. 다음 달부터 매달 형은 $pa원씩, 동생은 $pb원씩 저금할 때, 형의 저금액이 동생의 저금액보다 많아지는 것은 몇 개월 후부터인가?', ans,
      trig('x개월 후 $a + ${pa}x > $b + ${pb}x에서 ${pa - pb}x > ${m2Raseo(b - a)} x > ${yo(qs(simp(b - a, pa - pb)))}. 이를 만족하는 가장 작은 자연수는 ${yo(ans)}.',
          '「~보다 많아진다」는 등호가 없는 부등식이에요.', '「많아진다」는 같은 경우를 포함하지 않으니 등호 없는 부등호를 써요.', '답과 그보다 하나 작은 수를 넣어 답이 조건을 처음으로 만족하는 수인지 확인해요.'));
}

HapStmt _propStmt(Random r, bool t) {
  return retry(() {
    switch (r.nextInt(4)) {
      case 0:
        final k = pick<int>(r, const [-4, -3, -2, 2, 3, 5]), d = rnd(r, 1, 9);
        final ok = k > 0 ? '<' : '>';
        final op = t ? ok : _flip[ok]!;
        return (text: 'a < b이면 ${lin(k, d, 'a')} $op ${lin(k, d, 'b')}이다.', truth: t, why: '${k > 0 ? '양수' : '음수'} ${m1Eul(mn(k))} 곱하므로 부등호가 ${k > 0 ? '그대로예요' : '바뀌어요'}');
      case 1:
        final d = rnd(r, 1, 9);
        final op = t ? '>' : '<';
        return (text: 'a > b이면 a − $d $op b − $d이다.', truth: t, why: '같은 수를 빼도 부등호 방향은 그대로예요');
      case 2:
        final op = t ? '>' : '<';
        return (text: 'a < b이고 c < 0이면 ac $op bc이다.', truth: t, why: '음수 c를 곱하면 부등호 방향이 바뀌어요');
      default:
        return t
            ? (text: 'ac < bc이고 c > 0이면 a < b이다.', truth: true, why: '양수 c로 나누면 방향이 그대로예요')
            : (text: 'ac < bc이면 a < b이다.', truth: false, why: 'c가 음수이면 a > b가 돼요');
    }
  }, (HapStmt s) => s.truth == t);
}

List<HapStmt> _uniq(Random r, List<HapStmt Function(bool)> makers) =>
    retry(() => m1HapStmts(r, makers), (List<HapStmt> v) => v.map((e) => e.text).toSet().length == 3);

ElemAdvancedItem _lv2Hap(Random r) =>
    m1Hap('부등식의 성질에 대하여', _uniq(r, [for (var k = 0; k < 3; k++) (t) => _propStmt(r, t)]), '부등호 방향은 음수를 곱하거나 나눌 때만 바뀌어요.');

ElemAdvancedItem _lv2Compare(Random r) {
  final (a, b, c, d) = retry(() => (rnd(r, 2, 7), rnd(r, -9, 9), rnd(r, 1, 5), rnd(r, -9, 9)), ((int, int, int, int) v) => v.$1 > v.$3 && v.$2 != 0 && v.$2 != v.$4);
  final ie = '${lin(a, b)} < ${lin(c, d)}';
  final k = simp(d - b, a - c), wk = simp(d + b, a - c);
  final v = qisInt(k) ? k.$1 - 1 : qfloor(k), w = qisInt(wk) ? wk.$1 - 1 : qfloor(wk);
  if (v == w) return _lv2Compare(r);
  final good1 = '${a - c == 1 ? '' : '${term(a - c, 'x')} < ${mn(d - b)}이므로 '}x < ${qs(k)}이고 가장 큰 정수는 ${mn(v)}이다. 따라서 답은 ${mn(v)}이다.';
  final good2 = 'x = ${mn(v)}이면 ${lin(a, b)} = ${mn(a * v + b)}, ${lin(c, d)} = ${mn(c * v + d)}이므로 성립하고 x = ${mn(v + 1)}이면 성립하지 않는다. 따라서 답은 ${mn(v)}이다.';
  final bad = '상수항 ${mn(b)}${_bat(mn(b), '을', '를')} 부호 그대로 오른쪽으로 옮겨 ${a - c == 1 ? 'x < ${qs(wk)}' : '${term(a - c, 'x')} < ${mn(d + b)}, x < ${qs(wk)}'}이다. 따라서 답은 ${mn(w)}이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('부등식 $ie${_bat(ie, '을', '를')} 만족하는 x의 값 중 가장 큰 정수는?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, mn(v),
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(mn(v))}.' : '항을 옮길 때는 부호를 바꿔야 해요. 바른 답은 ${yo(mn(v))}.', '이항은 「부호를 바꿔 반대편으로」예요.', '이항은 양변에 같은 수를 더하거나 빼는 것을 줄여 쓴 것이라 부등호 방향이 바뀌지 않아요.'));
}

ElemAdvancedItem m2IneqLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Solve(r),
      1 => _lv2Range(r),
      2 => _lv2Word(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Param(Random r) {
  final c = rnd(r, 1, 4), b = rnd(r, -9, 9);
  final kk = pick<int>(r, const [-5, -4, -3, -2, -1, 1, 2, 3, 4, 5]);
  final m = pick<int>(r, const [-4, -3, -2, -1, 1, 2, 3, 4]); // a − c
  final a = c + m;
  if (a == 0) return _lv3Param(r);
  final d = b + m * kk;
  final op = pick(r, const ['<', '>']);
  final sop = m > 0 ? op : _flip[op]!;
  final lhs = b == 0 ? 'ax' : 'ax ${b < 0 ? '−' : '+'} ${b.abs()}';
  return _ans(r, 'x에 대한 일차부등식 $lhs $op ${lin(c, d)}의 해가 x $sop ${mn(kk)}일 때, 상수 a의 값은?', a,
      trig('정리하면 (a − $c)x $op ${yo(mn(d - b))}. 해의 부등호가 ${op == sop ? '그대로라서' : '바뀌었으니'} a − ${m1Eun(c)} ${m > 0 ? '양수' : '음수'}이고, 경계가 ${m2Raseo(mn(kk))} a − $c = ${mn(d - b)} ÷ ${pn(kk)} = ${mn(m)}, a = ${yo(mn(a))}.',
          '부등호 방향으로 x의 계수의 부호를, 경계값으로 크기를 알아내요.', '정리한 부등식을 x의 계수로 나눌 때 그 계수가 음수면 방향이 바뀌어요. 그래서 방향으로 부호를 알고, 경계값을 같게 놓아 크기를 구해요.', '경계값과 그 바로 옆의 수를 넣어 부등식이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Count(Random r) {
  final p = rnd(r, 2, 5), q = rnd(r, -6, 9), k = rnd(r, 2, 5);
  final strict = r.nextBool();
  // px − a ≤ q (또는 <): x ≤ (q + a)/p
  final big = strict ? p * (k + 1) - q : p * (k + 1) - q - 1;
  final small = strict ? p * k - q + 1 : p * k - q;
  final askBig = r.nextBool();
  final ans = askBig ? big : big - small + 1;
  return _ans(r, 'x에 대한 부등식 ${p}x − a ${strict ? '<' : '≤'} ${mn(q)}${_bat(mn(q), '을', '를')} 만족하는 자연수 x가 $k개일 때, ${askBig ? '정수 a의 값 중 가장 큰 값은?' : '정수 a의 개수는?'}', ans,
      trig('해는 x ${strict ? '<' : '≤'} (${mn(q)} + a) ÷ ${yo(p)}. 자연수 해가 $k개가 되려면 ${strict ? '$k < (${mn(q)} + a) ÷ $p ≤ ${k + 1}' : '$k ≤ (${mn(q)} + a) ÷ $p < ${k + 1}'}이어야 해서 ${mn(small)} ≤ a ≤ ${yo(mn(big))}. ${askBig ? '가장 큰 값은 ${yo(mn(big))}.' : '정수 a는 $ans개예요.'}',
          '자연수 해가 k개이면 경계가 k 이상 k + 1 미만이에요. 경계에 등호가 들어가는지 꼭 확인해요.', '해가 x ≤ k 꼴이면 1부터 k 이하의 자연수가 해예요. 정확히 n개이려면 n은 들어가고 n + 1은 빠져야 해요.', '경계값과 그 바로 옆의 수를 넣어 부등식이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv3Word(Random r) {
  if (r.nextBool()) {
    final (a, b) = retry(() => (rnd(r, 5, 15) * 1000, rnd(r, 10, 30) * 1000), ((int, int) v) => v.$1 < v.$2);
    final (p, q) = retry(() => (rnd(r, 10, 30) * 10, rnd(r, 3, 15) * 10), ((int, int) v) => v.$1 > v.$2);
    final ans = (b - a) ~/ (p - q) + 1;
    return m1Num('A 요금제는 기본요금 $a원에 1분당 $p원, B 요금제는 기본요금 $b원에 1분당 $q원이다. 한 달 통화 시간이 몇 분 이상이면 B 요금제가 A 요금제보다 저렴한가?', ans,
        trig('x분 통화하면 $b + ${q}x < $a + ${p}x에서 ${p - q}x > ${m2Raseo(b - a)} x > ${yo(qs(simp(b - a, p - q)))}. 가장 작은 자연수는 ${yo(ans)}.',
            '「저렴하다」는 등호가 없는 부등식이에요.', '「저렴하다」는 요금이 같을 때를 포함하지 않으니 등호가 없는 < 를 써요.', '답과 그보다 하나 작은 수를 넣어 답이 조건을 처음으로 만족하는 수인지 확인해요.'));
  }
  final g = pick<int>(r, const [20, 30, 40, 50]), dc = pick<int>(r, const [10, 20, 25, 30, 40]);
  final price = pick<int>(r, const [2000, 3000, 4000, 5000]);
  final bound = simp(g * (100 - dc), 100);
  final ans = qfloor(bound) + 1;
  return m1Num('어느 박물관의 입장료는 한 사람당 $price원이고, $g명 이상의 단체는 입장료의 $dc %를 할인해 준다. $g명 미만의 단체가 몇 명 이상이면 $g명의 단체 입장권을 사는 것이 유리한가?', ans,
      trig('x명이 개별로 내면 ${price}x원, $g명 단체권은 $price × $g × ${100 - dc} ÷ 100 = ${price * g * (100 - dc) ~/ 100}원이에요. ${price}x > ${price * g * (100 - dc) ~/ 100}에서 x > ${yo(qs(bound))}. 그래서 $ans명 이상이에요.',
          '단체권이 「유리」하려면 개별 요금이 단체 요금보다 커야 해요.', '유리하다는 것은 내는 돈이 더 적다는 뜻이라 단체 요금 < 개별 요금으로 부등식을 세워요.', '답과 그보다 하나 작은 수를 넣어 답이 조건을 처음으로 만족하는 수인지 확인해요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt range(bool t) {
    final lo = rnd(r, -4, 1), hi = rnd(r, lo + 1, lo + 5);
    final p = pick<int>(r, const [-3, -2, 2, 3]), q = rnd(r, -5, 5);
    final (lop, hop) = pick(r, const [('<', '≤'), ('≤', '<')]);
    final f = lin(p, q);
    final (A, B, aop, bop) = p > 0 ? (p * lo + q, p * hi + q, lop, hop) : (p * hi + q, p * lo + q, hop, lop);
    final shown = t ? (A, B, aop, bop) : pick(r, [(A, B, bop, aop), (A - 1, B, aop, bop), (-B, -A, aop, bop)]);
    if (!t && shown == (A, B, aop, bop)) return range(t);
    return (text: '${mn(lo)} $lop x $hop ${mn(hi)}이면 ${f}의 정확한 값의 범위는 ${mn(shown.$1)} ${shown.$3} $f ${shown.$4} ${mn(shown.$2)}이다.', truth: t, why: '바른 범위는 ${mn(A)} $aop $f $bop ${yo(mn(B))}');
  }

  HapStmt sol(bool t) {
    final (a, b, c, d) = retry(() => (rnd(r, -5, 6), rnd(r, -9, 9), rnd(r, -4, 5), rnd(r, -9, 9)), ((int, int, int, int) v) => v.$1 != v.$3 && v.$1 != 0);
    final op = pick(r, _ops);
    final (o2, k) = _solve(a, b, c, d, op);
    final shownOp = t ? o2 : _flip[o2]!;
    return (text: '부등식 ${lin(a, b)} $op ${lin(c, d)}의 해는 ${_sol(shownOp, k)}이다.', truth: t, why: '해는 ${yo(_sol(o2, k))}');
  }

  return m1Hap('다음에 대하여', _uniq(r, [range, range, sol]), '범위 변환은 양 끝에 같은 계산, 음수 곱이면 양 끝이 뒤바뀌어요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (p, q) = retry(() => (rnd(r, 10, 30) * 10, rnd(r, 3, 15) * 10), ((int, int) v) => v.$1 > v.$2);
  final a = rnd(r, 5, 15) * 1000;
  final tt = rnd(r, 20, 120);
  final b = a + (p - q) * tt;
  final ans = tt + 1;
  final good1 = '$b + ${q}x < $a + ${p}x에서 ${p - q}x > ${b - a}, x > $tt이므로 가장 작은 자연수는 $ans이다. 따라서 답은 $ans이다.';
  final good2 = '$tt분이면 두 요금이 $b + $q × $tt = ${b + q * tt}원으로 같고, 그 뒤로는 1분마다 B가 ${p - q}원씩 덜 오르므로 $ans분부터 저렴하다. 따라서 답은 $ans이다.';
  final bad = '$b + ${q}x ≤ $a + ${p}x에서 x ≥ $tt이므로 가장 작은 자연수는 $tt이다. 따라서 답은 $tt이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('A 요금제는 기본요금 $a원에 1분당 $p원, B 요금제는 기본요금 $b원에 1분당 $q원이다. 통화 시간이 몇 분 이상이면 B 요금제가 A 요금제보다 저렴한가?', sound == 1 ? bad : good1, sound != 1, sound == 2 ? bad : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(ans)}.' : '$tt분일 때는 두 요금이 같아서 「저렴」하지 않아요. 바른 답은 ${yo(ans)}.', '「저렴 · 많다 · 넘는다」에는 등호가 없어요.', '같을 때는 저렴하지도 많지도 않으니 등호를 빼야 하고, 그래서 답이 되는 자연수가 하나 달라질 수 있어요.'));
}

ElemAdvancedItem m2IneqLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Param(r),
      1 => _lv3Count(r),
      2 => _lv3Word(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

ElemAdvancedItem _lv4Same(Random r) {
  final (a, b, c, d) = retry(() => (rnd(r, 2, 6), rnd(r, -9, 9), rnd(r, 1, 4), rnd(r, -9, 9)), ((int, int, int, int) v) => v.$1 > v.$3 && (v.$4 - v.$2) % (v.$1 - v.$3) == 0);
  final k = (d - b) ~/ (a - c);
  final (p, e) = (rnd(r, 2, 5), rnd(r, -6, 6));
  // px − A < x + e 의 해 x < (A + e)/(p − 1) = k  →  A = k(p − 1) − e
  final ans = k * (p - 1) - e;
  final ie2 = '${p}x − a < ${lin(1, e)}';
  final ae = e == 0 ? 'a' : 'a ${e < 0 ? '−' : '+'} ${e.abs()}';
  return _ans(r, '두 부등식 ${lin(a, b)} < ${lin(c, d)}, $ie2의 해가 서로 같을 때, 상수 a의 값은?', ans,
      trig('첫 부등식의 해는 x < ${yo(mn(k))}. 두 번째는 ${term(p - 1, 'x')} < $ae, x < ($ae) ÷ ${yo(p - 1)}. 경계가 같아야 하므로 $ae = ${mn(k * (p - 1))}, a = ${yo(mn(ans))}.',
          '해가 같으면 부등호 방향과 경계값이 모두 같아요. 문자가 있는 쪽은 경계를 식으로 써요.', '해가 같은 부등식은 해의 범위가 똑같아야 하니 방향과 경계값이 모두 같아야 해요.', '경계값과 그 바로 옆의 수를 넣어 부등식이 맞는지 확인해요.'));
}

ElemAdvancedItem _lv4Salt(Random r) {
  if (r.nextBool()) {
    final (p, q) = pick(r, const [(10, 8), (12, 8), (15, 10), (20, 16), (18, 12), (10, 4), (25, 20), (12, 9)]);
    final m = retry(() => rnd(r, 2, 12) * 50, (int v) => v * p % q == 0);
    final ans = m * p ~/ q - m;
    return m1Num('$p %의 소금물 $m g에 물을 더 넣어 농도가 $q % 이하가 되게 하려고 한다. 최소 몇 g의 물을 넣어야 하는가?', ans,
        trig('소금은 $m × ${qs(simp(p, 100))} = ${qs(simp(m * p, 100))} g이에요. 물 x g을 넣으면 소금 ÷ ($m + x) ≤ ${qs(simp(q, 100))}에서 ${m * p} ≤ $q($m + x), x ≥ ${yo(ans)}. 그래서 최소 $ans g이에요.',
            '물을 넣어도 소금의 양은 그대로예요. 소금의 양으로 식을 세워요.', '(소금의 양) = (소금물의 양) × {(농도)/100}이고, 물을 넣으면 소금물만 늘고 소금은 그대로예요.', '답과 그보다 하나 작은 수를 넣어 답이 조건을 처음으로 만족하는 수인지 확인해요.'));
  }
  final (p, q) = pick(r, const [(8, 10), (6, 8), (9, 12), (12, 15), (4, 5), (6, 10), (15, 20)]);
  final m = retry(() => rnd(r, 2, 12) * 50, (int v) => v * p % q == 0);
  final ans = m - m * p ~/ q;
  return m1Num('$p %의 소금물 $m g에서 물을 증발시켜 농도가 $q % 이상이 되게 하려고 한다. 최소 몇 g의 물을 증발시켜야 하는가?', ans,
      trig('소금의 양은 그대로예요. 물 x g을 증발시키면 ${m * p} ≥ $q($m − x)에서 x ≥ ${yo(ans)}. 그래서 최소 $ans g이에요.', '증발시켜도 소금의 양은 그대로예요.', '물만 날아가고 소금은 남으니 소금의 양은 그대로이고 소금물의 양만 줄어요.', '답과 그보다 하나 작은 수를 넣어 답이 조건을 처음으로 만족하는 수인지 확인해요.'));
}

String _d1(int v) => v % 10 == 0 ? mn(v ~/ 10) : '${v < 0 ? '−' : ''}${v.abs() ~/ 10}.${v.abs() % 10}';

ElemAdvancedItem _lv4Decimal(Random r) {
  return retry(() {
    final (a, b, c, d) = (rnd(r, 2, 9), rnd(r, -30, 30), rnd(r, 1, 8), rnd(r, -30, 30));
    if (a <= c || b == d || a % 10 == 0 && c % 10 == 0) return null;
    // 0.a x + b/10 ≤ 0.c x + d/10 → (a − c)x ≤ d − b
    final ie = '${_d1(a)}x ${b < 0 ? '−' : '+'} ${_d1(b.abs())} ≤ ${_d1(c)}x ${d < 0 ? '−' : '+'} ${_d1(d.abs())}';
    if (b == 0 || d == 0) return null;
    final k = simp(d - b, a - c);
    final cnt = qfloor(k);
    if (cnt < 1 || cnt > 40) return null;
    return m1Num('부등식 $ie${_bat(ie, '을', '를')} 만족하는 자연수 x의 개수는?', cnt,
        trig('양변에 10을 곱하면 ${lin(a, b)} ≤ ${lin(c, d)}, ${term(a - c, 'x')} ≤ ${m2Raseo(mn(d - b))} x ≤ ${yo(qs(k))}. 자연수 x는 $cnt개예요.',
            '소수 계수는 10의 거듭제곱을 곱해 정수로 바꾼 뒤 풀어요. 모든 항에 빠짐없이 곱해요.', '양수를 곱하면 부등호 방향이 그대로라서 10의 거듭제곱을 곱해 정수 계수로 바꿔도 해가 같아요.'));
  }, (ElemAdvancedItem? v) => v != null)!;
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt mk(bool t) {
    final neg = r.nextBool(), k = rnd(r, 1, 6);
    final op = pick(r, const ['<', '>']);
    final real = neg ? _flip[op]! : op;
    final shown = t ? real : _flip[real]!;
    return (text: 'a ${neg ? '<' : '>'} 0일 때, x에 대한 부등식 ax $op ${k == 1 ? 'a' : '${k}a'}의 해는 x $shown $k이다.', truth: t,
        why: '${neg ? '음수' : '양수'} a로 나누면 부등호가 ${neg ? '바뀌어' : '그대로라'} 해는 x $real ${yo(k)}');
  }

  return m1Hap('다음에 대하여', _uniq(r, [mk, mk, mk]), '문자로 나눌 때는 그 문자의 부호를 먼저 확인해요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (p, q) = pick(r, const [(10, 8), (12, 8), (15, 10), (20, 16), (18, 12), (10, 4), (25, 20), (12, 9)]);
  final m = retry(() => rnd(r, 2, 12) * 50, (int v) => v * p % q == 0);
  final ans = m * p ~/ q - m, bad = m * p ~/ q;
  final good1 = '물 x g을 넣으면 ${m * p} ≤ $q($m + x)이므로 x ≥ $ans이다. 따라서 답은 $ans이다.';
  final good2 = '농도가 $q %가 되는 전체 소금물은 ${m * p} ÷ $q = $bad g이므로 넣을 물은 $bad − $m = $ans g 이상이다. 따라서 답은 $ans이다.';
  final badS = '물 x g만 생각하여 ${m * p} ≤ ${q}x로 놓으면 x ≥ $bad이다. 따라서 답은 $bad이다.';
  final sound = rnd(r, 0, 2);
  return m1Compare('$p %의 소금물 $m g에 물을 더 넣어 농도가 $q % 이하가 되게 하려고 한다. 최소 몇 g의 물을 넣어야 하는가?', sound == 1 ? badS : good1, sound != 1, sound == 2 ? badS : good2, sound != 2, '$ans',
      trig(sound == 0 ? '두 풀이 모두 맞아요. 답은 ${yo(ans)}.' : '농도의 분모는 넣은 물이 아니라 ${yo('전체 소금물($m + x)')}. 바른 답은 ${yo(ans)}.', '농도 = 소금 ÷ 전체 소금물이에요.', '농도는 소금이 전체 소금물에서 차지하는 비율이라 분모에 물이 아니라 소금물 전체가 들어가요.'));
}

ElemAdvancedItem m2IneqLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Same(r),
      1 => _lv4Salt(r),
      2 => _lv4Decimal(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m2IneqLadder = ElemAdvancedLadder(
  unitId: 'm2-ineq',
  treeId: '중2-부등식-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '부등식의 해 · 식의 값의 범위 · 개수와 저금 활용',
      summary: '일차부등식을 풀어 정수 해를 찾고, 범위가 주어진 식의 값의 범위를 구하고, 개수 · 저금 문제를 부등식으로 풀어요.',
      typeTitles: const ['부등식의 정수 해', '식의 값의 범위', '개수 · 저금 활용', '〈보기〉 부등식의 성질', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m2IneqLv2,
      guideSource: m2IneqGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '해가 주어진 부등식 · 자연수 해의 개수 · 요금과 입장료',
      summary: '해에서 상수를 거꾸로 찾고, 자연수 해의 개수 조건으로 상수의 범위를 구하고, 요금제와 단체 입장 문제를 풀어요.',
      typeTitles: const ['해가 주어질 때 상수', '자연수 해의 개수 조건', '요금제 · 단체 입장', '〈보기〉 범위와 해', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m2IneqLv3,
      guideSource: m2IneqGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '해가 같은 부등식 · 농도 · 소수 계수',
      summary: '두 부등식의 해가 같을 조건, 소금물의 농도, 소수 계수 부등식, 문자 계수 부등식의 해를 다뤄요.',
      typeTitles: const ['해가 같은 두 부등식', '농도 활용', '소수 계수 부등식', '〈보기〉 문자 계수', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m2IneqLv4,
      guideSource: m2IneqGuideLv4,
    ),
  ],
);
