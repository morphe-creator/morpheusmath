/// 중3 「제곱근과 실수」(대단원 `m3-root`, 저장 기준 `중3-제곱근-01`) 심화 사다리 Lv 2~4.
///
/// - Lv 2 응용: 근호가 자연수가 될 조건, 근호 안이 빼기인 경우의 개수, 제곱근 사이의 자연수, 〈보기〉(제곱근의 뜻과 성질), 풀이 비교(0을 넣는 실수).
/// - Lv 3 심화: 절댓값처럼 쓰는 √{a²}, 정수 부분과 소수 부분, 세 수의 대소, 〈보기〉(성질 · 정수 부분 · 대소), 풀이 비교(빼기의 정수 부분).
/// - Lv 4 최상위: 두 자리 자연수 조건, 정수 부분의 합, 두 근호가 모두 자연수, 〈보기〉(조건 · 합 · 개수), 풀이 비교(1을 빠뜨린 경우).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/m3_root_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';

const List<int> _sqFree = [2, 3, 5, 6, 7, 10, 11, 13, 14, 15, 17, 19, 21, 22, 23, 26, 29, 30];

/// 제곱인수를 가진 수 n = k² × s.
(int, int, int) _sqNum(Random r) {
  final (s, k) = retry(() => (pick(r, const [2, 3, 5, 6, 7, 10, 11, 14, 15]), pick(r, const [2, 3, 4, 5, 6])), ((int, int) v) => gcd(v.$1, v.$2) == 1);
  return (k * k * s, k, s);
}

String _squares(int k) => k <= 3 ? [for (var i = 1; i <= k; i++) i * i].join(', ') : '1, 4, …, ${k * k}';

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Nat(Random r) {
  final (n, k, s) = _sqNum(r);
  if (r.nextBool()) {
    return m1Num('${m3I('√{${n}x}')} 자연수가 되도록 하는 가장 작은 자연수 x의 값은?', s,
        trig('$n = $k² × ${m3Raseo(s)} 근호 안이 제곱수가 되려면 ${m3Eul(s)} 곱해야 해서 x = ${m3Yo(s)}. 그러면 √{${n * s}} = ${m3Yo(k * s)}.', '근호 안을 소인수분해해서 지수가 홀수인 소인수를 짝수로 맞춰요.', '√{A}가 자연수이려면 A가 제곱수여야 하고, 제곱수는 모든 소인수의 지수가 짝수예요.'));
  }
  return m1Num('${m3I('√{{$n/x}}')} 자연수가 되도록 하는 가장 작은 자연수 x의 값은?', s,
      trig('$n = $k² × ${m3Raseo(s)} ${m3I('{$n/x}')} 제곱수가 되는 가장 작은 x는 ${m3Yo(s)}. 이때 √{${k * k}} = ${m3Yo(k)}.', '나누는 경우에는 지수가 홀수인 소인수로 나누어 제곱수를 남겨요.', '지수가 홀수인 소인수로 나누면 남은 수의 지수가 모두 짝수가 되어 제곱수가 남아요.'));
}

ElemAdvancedItem _lv2Cnt(Random r) {
  final n = rnd(r, 20, 150), k = m3Isqrt(n - 1);
  return m1Num('${m3I('√{$n − x}')} 자연수가 되도록 하는 자연수 x의 개수는?', k,
      trig('$n − x는 $n보다 작은 제곱수 ${_squares(k)} 중 하나여야 해요. 0이면 √{0} = 0이라 자연수가 아니어서 $k개예요.', '근호 안이 될 수 있는 제곱수를 1부터 차례로 늘어놓아요.', '근호 안이 제곱수일 때만 자연수가 되니, 근호 안이 될 수 있는 제곱수를 차례로 늘어놓으면 빠짐없이 셀 수 있어요.'));
}

