import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-23-1 함수의 정의 [심화]
const _t1 = 'adv_piece_fn';
const _t2 = 'adv_dom_range_coeff';
const _t3 = 'adv_cond_fn_count';
const _t4 = 'adv_disc_still_fn';
const _t5 = 'adv_boundary_include';
const _dom = '정의역과 공역이 모두 실수 전체의 집합인';

final GenCheck _chk = GenCheck();

// ───────── 유형 1. 구간식이 함수가 될 조건 ─────────

List<int> _fnA(int Function(int a) lo, int p1, int q1, int p2, int q2) => [
  for (var a = -40; a <= 40; a++)
    if (isFunctionOnR([
      Piece((x) => x < a, (x) => p1 * x + q1.toDouble()),
      Piece((x) => x >= lo(a), (x) => p2 * x + q2.toDouble()),
    ]))
      a,
];

GenItem? _t1Boundary(Random r) {
  final a0 = rI(r, -4, 6);
  final m = pk(r, [2, 3, -1, -2, 4]);
  final d = a0 * (1 - m);
  final p1 = zI(r, -3, 3), q1 = rI(r, -6, 6), p2 = zI(r, -3, 3), q2 = rI(r, -8, 9);
  if (p1 == p2 && q1 == q2) return null;
  final bnd = '${tS(m, 'a')}${d == 0 ? '' : sS(d)}';
  final found = _fnA((a) => m * a + d, p1, q1, p2, q2);
  _chk.ok(found.length == 1 && found.first == a0, true);
  return numI(
    r,
    _t1,
    'boundary',
    '$_dom y=${linS(p1, q1)} (x<a), y=${linS(p2, q2)} (x≥$bnd)가 함수가 되도록 하는 a의 값은?',
    a0,
    [a0 + 1, a0 - 1, d, 2 * a0, -a0],
    '두 구간 사이가 비어도 안 되고 겹쳐도 안 돼. 경계가 같아야 해.',
    '경계가 같아야 하니까 a=$bnd에서 a=${nS(a0)}이야. 두 식의 값이 같은지는 따질 필요가 없어.',
  );
}

GenItem? _t1Junction(Random r) {
  final t = pk(r, [1, 2, 3, -1, -2]);
  final s = pk(r, [-1, 1]);
  final b = rI(r, -2, 2);
  final c = rI(r, -4, 5);
  final a0 = zI(r, -4, 5);
  final qv = s * t * t + b * t + c;
  final d = qv - a0 * t;
  if (d.abs() > 9) return null;
  final found = [
    for (var a = -40; a <= 40; a++)
      if (isFunctionOnR([
        Piece((x) => x <= t, (x) => s * x * x + b * x + c.toDouble()),
        Piece((x) => x >= t, (x) => a * x + d.toDouble()),
      ]))
        a,
  ];
  _chk.ok(found.length == 1 && found.first == a0, true);
  final u = t + rI(r, 1, 3);
  final fu = a0 * u + d;
  return numI(
    r,
    _t1,
    'junction',
    'f(x)=${quadS(s, b, c)} (x≤${nS(t)}), f(x)=ax${d == 0 ? '' : sS(d)} (x≥${nS(t)})가 $_dom 함수일 때, f(${nS(u)})의 값은?',
    fu,
    [fu + 1, fu - 1, fu + a0, -fu, a0 * u],
    '두 구간이 x=${nS(t)} 한 점에서 겹치니까 그 점에서 y값이 같아야 해.',
    'x=${nS(t)}에서 ${nS(qv)}=${nS(a0 * t)}${d == 0 ? '' : sS(d)}이니까 a=${nS(a0)}이야. f(${nS(u)})=${nS(fu)}이야.',
  );
}

GenItem? _t1QuadRoots(Random r) {
  final b = rI(r, -6, 6);
  final r1 = rI(r, -6, 5);
  final r2 = r1 + rI(r, 1, 8);
  final m = b + r1 + r2;
  final k = -r1 * r2;
  final found = [
    for (var a = -40; a <= 40; a++)
      if (isFunctionOnR([
        Piece((x) => x <= a, (x) => x * x + b * x),
        Piece((x) => x >= a, (x) => m * x + k.toDouble()),
      ]))
        a,
  ];
  _chk.ok(found.length == 2 && found.contains(r1) && found.contains(r2), true);
  if (found.length != 2) return null;
  final ask = r.nextInt(3);
  final sum = found[0] + found[1], prod = found[0] * found[1], big = found.last;
  final what = ask == 0 ? '모든 실수 a의 값의 합' : (ask == 1 ? '모든 실수 a의 값의 곱' : '가장 큰 실수 a의 값');
  final ans = ask == 0 ? sum : (ask == 1 ? prod : big);
  const verb = '구하시오';
  return numI(
    r,
    _t1,
    'quad_roots',
    '$_dom y=${quadS(1, b, 0)} (x≤a), y=${linS(m, k)} (x≥a)가 함수가 되도록 하는 $what을 $verb.',
    ans,
    [sum, prod, big, found.first, -sum, -prod].where((v) => v != ans).toList(),
    '두 구간이 x=a 한 점에서만 겹치니까 그 점에서 y값이 같아야 해.',
    '${quadS(1, b, 0).replaceAll('x', 'a')}=${linS(m, k).replaceAll('x', 'a')}에서 a=${nS(r1)} 또는 a=${nS(r2)}이야. ${eunNeun(what)} ${nS(ans)}이야.',
  );
}