ElemAdvancedItem _lv2Between(Random r) {
  final a = rnd(r, 2, 9), b = a + rnd(r, 1, 3);
  if (r.nextBool()) {
    final v = b * b - a * a - 1;
    return m1Num('${m3Eul('$a < √{x} < $b')} 만족하는 자연수 x의 개수는?', v,
        trig('각 변을 제곱하면 ${m3Yo('${a * a} < x < ${b * b}')}. ${m3Raseo('x = ${a * a + 1}, …, ${b * b - 1}')} $v개예요.', '양수끼리는 제곱해도 대소가 그대로예요.', '두 양수 a, b에서 a가 b보다 작으면 a²도 b²보다 작아서 제곱해도 크기 순서가 그대로예요.'));
  }
  final (p, q) = retry(() => (rnd(r, 2, 120), rnd(r, 7, 200)), ((int, int) w) => !m3IsSq(w.$1) && !m3IsSq(w.$2) && m3Isqrt(w.$2) - m3Isqrt(w.$1) >= 1);
  final lo = m3Isqrt(p) + 1, hi = m3Isqrt(q), v = hi - lo + 1;
  return m1Num('√{$p}보다 크고 √{$q}보다 작은 자연수의 개수는?', v,
      trig('자연수 k에 대하여 $p < k² < ${m3Raseo(q)} ${lo == hi ? 'k = ${m3Yo(lo)}' : 'k는 $lo부터 $hi까지예요'}. 그래서 $v개예요.', '제곱근의 대소는 제곱한 수의 대소로 바꿔 봐요.', '양수끼리는 제곱해도 순서가 같아서 √{p} < k를 p < k²으로 바꿔 생각할 수 있어요.'));
}

ElemAdvancedItem _lv2Hap(Random r) {
  HapStmt rat(bool t) {
    final irr = r.nextBool();
    final n = irr == t ? retry(() => rnd(r, 2, 200), (int v) => !m3IsSq(v)) : pow(rnd(r, 2, 14), 2).toInt();
    final real = !m3IsSq(n);
    return (text: '${m3Eun('√{$n}')} ${irr ? '무리수' : '유리수'}이다.', truth: irr == real, why: real ? '${m3Eun(n)} 제곱수가 아니라서 ${m3Eun('√{$n}')} 무리수예요' : '√{$n} = ${m3Raseo(m3Isqrt(n))} 유리수예요');
  }

  HapStmt sq(bool t) {
    if (r.nextBool()) {
      final k = rnd(r, 2, 9);
      return (text: '√{(−$k)²} = ${t ? '$k' : '−$k'}이다.', truth: t, why: '√{(−$k)²} = √{${k * k}} = ${m3Raseo(k)} 양수예요');
    }
    final m = retry(() => rnd(r, 2, 30), (int v) => !m3IsSq(v));
    return (text: '(−√{$m})² = ${t ? '$m' : '−$m'}이다.', truth: t, why: '음수를 제곱하면 양수라서 (−√{$m})² = ${m3Yo(m)}');
  }

  HapStmt bet(bool t) {
    final p = retry(() => rnd(r, 2, 60), (int v) => !m3IsSq(v)), q = retry(() => p + rnd(r, 10, 90), (int v) => !m3IsSq(v));
    final c = m3Isqrt(q) - m3Isqrt(p);
    final shown = t ? c : (r.nextBool() ? c + 1 : max(c - 1, 0) == c ? c + 2 : c - 1);
    return (text: '${m3Wa('√{$p}')} √{$q} 사이에 있는 자연수는 $shown개이다.', truth: t, why: '$p < k² < $q인 자연수 k는 ${m3Isqrt(p) + 1}부터 ${m3Isqrt(q)}까지 $c개예요');
  }

  return m1Hap('제곱근에 대하여', m3Uniq(r, [rat, sq, bet]), '근호 안이 제곱수인지, 근호 밖의 부호는 무엇인지 먼저 봐요.');
}

ElemAdvancedItem _lv2Compare(Random r) {
  final n = rnd(r, 30, 160), k = m3Isqrt(n - 1);
  return m3Compare(
      r,
      '${m3I('√{$n − x}')} 자연수가 되도록 하는 자연수 x의 개수는?',
      '$n − x는 $n보다 작은 제곱수 ${_squares(k)} 중 하나이므로 개수는 $k이다. 따라서 답은 $k이다.',
      'x = $n − 1, $n − 4, …, $n − ${k * k}이므로 x는 $k개다. 따라서 답은 $k이다.',
      '$n − x가 0, 1, 4, …, ${m3I(k * k)} 될 수 있으므로 x는 ${k + 1}개다. 따라서 답은 ${k + 1}이다.',
      '$k',
      (s) => trig(s == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(k)}.' : '$n − x = 0이면 √{0} = 0이라 자연수가 아니에요. 바른 답은 ${m3Yo(k)}.', '0은 자연수가 아니라서 근호 안이 0인 경우는 빼요.', '√{0} = 0이고 0은 자연수가 아니라서 근호 안이 0인 경우는 세지 않아요.'));
}

ElemAdvancedItem m3RootLv2(Random r, int i) => switch (i % 5) {
      0 => _lv2Nat(r),
      1 => _lv2Cnt(r),
      2 => _lv2Between(r),
      3 => _lv2Hap(r),
      _ => _lv2Compare(r),
    };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Abs(Random r) {
  final p = rnd(r, 1, 6), q = rnd(r, 1, 6);
  final e1 = '√{${m3Lin(p, 'a')}²}', e2 = '√{${m3Lin(-q, 'a')}²}';
  if (r.nextBool()) {
    final v = p + q;
    return m1Num('−$p < a < $q일 때, $e1 + ${m3Eul(e2)} 간단히 하면?', v,
        trig('a + $p > 0, a − $q < 0이라서 $e1 = a + $p, $e2 = −(a − $q) = $q − a예요. 더하면 ${m3Yo(v)}.', '√{A²}은 A의 부호를 보고 A 또는 −A로 바꿔요.', '근호 기호는 0 이상의 제곱근만 뜻해서 √{A²}은 A가 음수일 때 −A가 돼요.'));
  }
  final ans = lin(2, p - q, 'a');
  return m1Choice(r, '−$p < a < $q일 때, $e1 − ${m3Eul(e2)} 간단히 하면?', ans, [lin(2, p + q, 'a'), lin(-2, p + q, 'a'), '${p + q}', lin(2, q - p, 'a'), lin(0, p - q, 'a'), lin(-2, q - p, 'a')].where((w) => w != ans),
      trig('a + $p > 0이라 $e1 = a + $p이고, a − $q < 0이라 $e2 = $q − a예요. (a + $p) − ($q − a) = ${m3Yo(ans)}.', '근호를 벗길 때는 안쪽 식의 부호를 먼저 정해요.', '√{A²}은 |A|와 같아서 안쪽 식의 부호를 알아야 근호를 벗길 수 있어요.'));
}

ElemAdvancedItem _lv3Part(Random r) {
  final n = pick(r, _sqFree), a = m3Isqrt(n);
  final rootN = Sd(qn(0), qn(1), n);
  if (r.nextBool()) {
    final v = Sd.i(2 * a) - rootN;
    return m3SdChoice(r, '√{$n}의 정수 부분을 a, 소수 부분을 b라 할 때, a − b의 값은?', v, [Sd.i(a) - rootN, rootN - Sd.i(2 * a), Sd.i(a + 1) - rootN],
        trig('$a < √{$n} < ${m3Raseo(a + 1)} a = $a, b = √{$n} − ${m3Yo(a)}. a − b = $a − (√{$n} − $a) = ${m3Yo(m3Sd(v))}.', '소수 부분 = (그 수) − (정수 부분)이에요.', '수는 정수 부분과 소수 부분의 합이라 소수 부분 = (그 수) − (정수 부분)이고, 0 이상 1 미만이어야 해요.'));
  }
  final v = rootN.scale(qn(2)) - Sd.i(a);
  return m3SdChoice(r, '√{$n}의 정수 부분을 a, 소수 부분을 b라 할 때, a + 2b의 값은?', v, [rootN - Sd.i(a), rootN.scale(qn(2)) - Sd.i(2 * a), rootN + Sd.i(a)],
      trig('$a < √{$n} < ${m3Raseo(a + 1)} a = $a, b = √{$n} − ${m3Yo(a)}. a + 2b = $a + 2√{$n} − ${2 * a} = ${m3Yo(m3Sd(v))}.', '소수 부분 b는 √{$n} − (정수 부분)으로 바꿔 넣어요.', '소수 부분을 근호식으로 바꿔 넣으면 곱셈 공식으로 근호가 정리되는 식이 생겨요.'));
}

/// 대소 문제에 쓰는 수: (글, 제곱한 값).
(String, int) _form(Random r, int kind) {
  switch (kind) {
    case 0:
      final p = rnd(r, 2, 5), q = pick(r, const [2, 3, 5, 6, 7]);
      return ('$p√{$q}', p * p * q);
    case 1:
      final n = retry(() => rnd(r, 8, 80), (int v) => !m3IsSq(v));
      return ('√{$n}', n);
    default:
      final m = rnd(r, 3, 9);
      return ('$m', m * m);
  }
}

ElemAdvancedItem _lv3Order(Random r) {
  final vs = retry(() => [_form(r, 0), _form(r, 1), _form(r, 2)]..shuffle(r), (List<(String, int)> v) {
    final s = v.map((e) => e.$2).toList();
    return s.toSet().length == 3 && (s.reduce(max) - s.reduce(min)) <= 40;
  });
  const names = ['A', 'B', 'C'];
  final order = [0, 1, 2]..sort((x, y) => vs[x].$2.compareTo(vs[y].$2));
  String txt(List<int> o) => o.map((k) => names[k]).join(' < ');
  final ans = txt(order);
  final perms = [
    [0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0],
  ].map(txt).where((t) => t != ans).toList()
    ..shuffle(r);
  return m1Choice(r, '세 수 A = ${vs[0].$1}, B = ${vs[1].$1}, C = ${m3Eul(vs[2].$1)} 크기가 작은 것부터 늘어놓은 것으로 옳은 것은?', ans, perms,
      trig('모두 양수라서 제곱해 비교해요. A² = ${vs[0].$2}, B² = ${vs[1].$2}, C² = ${m3Raseo(vs[2].$2)} ${m3Yo(ans)}.', '양수의 대소는 제곱한 값의 대소와 같아요. a√{b}는 √{a²b}로 바꿔요.', '양수끼리는 제곱의 크기 순서가 원래 순서와 같고, a√{b} = √{a²b}로 근호 안에 넣으면 같은 모양으로 비교할 수 있어요.'));
}

ElemAdvancedItem _lv3Hap(Random r) {
  HapStmt part(bool t) {
    final n = retry(() => rnd(r, 5, 150), (int v) => !m3IsSq(v)), a = m3Isqrt(n);
    final shown = t ? a : (r.nextBool() ? a + 1 : a - 1);
    return (text: '√{$n}의 정수 부분은 $shown이다.', truth: t, why: '${a * a} < $n < ${m3Raseo((a + 1) * (a + 1))} 정수 부분은 ${m3Yo(a)}');
  }

  HapStmt sign(bool t) {
    if (r.nextBool()) {
      return (text: 'a < 0일 때 √{a²} = ${t ? '−a' : 'a'}이다.', truth: t, why: 'a < 0이면 √{a²} = −a예요');
    }
    return (text: 'a > 0일 때 √{(−a)²} = ${t ? 'a' : '−a'}이다.', truth: t, why: '√{(−a)²} = √{a²}이고 a > 0이라서 a예요');
  }

  HapStmt cmp(bool t) {
    final p = rnd(r, 2, 5), q = pick(r, const [2, 3, 5, 6, 7]), v = p * p * q;
    final d = rnd(r, 1, 6) * (r.nextBool() ? 1 : -1);
    final n = v + d;
    final real = v < n;
    final useLess = real == t;
    return (text: '$p√{$q} ${useLess ? '<' : '>'} √{$n}이다.', truth: t, why: '$p√{$q} = √{$v}이고 $v ${real ? '<' : '>'} ${m3Yo(n)}');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [part, sign, cmp]), '정수 부분은 사이에 있는 두 제곱수로, 대소는 제곱해서 판단해요.');
}