GenItem? _t1BothAk(Random r) {
  final p = rI(r, -2, 3);
  final b = rI(r, -3, 3), c = rI(r, -4, 4);
  final m = pk(r, [2, 3, -1, -2]);
  final qv = p * p + b * p + c;
  final k0 = qv - m * p;
  if (k0.abs() > 9) return null;
  var cnt = 0;
  int? fa, fk;
  for (var a = p - 3; a <= p + 3; a++) {
    for (var k = k0 - 4; k <= k0 + 4; k++) {
      if (isFunctionOnR([
        Piece((x) => x <= a, (x) => m * x + k.toDouble()),
        Piece((x) => x >= p, (x) => x * x + b * x + c.toDouble()),
      ])) {
        cnt++;
        fa = a;
        fk = k;
      }
    }
  }
  _chk.ok(cnt == 1 && fa == p && fk == k0, true);
  final ask = r.nextInt(3);
  final what = ask == 0 ? 'a+k' : (ask == 1 ? 'k−a' : 'ak');
  final ans = ask == 0 ? p + k0 : (ask == 1 ? k0 - p : p * k0);
  return numI(
    r,
    _t1,
    'both_ak',
    'f(x)=${tS(m, 'x')}+k (x≤a), f(x)=${quadS(1, b, c)} (x≥${nS(p)})가 $_dom 함수가 되도록 하는 상수 a, k에 대하여 $what의 값은?',
    ans,
    [p + k0, k0 - p, p * k0, k0, p, -ans].where((v) => v != ans).toList(),
    'a가 ${nS(p)}보다 작으면 사이가 비고 크면 일차식과 이차식이 겹쳐. 겹침은 한 점뿐이어야 해.',
    'a=${nS(p)}이고 x=${nS(p)}에서 값이 같아야 하니까 ${nS(m * p)}+k=${nS(qv)}에서 k=${nS(k0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t1WhichFn(Random r) {
  final c = rI(r, -4, 5);
  final le = r.nextBool();
  final p1 = rI(r, -3, 3), q1 = rI(r, -6, 6), p2 = rI(r, -3, 3), q2 = rI(r, -6, 6);
  if (p1 * c + q1 == p2 * c + q2) return null;
  final good = le ? 'x>${nS(c)}' : 'x≥${nS(c)}';
  final bads = le
      ? ['x≥${nS(c)}', 'x>${nS(c - 1)}', 'x>${nS(c + 1)}', 'x≥${nS(c + 1)}']
      : ['x>${nS(c)}', 'x≥${nS(c - 1)}', 'x≥${nS(c + 1)}', 'x>${nS(c + 1)}'];
  bool fnWith(String cond) {
    final strict = cond.startsWith('x>');
    final k = c + (cond.contains(nS(c - 1)) && !cond.contains(nS(c)) ? -1 : (cond.contains(nS(c + 1)) ? 1 : 0));
    return isFunctionOnR([
      Piece((x) => le ? x <= c : x < c, (x) => p1 * x + q1.toDouble()),
      Piece((x) => strict ? x > k : x >= k, (x) => p2 * x + q2.toDouble()),
    ]);
  }
  _chk.ok(fnWith(good) && !bads.any(fnWith), true);
  return txtI(
    r,
    _t1,
    'which_fn',
    '$_dom 함수 f를 f(x)=${linS(p1, q1)} (${le ? 'x≤' : 'x<'}${nS(c)}), f(x)=${linS(p2, q2)} (□)로 나타낼 때, □에 알맞은 조건은?',
    good,
    bads,
    '왼쪽 구간의 끝과 이어지는 곳에서 y값이 비지도 둘이지도 않아야 해.',
    '$good이면 구간이 비지도 겹치지도 않아서 각 x에 y값이 하나씩이야.',
  );
}

// ───────── 유형 2. 정의역·치역으로 계수 결정 ─────────

GenItem? _t2DenomMin(Random r) {
  final lead = pk(r, [1, 1, -1]);
  final b = rI(r, -8, 8);
  final ks = [for (var k = -60; k <= 60; k++) if (denomNeverZero(lead, b, k)) k];
  if (ks.isEmpty) return null;
  final head = lead == 1 ? 'x²${xTerm(b)}+k' : '−x²${xTerm(b)}+k';
  final ans = lead == 1 ? ks.first : ks.last;
  final exp = lead == 1 ? (b * b / 4).floor() + 1 : -((b * b / 4).floor()) - 1;
  _chk.ok(ans == exp, true);
  final w = lead == 1 ? '최솟값' : '최댓값';
  return numI(
    r,
    _t2,
    'denom_min',
    'f(x)=1/($head)가 $_dom 함수가 되도록 하는 정수 k의 ${eunNeun(w)}?',
    ans,
    [ans + 1, ans - 1, (b * b / 4).round(), -ans, b * b ~/ 4],
    '모든 실수 x에서 분모가 0이 되지 않아야 해. 판별식이 0보다 작아야 해.',
    '분모의 판별식 D<0에서 k의 범위를 구하면 정수 k의 ${eunNeun(w)} ${nS(ans)}이야.',
  );
}

GenItem? _t2DenomSum(Random r) {
  final r1 = rI(r, -5, 1);
  final r2 = r1 + rI(r, 3, 8);
  final m = r1 + r2;
  final c = -r1 * r2;
  if (m == 0) return null;
  final ks = [for (var k = -30; k <= 30; k++) if (denomNeverZero(1, 2 * k, m * k + c)) k];
  _chk.ok(ks.length == r2 - r1 - 1 && ks.first == r1 + 1 && ks.last == r2 - 1, true);
  if (ks.isEmpty) return null;
  final ask = r.nextInt(3);
  final sum = ks.fold<int>(0, (a, b) => a + b);
  final ans = ask == 0 ? sum : (ask == 1 ? ks.length : ks.last);
  final what = ask == 0 ? '모든 정수 k의 값의 합' : (ask == 1 ? '정수 k의 개수' : '가장 큰 정수 k의 값');
  final den = 'x²+2kx+${tS(m, 'k')}${c == 0 ? '' : sS(c)}';
  return numI(
    r,
    _t2,
    'denom_sum',
    'f(x)=1/($den)가 $_dom 함수가 되도록 하는 ${eunNeun(what)}?',
    ans,
    [sum, ks.length, ks.last, ks.first, sum + 1, ans + 1, ans - 1],
    '분모의 판별식을 4로 나눈 값 D/4가 0보다 작아야 해.',
    'D/4=k²${sS(-m)}k${sS(-c)}<0에서 ${nS(r1)}<k<${nS(r2)}이야. ${eunNeun(what)} ${nS(ans)}이야.',
  );
}

GenItem? _t2DenomCount(Random r) {
  final c = rI(r, 2, 16);
  final bShape = r.nextBool();
  final ks = [
    for (var k = -40; k <= 40; k++) if (denomNeverZero(1, k, c)) k,
  ];
  final cnt = ks.length;
  final den = 'x²+kx+$c';
  final ask = r.nextInt(2);
  final ans = ask == 0 ? cnt : ks.last;
  final what = ask == 0 ? '정수 k의 개수' : '정수 k의 최댓값';
  if (bShape && ask == 1) return null;
  return numI(
    r,
    _t2,
    'denom_count',
    'f(x)=1/($den)가 $_dom 함수가 되도록 하는 ${eunNeun(what)}?',
    ans,
    [cnt, ks.last, cnt + 1, cnt - 1, ks.last + 1, ks.last - 1],
    '분모의 판별식 k²−${4 * c}<0이어야 해.',
    'k²<${4 * c}에서 k의 범위를 구하면 ${eunNeun(what)} ${nS(ans)}이야.',
  );
}

GenItem? _t2DenomLead(Random r) {
  final b = pk(r, [2, 3, 4, 5, 6, -2, -4, -6, 8]);
  final c = rI(r, 1, 3);
  final ks = [for (var k = 1; k <= 80; k++) if (denomNeverZero(k, b, c)) k];
  if (ks.isEmpty) return null;
  final ans = ks.first;
  final exp = (b * b / (4 * c)).floor() + 1;
  _chk.ok(ans == exp, true);
  if (ans < 2) return null;
  final den = 'kx²${xTerm(b)}+$c';
  return numI(
    r,
    _t2,
    'denom_lead',
    'f(x)=1/($den)가 $_dom 함수가 되도록 하는 자연수 k의 최솟값은?',
    ans,
    [ans + 1, ans - 1, ans + 2, b.abs(), (b * b / 4).round()],
    'k가 자연수라서 분모는 이차식이야. 판별식이 0보다 작아야 해.',
    'D=${b * b}−${4 * c}k<0에서 k>${b * b}/${4 * c}이니까 자연수 k의 최솟값은 ${nS(ans)}이야.',
  );
}

GenItem? _t2LinearCoef(Random r) {
  final p = rI(r, -4, 3);
  final q = p + rI(r, 2, 5);
  final a0 = zI(r, -5, 5);
  final b0 = rI(r, -6, 6);
  final v1 = a0 * p + b0, v2 = a0 * q + b0;
  final lo = min(v1, v2), hi = max(v1, v2);
  var cnt = 0;
  for (var a = -9; a <= 9; a++) {
    for (var b = -15; b <= 15; b++) {
      if (a == 0 || (a < 0) != (a0 < 0)) continue;
      final w1 = a * p + b, w2 = a * q + b;
      if (min(w1, w2) == lo && max(w1, w2) == hi) cnt++;
    }
  }
  _chk.ok(cnt == 1, true);
  final ask = r.nextInt(4);
  final what = ['a+b', 'a−b', 'ab', 'f(0)'][ask];
  final ans = [a0 + b0, a0 - b0, a0 * b0, b0][ask];
  final sign = a0 < 0 ? 'a<0' : 'a>0';
  return numI(
    r,
    _t2,
    'linear_coef',
    '정의역이 {x|${nS(p)}≤x≤${nS(q)}}, 치역이 {y|${nS(lo)}≤y≤${nS(hi)}}인 일차함수 f(x)=ax+b ($sign)에 대하여 $what의 값은?',
    ans,
    [a0 + b0, a0 - b0, a0 * b0, b0, -ans, a0].where((v) => v != ans).toList(),
    a0 < 0 ? 'a<0이면 감소하니까 왼쪽 끝이 최댓값이고 오른쪽 끝이 최솟값이야.' : 'a>0이면 증가하니까 왼쪽 끝이 최솟값이고 오른쪽 끝이 최댓값이야.',
    '${a0 < 0 ? 'f(${nS(p)})=${nS(hi)}, f(${nS(q)})=${nS(lo)}' : 'f(${nS(p)})=${nS(lo)}, f(${nS(q)})=${nS(hi)}'}를 풀면 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야.',
  );
}

// ───────── 유형 3. 조건부 함수의 개수 ─────────

int _countFns(int n, int m, bool Function(List<int> f) pred) {
  var c = 0;
  final f = List<int>.filled(n + 1, 1);
  final total = [for (var i = 0; i < n; i++) m].fold<int>(1, (a, b) => a * b);
  for (var code = 0; code < total; code++) {
    var v = code;
    for (var i = 1; i <= n; i++) {
      f[i] = v % m + 1;
      v ~/= m;
    }
    if (pred(f)) c++;
  }
  return c;
}

String _sets(int n, int m) =>
    'X={${[for (var i = 1; i <= n; i++) i].join(',')}}에서 Y={${[for (var i = 1; i <= m; i++) i].join(',')}}로의 함수 f';

List<int> _near(int ans, int total) => [total, ans + 1, ans - 1, ans * 2, ans + 3, ans - 3, ans ~/ 2];

GenItem? _t3FixedVal(Random r) {
  final n = rI(r, 3, 4), m = rI(r, 3, 5);
  final k = rI(r, 1, 2);
  final pos = [for (var i = 1; i <= n; i++) i]..shuffle(r);
  final conds = [for (var i = 0; i < k; i++) (pos[i], rI(r, 1, m))]
    ..sort((a, b) => a.$1.compareTo(b.$1));
  final ans = _countFns(n, m, (f) => conds.every((c) => f[c.$1] == c.$2));
  _chk.ok(ans == pow(m, n - k).toInt(), true);
  final txt = conds.map((c) => 'f(${c.$1})=${c.$2}').join(', ');
  return numI(
    r,
    _t3,
    'fixed_val',
    '${_sets(n, m)} 중 $txt인 것의 개수는?',
    ans,
    _near(ans, pow(m, n).toInt()),
    '값이 정해진 원소는 따로 두고, 나머지 원소가 몇 가지씩 대응할 수 있는지 세.',
    '정해진 원소는 1가지이고 나머지 ${n - k}개는 각각 $m가지씩이니까 ${List.filled(n - k, m).join('×')}=$ans이야.',
  );
}

GenItem? _t3Chain(Random r) {
  final m = rI(r, 3, 6);
  final perm = [1, 2, 3]..shuffle(r);
  final ops = [pk(r, ['<', '≤']), pk(r, ['<', '≤'])];
  bool okOp(String op, int a, int b) => op == '<' ? a < b : a <= b;
  final ans = _countFns(3, m, (f) => okOp(ops[0], f[perm[0]], f[perm[1]]) && okOp(ops[1], f[perm[1]], f[perm[2]]));
  if (ans == 0) return null;
  final txt = 'f(${perm[0]})${ops[0]}f(${perm[1]})${ops[1]}f(${perm[2]})';
  return numI(
    r,
    _t3,
    'ineq_chain',
    '${_sets(3, m)} 중 $txt인 것의 개수는?',
    ans,
    _near(ans, m * m * m),
    '가운데 값 f(${perm[1]})를 정해 놓고 양쪽 값이 몇 가지인지 세.',
    '가운데 값을 1부터 $m까지 바꾸어 가며 양쪽의 가짓수를 곱해 더하면 ${ans}이야.',
  );
}

GenItem? _t3Union2(Random r) {
  final n = rI(r, 3, 4), m = rI(r, 3, 5);
  final pos = [for (var i = 1; i <= n; i++) i]..shuffle(r);
  final a = (pos[0], rI(r, 1, m)), b = (pos[1], rI(r, 1, m));
  final ans = _countFns(n, m, (f) => f[a.$1] == a.$2 || f[b.$1] == b.$2);
  final one = pow(m, n - 1).toInt(), both = pow(m, n - 2).toInt();
  _chk.ok(ans == 2 * one - both, true);
  final first = a.$1 < b.$1 ? a : b, second = a.$1 < b.$1 ? b : a;
  return numI(
    r,
    _t3,
    'union2',
    '${_sets(n, m)} 중 f(${first.$1})=${first.$2} 또는 f(${second.$1})=${second.$2}인 것의 개수는?',
    ans,
    [2 * one, one, 2 * one + both, ans + 1, ans - 1, one + both],
    '두 조건 중 하나라도 성립하는 경우는 포함과 배제로 세.',
    '$one+$one−$both=$ans이야.',
  );
}

GenItem? _t3Union3(Random r) {
  final n = 4, m = rI(r, 3, 4);
  final pos = [1, 2, 3, 4]..shuffle(r);
  final cs = [for (var i = 0; i < 3; i++) (pos[i], rI(r, 1, m))]..sort((a, b) => a.$1.compareTo(b.$1));
  final ans = _countFns(n, m, (f) => cs.any((c) => f[c.$1] == c.$2));
  final none = pow(m - 1, 3).toInt() * m;
  final total = pow(m, n).toInt();
  _chk.ok(ans == total - none, true);
  return numI(
    r,
    _t3,
    'union3',
    '${_sets(n, m)} 중 ${cs.map((c) => 'f(${c.$1})=${c.$2}').join(' 또는 ')}인 것의 개수를 구하시오.',
    ans,
    [none, total, total - m, ans + m, ans - m, ans + 1],
    '“또는”이 세 개라서 여사건으로 세는 게 빨라.',
    '전체 $total개에서 세 조건이 모두 성립하지 않는 $none개를 빼면 $ans이야.',
  );
}

GenItem? _t3SumCond(Random r) {
  final m = rI(r, 4, 6);
  final form = r.nextInt(3);
  int ans;
  String txt;
  switch (form) {
    case 0:
      final c = rI(r, 1, 3);
      final others = [1, 2, 3]..remove(c);
      ans = _countFns(3, m, (f) => f[others[0]] + f[others[1]] == f[c]);
      txt = 'f(${others[0]})+f(${others[1]})=f($c)';
    case 1:
      final k = rI(r, 4, m + 3);
      ans = _countFns(3, m, (f) => f[1] + f[2] + f[3] == k);
      txt = 'f(1)+f(2)+f(3)=$k';
    default:
      final k = rI(r, 3, 2 * m - 1);
      final i = rI(r, 1, 3), j = i % 3 + 1;
      final a = min(i, j), b = max(i, j);
      ans = _countFns(3, m, (f) => f[a] + f[b] == k);
      txt = 'f($a)+f($b)=$k';
  }
  if (ans < 2) return null;
  return numI(
    r,
    _t3,
    'sum_cond',
    '${_sets(3, m)} 중 $txt인 것의 개수는?',
    ans,
    _near(ans, m * m * m),
    '식을 만족하는 함숫값의 순서쌍을 빠짐없이 세.',
    '조건을 만족하는 (함숫값의 조합)을 하나씩 세면 모두 $ans개야.',
  );
}

GenItem? _t3AllRel(Random r) {
  final n = rI(r, 3, 4), m = n + rI(r, 0, 3);
  final rel = pk(r, ['≠', '≥', '≤', '>']);
  bool ok(String op, int a, int b) => switch (op) {
    '≠' => a != b,
    '≥' => a >= b,
    '≤' => a <= b,
    _ => a > b,
  };
  final ans = _countFns(n, m, (f) {
    for (var x = 1; x <= n; x++) {
      if (!ok(rel, f[x], x)) return false;
    }
    return true;
  });
  if (ans < 2) return null;
  return numI(
    r,
    _t3,
    'all_rel',
    '${_sets(n, m)} 중 모든 x∈X에 대하여 f(x)${rel}x인 것의 개수는?',
    ans,
    _near(ans, pow(m, n).toInt()),
    'x=1, 2, …를 하나씩 보면서 f(x)가 될 수 있는 값의 개수를 세.',
    '원소마다 가능한 값의 개수를 구해 곱하면 $ans이야.',
  );
}

// ───────── 유형 4. 불연속이어도 함수인 경우 ─────────

const _optOk = '옳다. 모든 실수 x에 y값이 하나씩 정해진다';

GenItem? _t4JudgeOne(Random r) {
  final kind = pk(r, ['disj_lt', 'disj_le', 'equal', 'gap', 'over_diff']);
  final s = Scn.make(r, kind, constant: r.nextBool());
  if (s == null) return null;
  _chk.ok(s.isFn, s.brute);
  final c = nS(s.c);
  final cut = '그르다. x=$c에서 그래프가 끊어진다';
  final none = '그르다. x=$c에 대응하는 y값이 없다';
  final two = '그르다. x=$c에 대응하는 y값이 둘이다';
  final notOne = '그르다. 일대일대응이 아니다';
  final ok = s.isFn ? _optOk : (kind == 'gap' ? none : two);
  final all = [_optOk, cut, none, two, notOne];
  return txtI(
    r,
    _t4,
    'judge_one',
    '$_dom 대응 ${s.text()}에 대하여 함수인지 판단한 것으로 옳은 것은?',
    ok,
    [for (final o in all) if (o != ok) o],
    '비함수는 y값이 없거나 둘 이상일 때뿐이야. 끊어졌는지는 상관없어.',
    s.isFn ? '각 x에 y값이 하나씩 있으니까 함수야. 그래프가 끊어져도 괜찮아.' : (kind == 'gap' ? 'x=$c에 대응하는 y값이 없으니까 함수가 아니야.' : 'x=$c에 y값이 둘이니까 함수가 아니야.'),
  );
}

GenItem? _t4CountNon(Random r) {
  final items = <Scn>[];
  for (var i = 0; i < 4; i++) {
    final s = Scn.make(r, pk(r, ['disj_lt', 'disj_le', 'equal', 'gap', 'over_diff']), constant: r.nextBool());
    if (s == null) return null;
    items.add(s);
  }
  var cnt = 0;
  for (final s in items) {
    _chk.ok(s.isFn, s.brute);
    if (!s.brute) cnt++;
  }
  const names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
  return numI(
    r,
    _t4,
    'count_non',
    '$_dom 〈보기〉의 대응 중 함수가 아닌 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${names[i]}. ${items[i].text()}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '대응마다 경계의 x값에 y값이 하나씩 있는지 확인해.',
    '함수가 아닌 대응은 y값이 없거나 둘인 x가 있는 것이고 모두 $cnt개야.',
    min: 0,
  );
}

GenItem? _t4EvalJump(Random r) {
  final s = Scn.make(r, pk(r, ['disj_lt', 'disj_le']), constant: r.nextBool());
  if (s == null) return null;
  final a = s.c - rI(r, 1, 3), b = s.c + rI(r, 1, 3);
  double ev(double x) => s.pieces.firstWhere((p) => p.cond(x)).val(x);
  final fa = ev(a.toDouble()).round(), fb = ev(b.toDouble()).round(), fc = ev(s.c.toDouble()).round();
  final ask = r.nextInt(3);
  final what = ['f(${nS(a)})+f(${nS(b)})', 'f(${nS(s.c)})', 'f(${nS(s.c)})+f(${nS(b)})'][ask];
  final ans = [fa + fb, fc, fc + fb][ask];
  return numI(
    r,
    _t4,
    'eval_jump',
    '$_dom 함수 ${s.text()}에 대하여 $what의 값은?',
    ans,
    [fa + fb, fc, fc + fb, fa, fb, ans + 1, ans - 1],
    '값을 구할 x가 어느 구간에 들어 있는지 먼저 확인해. 경계는 등호가 있는 쪽 식을 써.',
    ask == 1 ? 'x=${nS(s.c)}은 등호가 있는 쪽에 들어가니까 $what=${nS(ans)}이야.' : '${ask == 0 ? 'f(${nS(a)})=${nS(fa)}, f(${nS(b)})=${nS(fb)}' : 'f(${nS(s.c)})=${nS(fc)}, f(${nS(b)})=${nS(fb)}'}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t4ViewCount(Random r) {
  final kinds = <String>[];
  final items = <Scn>[];
  for (var i = 0; i < 3; i++) {
    final kind = pk(r, ['disj_lt', 'disj_le', 'equal', 'gap', 'over_diff']);
    final s = Scn.make(r, kind, constant: r.nextBool());
    if (s == null) return null;
    kinds.add(kind);
    items.add(s);
  }
  final idx = [for (var i = 0; i < 3; i++) if (items[i].brute) i];
  for (var i = 0; i < 3; i++) {
    _chk.ok(items[i].isFn, items[i].brute);
  }
  if (idx.isEmpty) return null;
  final correct = GenKit.combo(idx);
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final lines = [for (var i = 0; i < 3; i++) '${names[i]}. ${items[i].text()}'];
  return txtI(
    r,
    _t4,
    'view_count',
    '$_dom 〈보기〉의 대응 중 함수인 것만을 있는 대로 고른 것은?\n${lines.join('\n')}',
    correct,
    comboWrongs(correct),
    '각 대응에서 경계의 x값에 y값이 하나씩 있는지 확인해.',
    '함수인 것은 $correct이야. 끊어진 것은 함수 여부와 상관없어.',
  );
}

GenItem? _t4BreakX(Random r) {
  final kind = pk(r, ['gap', 'over_diff']);
  final s = Scn.make(r, kind, constant: r.nextBool());
  if (s == null) return null;
  var bad = <int>[];
  for (var x = -20; x <= 20; x++) {
    final n = s.pieces.where((p) => p.cond(x.toDouble())).length;
    if (n != 1) bad.add(x);
  }
  _chk.ok(bad.length == 1 && bad.first == s.c, true);
  return numI(
    r,
    _t4,
    'break_x',
    '$_dom 다음 대응에서 y값이 없거나 둘 이상인 실수 x의 값은?\n${s.text()}',
    s.c,
    [s.c + 1, s.c - 1, s.c + 2, s.c - 2, -s.c, 0],
    '두 구간의 경계에서 어느 식을 쓰는지 살펴봐.',
    '${kind == 'gap' ? '두 구간이 모두 x=${nS(s.c)}을 포함하지 않아서 y값이 없어.' : '두 구간이 모두 x=${nS(s.c)}을 포함하고 값이 달라서 y값이 둘이야.'} 그래서 x=${nS(s.c)}이야.',
  );
}

// ───────── 유형 5. 경계 포함에 따른 함수 여부 ─────────

GenItem? _t5CondText(Random r) {
  final eq = r.nextBool();
  final s = Scn.make(r, eq ? 'equal' : pk(r, ['disj_lt', 'disj_le']), constant: !eq && r.nextBool());
  if (s == null) return null;
  _chk.ok(s.isFn, s.brute);
  final c = nS(s.c);
  final tie = 'x=$c에서 두 식의 값이 같다';
  const none = '아무 조건 없다';
  final text = '${s.cond1}일 때 f(x)=${linS(s.p1, s.q1)}, ${s.cond2}일 때 f(x)=${linS(s.p2, s.q2)}';
  return txtI(
    r,
    _t5,
    'cond_text',
    '$text라 하자. 이 대응이 실수 전체의 집합에서 함수가 되기 위해 경계에서 따로 만족해야 할 조건으로 옳은 것은?',
    eq ? tie : none,
    [if (eq) none else tie, '기울기가 같다', '치역이 같다', '정의역을 줄인다'],
    eq ? 'x=$c이 두 구간에 모두 들어 있는지 봐.' : 'x=$c이 어느 한 구간에만 들어 있는지 봐.',
    eq ? 'x=$c을 양쪽에 넣으면 같은 x에 식이 둘이니까 값이 같아야 해.' : 'x=$c이 한 구간에만 들어 있으니까 값을 맞출 필요가 없어.',
  );
}

GenItem? _t5SolveA(Random r) {
  final c = pk(r, [1, 2, 3, -1, -2]);
  final p = zI(r, -3, 3), q = rI(r, -6, 6), b1 = rI(r, -6, 6);
  final a0 = (p * c + q - b1);
  if (a0 % c != 0) return null;
  final a = a0 ~/ c;
  if (a == 0 || a.abs() > 8) return null;
  final found = [
    for (var t = -40; t <= 40; t++)
      if (isFunctionOnR([
        Piece((x) => x <= c, (x) => t * x + b1.toDouble()),
        Piece((x) => x >= c, (x) => p * x + q.toDouble()),
      ]))
        t,
  ];
  _chk.ok(found.length == 1 && found.first == a, true);
  return numI(
    r,
    _t5,
    'solve_a',
    'f(x)=ax${b1 == 0 ? '' : sS(b1)} (x≤${nS(c)}), f(x)=${linS(p, q)} (x≥${nS(c)})가 $_dom 함수가 되도록 하는 상수 a의 값은?',
    a,
    [a + 1, a - 1, -a, 2 * a, a0],
    'x=${nS(c)}이 양쪽 구간에 모두 들어 있으니까 그 점에서 값이 같아야 해.',
    '${nS(c)}a${b1 == 0 ? '' : sS(b1)}=${nS(p * c + q)}에서 a=${nS(a)}이야.',
  );
}

GenItem? _t5Tangent(Random r) {
  final b = rI(r, -5, 5);
  final r0 = zI(r, -5, 6);
  final m = b + 2 * r0;
  final k = -r0 * r0;
  final found = [
    for (var a = -40; a <= 40; a++)
      if (isFunctionOnR([
        Piece((x) => x <= a, (x) => x * x + b * x),
        Piece((x) => x >= a, (x) => m * x + k.toDouble()),
      ]))
        a,
  ];
  _chk.ok(found.length == 1 && found.first == r0, true);
  return numI(
    r,
    _t5,
    'tangent_a',
    '$_dom f(x)=${quadS(1, b, 0)} (x≤a), f(x)=${linS(m, k)} (x≥a)가 함수가 되도록 하는 실수 a의 값은?',
    r0,
    [r0 + 1, r0 - 1, -r0, m, k],
    'x=a에서 두 식의 값이 같아야 해. 방정식의 해가 몇 개인지 봐.',
    '${quadS(1, b, 0).replaceAll('x', 'a')}=${linS(m, k).replaceAll('x', 'a')}을 정리하면 (a${sS(-r0)})²=0이라서 a=${nS(r0)}이야.',
  );
}

GenItem? _t5CountA(Random r) {
  final u = rI(r, -4, 4), v = rI(r, -5, 5);
  final aa = pk(r, [1, -1, 2]);
  final kind = r.nextInt(3);
  int s, p;
  if (kind == 0) {
    final r1 = rI(r, -4, 3), r2 = r1 + rI(r, 1, 5);
    s = r1 + r2;
    p = r1 * r2;
  } else if (kind == 1) {
    final r0 = rI(r, -4, 5);
    s = 2 * r0;
    p = r0 * r0;
  } else {
    final h0 = rI(r, -3, 3);
    s = 2 * h0;
    p = h0 * h0 + rI(r, 1, 4);
  }
  final c2 = [1 - aa, u + aa * s, v - aa * p];
  final cnt = [
    for (var a = -40; a <= 40; a++)
      if (isFunctionOnR([
        Piece((x) => x <= a, (x) => x * x + u * x + v.toDouble()),
        Piece((x) => x >= a, (x) => c2[0] * x * x + c2[1] * x + c2[2].toDouble()),
      ]))
        a,
  ].length;
  _chk.ok(cnt == (kind == 0 ? 2 : (kind == 1 ? 1 : 0)), true);
  return numI(
    r,
    _t5,
    'count_a',
    '$_dom f(x)=${quadS(1, u, v)} (x≤a), f(x)=${quadS(c2[0], c2[1], c2[2])} (x≥a)가 함수가 되도록 하는 실수 a의 개수는?',
    cnt,
    [0, 1, 2, 3, 4],
    'x=a에서 두 식의 값이 같아야 해. 두 식의 차를 0으로 놓은 방정식의 서로 다른 실근의 개수를 세.',
    '두 식의 차를 0으로 놓은 방정식의 서로 다른 실근이 ${cnt}개이니까 a도 ${cnt}개야.',
  );
}

GenItem? _t5WhichPair(Random r) {
  final c = rI(r, -4, 5);
  final p1 = rI(r, -3, 3), q1 = rI(r, -6, 6);
  final v1 = p1 * c + q1;
  final good = <int>[];
  final bad = <int>[];
  for (var i = 0; i < 40 && (good.isEmpty || bad.length < 4); i++) {
    final p2 = rI(r, -3, 3);
    final q2 = rI(r, -9, 9);
    if (p2 == p1) continue;
    final ok = p2 * c + q2 == v1;
    final fnTrue = isFunctionOnR([
      Piece((x) => x <= c, (x) => p1 * x + q1.toDouble()),
      Piece((x) => x >= c, (x) => p2 * x + q2.toDouble()),
    ]);
    _chk.ok(ok, fnTrue);
    final code = (p2 + 10) * 100 + (q2 + 20);
    if (ok) {
      if (good.isEmpty) good.add(code);
    } else if (!bad.contains(code) && bad.length < 4) {
      bad.add(code);
    }
  }
  if (good.isEmpty || bad.length < 4) return null;
  String ex(int code) => 'f(x)=${linS(code ~/ 100 - 10, code % 100 - 20)} (x≥${nS(c)})';
  return txtI(
    r,
    _t5,
    'which_pair',
    '$_dom 함수 f가 f(x)=${linS(p1, q1)} (x≤${nS(c)})이다. 이 함수의 x≥${nS(c)}에서의 식으로 알맞은 것은?',
    ex(good.first),
    [for (final b in bad) ex(b)],
    'x=${nS(c)}이 양쪽 구간에 모두 들어 있으니까 그 점에서 두 식의 값을 비교해.',
    'x=${nS(c)}을 넣어 값이 ${nS(v1)}이 되는 식만 함수가 돼.',
  );
}

GenItem? _t5AnyA(Random r) {
  final kind = r.nextInt(3);
  final c = kind == 1 ? pk(r, [1, 2, 3, -1, -2]) : rI(r, -3, 4);
  final p = zI(r, -3, 3), q = rI(r, -6, 6), b1 = rI(r, -6, 6);
  final c1 = kind == 0 ? 'x<${nS(c)}' : (kind == 1 ? 'x≤${nS(c)}' : 'x<${nS(c)}');
  final c2 = kind == 0 ? 'x≥${nS(c)}' : (kind == 1 ? 'x≥${nS(c)}' : 'x>${nS(c)}');
  final found = [
    for (var t = -30; t <= 30; t++)
      if (isFunctionOnR([
        Piece(
          (x) => kind == 1 ? x <= c : x < c,
          (x) => t * x + b1.toDouble(),
        ),
        Piece(
          (x) => kind == 2 ? x > c : x >= c,
          (x) => p * x + q.toDouble(),
        ),
      ]))
        t,
  ];
  final expect = kind == 0 ? 61 : (kind == 1 ? 1 : 0);
  if (kind == 1 && (p * c + q - b1) % c != 0) return null;
  _chk.ok(found.length == expect, true);
  final ans = kind == 0 ? '무수히 많다' : (kind == 1 ? '1' : '0');
  final reason = kind == 0
      ? 'x=${nS(c)}이 오른쪽 구간에만 들어 있어서 a의 값에 상관없이 구간이 겹치지도 비지도 않아.'
      : (kind == 1 ? 'x=${nS(c)}이 양쪽에 들어 있어서 그 점의 값을 맞추는 a는 하나뿐이야.' : 'x=${nS(c)}이 어느 쪽에도 없어서 a의 값에 상관없이 y값이 없는 x가 있어.');
  return txtI(
    r,
    _t5,
    'any_a',
    '$c1일 때 f(x)=ax${b1 == 0 ? '' : sS(b1)}, $c2일 때 f(x)=${linS(p, q)}로 정의된 대응이 $_dom 함수가 되도록 하는 실수 a의 개수는?',
    ans,
    [for (final v in ['0', '1', '2', '3', '무수히 많다']) if (v != ans) v],
    '경계 x=${nS(c)}이 어느 구간에 들어 있는지 먼저 봐.',
    reason,
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, '$_dom y=2x+1 (x<a), y=−x+7 (x≥2a−4)가 함수가 되도록 하는 a의 값은?', '4', ['2', '3', '5', '6'], '두 구간 사이가 비어도 겹쳐도 안 돼. 경계가 같아야 해.', '경계가 같아야 하니까 a=2a−4에서 a=4야. a<4이면 겹치고 a>4이면 비어.'),
  _fx(_t1, 'f(x)=−x²+4 (x≤1), f(x)=ax+1 (x≥1)가 $_dom 함수일 때, f(3)의 값은?', '7', ['5', '6', '8', '9'], 'x=1 한 점에서 구간이 겹쳐. 그 점에서 값이 같아야 해.', '−1+4=a+1에서 a=2야. x≥1에서 f(x)=2x+1이니까 f(3)=7이야.'),
  _fx(_t1, 'f(x)=3x+k (x≤a), f(x)=x²−x (x≥2)가 $_dom 함수가 되도록 하는 상수 a, k에 대하여 a+k의 값은?', '−2', ['−4', '0', '2', '6'], 'a가 2보다 작으면 사이가 비고 크면 겹쳐. 겹침은 한 점뿐이어야 해.', 'a=2이고 x=2에서 값이 같아야 해. 6+k=2²−2=2에서 k=−4야. a+k=−2야.'),
  _fx(_t1, '$_dom y=x²−4x (x≤a), y=5x+10 (x≥a)가 함수가 되도록 하는 모든 실수 a의 값의 합을 구하시오.', '9', ['10', '−1', '8', '4'], '두 구간이 x=a 한 점에서만 겹쳐. 그 점에서 y값이 같아야 해.', 'a²−4a=5a+10에서 a²−9a−10=0이야. (a−10)(a+1)=0이니까 a=10 또는 a=−1이고 합은 9야.'),
  _fx(_t2, 'f(x)=1/(x²−4x+k)가 $_dom 함수가 되도록 하는 정수 k의 최솟값은?', '5', ['−5', '3', '4', '6'], '모든 실수 x에서 분모가 0이 되지 않아야 해. 판별식이 0보다 작아야 해.', 'D/4=4−k<0에서 k>4야. 정수 k의 최솟값은 5야.'),
  _fx(_t2, '정의역이 {x|−1≤x≤2}, 치역이 {y|−2≤y≤7}인 일차함수 f(x)=ax+b (a<0)에 대하여 a+b의 값은?', '1', ['−7', '−1', '4', '7'], 'a<0이면 감소하니까 왼쪽 끝이 최댓값이야.', 'f(−1)=7, f(2)=−2에서 −a+b=7, 2a+b=−2야. a=−3, b=4이니까 a+b=1이야.'),
  _fx(_t2, 'f(x)=1/(x²+2kx+3k+4)가 $_dom 함수가 되도록 하는 모든 정수 k의 값의 합은?', '6', ['4', '5', '7', '10'], '분모의 판별식을 4로 나눈 값이 0보다 작아야 해.', 'D/4=k²−(3k+4)<0에서 (k−4)(k+1)<0이야. −1<k<4이고 정수 k=0, 1, 2, 3의 합은 6이야.'),
  _fx(_t2, 'f(x)=1/(kx²+4x+k)가 $_dom 함수가 되도록 하는 자연수 k의 최솟값을 구하시오.', '3', ['1', '2', '4', '5'], 'k가 자연수라서 분모는 이차식이야. 판별식이 0보다 작아야 해.', 'D/4=4−k²<0에서 k>2야. k=2이면 2(x+1)²이라서 x=−1에 y값이 없어. 최솟값은 3이야.'),
  _fx(_t3, 'X={1,2,3,4}에서 Y={1,2,3}로의 함수 f 중 f(1)=1인 것의 개수는?', '27', ['9', '12', '18', '81'], '값이 정해진 원소는 따로 두고, 나머지 원소가 몇 가지씩 대응할 수 있는지 세.', 'f(1)=1로 정해졌고 f(2), f(3), f(4)는 각각 3가지씩이니까 3×3×3=27이야.'),
  _fx(_t3, 'X={1,2,3}에서 Y={1,2,3,4,5}로의 함수 f 중 f(1)<f(2)≤f(3)인 것의 개수는?', '20', ['10', '15', '25', '30'], 'f(2)=b로 놓고 양쪽의 가짓수를 세.', 'b=2이면 1×4=4, b=3이면 2×3=6, b=4이면 3×2=6, b=5이면 4×1=4야. 합은 20이야.'),
  _fx(_t3, 'X={1,2,3}에서 Y={1,2,3,4}로의 함수 f 중 f(1)=1 또는 f(2)=2인 것의 개수는?', '28', ['20', '24', '32', '36'], '두 조건 중 하나라도 성립하는 경우는 포함과 배제로 세.', 'f(1)=1인 함수는 16개, f(2)=2인 함수도 16개야. 둘 다인 함수는 4개야. 16+16−4=28이야.'),
  _fx(_t3, 'X={1,2,3,4}에서 Y={1,2,3}로의 함수 f 중 f(1)=1 또는 f(2)=2 또는 f(3)=3인 것의 개수를 구하시오.', '57', ['24', '81', '54', '60'], '“또는”이 세 개라서 여사건으로 세는 게 빨라.', '전체 함수는 81개야. 세 조건이 모두 성립하지 않는 함수는 2×2×2×3=24개야. 81−24=57이야.'),
  _fx(_t4, '실수 전체에서 x<0일 때 f(x)=−1, x≥0일 때 f(x)=1로 정의하면 함수이다. 옳은 것을 고르시오.', '옳다. 각 x에 y값이 하나이다', ['그르다. x=0에서 끊긴다', '그르다. 일대일이 아니다', '그르다. 치역이 두 점이다', '그르다. 상수함수가 아니다'], '비함수는 y값이 없거나 둘 이상일 때뿐이야.', '모든 실수 x에 y값이 하나씩 정해지니까 함수야.'),
  _fx(_t5, 'x≤1일 때 f(x)=x, x≥1일 때 f(x)=3−x라 하자. 이 대응이 함수가 되려면 경계에서 만족해야 할 조건으로 옳은 것은?', 'x=1에서 두 식의 값이 같다', ['아무 조건 없다', '기울기가 같다', '치역이 같다', '정의역을 줄인다'], 'x=1이 두 구간에 모두 들어 있는지 봐.', 'x=1을 양쪽에 넣을 때 값이 같아야 해. 1=3−1이니까 성립해.'),
];

AdvUnit buildUnit231() => AdvUnit(
  levelId: 'H-FN-23-1',
  title: '함수의 정의 [심화]',
  groupLabel: '함수의 정의 심화',
  tail: '구간의 경계와 계수를 따져서 각 x에 y값이 하나씩 정해지는지 확인하는 게 핵심이야.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '구간식이 함수가 될 조건', {
      'boundary': _t1Boundary,
      'junction': _t1Junction,
      'quad_roots': _t1QuadRoots,
      'both_ak': _t1BothAk,
      'which_fn': _t1WhichFn,
    }),
    AdvTypeDef(_t2, '정의역·치역으로 계수 결정', {
      'denom_min': _t2DenomMin,
      'denom_sum': _t2DenomSum,
      'denom_count': _t2DenomCount,
      'denom_lead': _t2DenomLead,
      'linear_coef': _t2LinearCoef,
    }),
    AdvTypeDef(_t3, '조건부 함수의 개수', {
      'fixed_val': _t3FixedVal,
      'ineq_chain': _t3Chain,
      'union2': _t3Union2,
      'union3': _t3Union3,
      'sum_cond': _t3SumCond,
      'all_rel': _t3AllRel,
    }),
    AdvTypeDef(_t4, '불연속이어도 함수인 경우', {
      'judge_one': _t4JudgeOne,
      'view_count': _t4ViewCount,
      'count_non': _t4CountNon,
      'break_x': _t4BreakX,
      'eval_jump': _t4EvalJump,
    }),
    AdvTypeDef(_t5, '경계 포함에 따른 함수 여부', {
      'cond_text': _t5CondText,
      'solve_a': _t5SolveA,
      'tangent_a': _t5Tangent,
      'count_a': _t5CountA,
      'which_pair': _t5WhichPair,
      'any_a': _t5AnyA,
    }),
  ],
);