ElemAdvancedItem _lv3Compare(Random r) {
  final n = pick(r, const [2, 3, 5, 6, 7, 10, 11, 13, 14, 15]), a = m3Isqrt(n), k = a + rnd(r, 2, 4), m = k - a - 1;
  final right = m3Sd(Sd.i(a + 1) - Sd(qn(0), qn(1), n));
  final bad = m3Sd(Sd.i(a) - Sd(qn(0), qn(1), n));
  return m3Compare(
      r,
      '$k − √{$n}의 소수 부분은?',
      '$a < √{$n} < ${a + 1}이므로 $m < $k − √{$n} < ${m + 1}이고 정수 부분은 $m이다. 소수 부분은 ($k − √{$n}) − $m = $right이다. 따라서 답은 $right이다.',
      '−${a + 1} < −√{$n} < −$a에서 $k − √{$n}의 정수 부분은 $m이므로 소수 부분은 $k − √{$n} − $m = $right이다. 따라서 답은 $right이다.',
      '√{$n}의 정수 부분이 $a이므로 $k − √{$n}의 정수 부분은 ${k - a}이고 소수 부분은 ($k − √{$n}) − ${k - a} = $bad이다. 따라서 답은 $bad이다.',
      right,
      (s) => trig(s == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(right)}.' : '${m3Eun('−√{$n}')} ${m3Wa('−${a + 1}')} −$a 사이라서 $k − √{$n}의 정수 부분은 ${m3I(k - a)} 아니라 ${m3Yo(m)}. 바른 답은 ${m3Yo(right)}.', '빼는 수가 무리수이면 부등식 전체에 −를 곱해 범위를 다시 정해요.', '부등식에 −를 곱하면 순서가 뒤집혀서 범위의 양 끝이 바뀌어요.'));
}

ElemAdvancedItem m3RootLv3(Random r, int i) => switch (i % 5) {
      0 => _lv3Abs(r),
      1 => _lv3Part(r),
      2 => _lv3Order(r),
      3 => _lv3Hap(r),
      _ => _lv3Compare(r),
    };

// ───────────────────────── Lv 4 ─────────────────────────

List<int> _twoDigit(int s) => [for (var m = 1; s * m * m <= 99; m++) if (s * m * m >= 10) s * m * m];

ElemAdvancedItem _lv4Two(Random r) {
  final (a, s) = retry(() {
    final s0 = pick(r, const [2, 3, 5, 6, 7, 10, 11, 13]), k = pick(r, const [2, 3, 4, 6]);
    return (s0 * k * k, s0);
  }, ((int, int) v) => _twoDigit(v.$2).length >= 2);
  final ns = _twoDigit(s);
  if (r.nextBool()) {
    return m1Num('${m3I('√{${a}n}')} 자연수가 되도록 하는 두 자리 자연수 n의 개수는?', ns.length,
        trig('$a = ${facText(a)}에서 제곱이 아닌 부분은 ${m3Raseo(s)} n = $s × (제곱수)여야 해요. 두 자리는 ${m1Ro(ns.join(', '))} ${ns.length}개예요.', 'n은 (모자란 소인수) × (제곱수) 꼴이에요.', '부족한 소인수를 채워 제곱수를 만든 뒤에도 제곱수를 더 곱하면 여전히 제곱수라서 n은 그런 꼴이 돼요.'));
  }
  final v = ns.fold<int>(0, (x, y) => x + y);
  return m1Num('${m3I('√{${a}n}')} 자연수가 되도록 하는 두 자리 자연수 n의 값을 모두 더하면?', v,
      trig('$a = ${m3Raseo(facText(a))} n = $s × (제곱수)예요. 두 자리는 ${ns.join(', ')}이고 합은 ${m3Yo(v)}.', 'n은 (모자란 소인수) × (제곱수) 꼴이에요.', '부족한 소인수를 채워 제곱수를 만든 뒤에도 제곱수를 더 곱하면 여전히 제곱수라서 n은 그런 꼴이 돼요.'));
}

int _floorSum(int n) => [for (var x = 1; x <= n; x++) m3Isqrt(x)].fold(0, (a, b) => a + b);

ElemAdvancedItem _lv4Floor(Random r) {
  final n = rnd(r, 10, 60), v = _floorSum(n);
  final k = m3Isqrt(n);
  return m1Num('자연수 x에 대하여 √{x}의 정수 부분을 f(x)라 할 때, f(1) + f(2) + … + f($n)의 값은?', v,
      trig('f(x) = j인 x는 j²부터 (j + 1)² − 1까지 (2j + 1)개예요. ${m3Eun('j = 1, …, ${k - 1}')} 모두 채우고, j = ${m3Eun(k)} ${k * k}부터 $n까지 ${n - k * k + 1}개라서 합은 ${m3Yo(v)}.', '정수 부분이 같은 x를 묶어 (값) × (개수)로 더해요.', '정수 부분이 j인 x는 j² 이상 (j + 1)² 미만이라서 2j + 1개씩 묶이고, (값) × (개수)로 한 번에 더할 수 있어요.'));
}

List<int> _both(int a, int b) => [for (var x = 1; x < b; x++) if (m3IsSq(a + x) && m3IsSq(b - x)) x];

ElemAdvancedItem _lv4Both(Random r) {
  final (a, b) = retry(() => (rnd(r, 1, 30), rnd(r, 40, 150)), ((int, int) v) {
    final s = _both(v.$1, v.$2);
    return s.isNotEmpty && s.length <= 3;
  });
  final xs = _both(a, b), v = xs.fold<int>(0, (p, q) => p + q);
  return m1Num('${m3Wa('√{$a + x}')} ${m3I('√{$b − x}')} 모두 자연수가 되도록 하는 자연수 x의 값을 모두 더하면?', v,
      trig('$a + x와 $b − x가 모두 제곱수이고 두 수의 합은 ${m3Yo(a + b)}. ${xs.length == 1 ? '이를 만족하는 x는 ${m3Yo(v)}' : '이를 만족하는 x는 ${xs.join(', ')}이고 합은 ${m3Yo(v)}'}.', '두 근호 안의 합이 일정하니 합이 그 값이 되는 두 제곱수를 찾아요.', '두 근호 안의 수를 더하면 x가 지워져 일정한 값이 되니, 합이 그 값인 두 제곱수 쌍을 찾으면 돼요.'));
}

ElemAdvancedItem _lv4Hap(Random r) {
  HapStmt small(bool t) {
    final (a, k, s) = _sqNum(r);
    final shown = t ? s : (r.nextBool() ? s * 4 : a);
    return (text: '${m3I('√{${a}n}')} 자연수가 되도록 하는 가장 작은 자연수 n은 $shown이다.', truth: t, why: '$a = $k² × ${m3Raseo(s)} 가장 작은 n은 ${m3Yo(s)}');
  }

  HapStmt fsum(bool t) {
    final n = rnd(r, 8, 40), v = _floorSum(n);
    return (text: '√{x}의 정수 부분을 f(x)라 하면 f(1) + f(2) + … + f($n) = ${t ? v : v + rnd(r, 1, 3)}이다.', truth: t, why: '정수 부분이 같은 것끼리 묶으면 합은 ${m3Yo(v)}');
  }

  HapStmt cnt(bool t) {
    final k = rnd(r, 3, 9), c = k * k - 1;
    return (text: '${m3Eul('√{x} < $k')} 만족하는 자연수 x는 ${t ? c : (r.nextBool() ? c + 1 : c - 1)}개이다.', truth: t, why: 'x < ${k * k}인 자연수는 $c개예요');
  }

  return m1Hap('다음에 대하여', m3Uniq(r, [small, fsum, cnt]), '근호 안을 제곱수로 만들거나, 제곱해서 범위로 바꿔 세요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (s, k) = retry(() => (pick(r, const [2, 3, 5, 6, 7, 10]), pick(r, const [4, 6, 8, 9, 10, 12])), ((int, int) v) => ndiv(v.$2) >= 3);
  final a = s * k * k;
  final ms = [for (var m = 1; m <= k; m++) if (k % m == 0) m];
  final c = ms.length;
  final sqs = ms.map((m) => m * m).join(', ');
  final sqs2 = ms.skip(1).map((m) => m * m).join(', ');
  return m3Compare(
      r,
      '${m3I('√{{$a/x}}')} 자연수가 되도록 하는 자연수 x의 개수는?',
      '${m3I('{$a/x}')} 될 수 있는 제곱수는 $a의 약수 중 ${m1Ro(sqs)} $c개이고 x = $a ÷ (그 수)이다. 따라서 답은 $c이다.',
      '$a = $s × $k²이므로 m²이 $a의 약수가 되는 자연수 m은 $k의 약수이고 그 개수는 $c이다. 따라서 답은 $c이다.',
      'x는 $a보다 작아야 하므로 ${m3I('{$a/x}')} 될 수 있는 제곱수는 ${m1Ro(sqs2)} ${c - 1}개이다. 따라서 답은 ${c - 1}이다.',
      '$c',
      (sd) => trig(sd == 0 ? '두 풀이 모두 맞아요. 답은 ${m3Yo(c)}.' : 'x = ${m3Myeon(a)} √{1} = 1도 자연수예요. 제곱수 1을 빠뜨리면 안 돼서 바른 답은 ${m3Yo(c)}.', '1도 제곱수예요. x가 근호 안의 수 자체인 경우도 세요.', '1 = 1²도 제곱수이고, 근호 안의 수 자체로 나누어 1이 되는 경우도 자연수가 되니 함께 세야 해요.'));
}

ElemAdvancedItem m3RootLv4(Random r, int i) => switch (i % 5) {
      0 => _lv4Two(r),
      1 => _lv4Floor(r),
      2 => _lv4Both(r),
      3 => _lv4Hap(r),
      _ => _lv4Compare(r),
    };

final ElemAdvancedLadder m3RootLadder = ElemAdvancedLadder(
  unitId: 'm3-root',
  treeId: '중3-제곱근-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '근호가 자연수가 될 조건 · 제곱근 사이의 수',
      summary: '근호 안을 제곱수로 만드는 수를 찾고, 근호 안이 빼기일 때의 개수와 제곱근 사이의 자연수를 세요.',
      typeTitles: const ['근호가 자연수가 될 조건', '근호 안이 빼기인 경우의 개수', '제곱근 사이의 자연수', '〈보기〉 제곱근의 뜻과 성질', '풀이 1 vs 풀이 2'],
      seconds: 80,
      gen: m3RootLv2,
      guideSource: m3RootGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '√{a²}의 성질 · 정수 부분과 소수 부분 · 대소',
      summary: '부호를 보고 √{A²}을 벗기고, 무리수의 정수 부분과 소수 부분을 구하며, 제곱해서 크기를 비교해요.',
      typeTitles: const ['√{A²} 간단히 하기', '정수 부분과 소수 부분', '세 수의 대소', '〈보기〉 성질 · 정수 부분 · 대소', '풀이 1 vs 풀이 2'],
      seconds: 100,
      gen: m3RootLv3,
      guideSource: m3RootGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '조건을 만족하는 수 · 정수 부분의 합',
      summary: '두 자리 자연수 조건과 두 근호가 함께 자연수가 되는 조건을 풀고, 정수 부분을 묶어서 더해요.',
      typeTitles: const ['두 자리 자연수 조건', '정수 부분의 합', '두 근호가 모두 자연수', '〈보기〉 조건 · 합 · 개수', '풀이 1 vs 풀이 2'],
      seconds: 120,
      gen: m3RootLv4,
      guideSource: m3RootGuideLv4,
    ),
  ],
);
