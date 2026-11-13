import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-28-1 합성함수 [심화]
const _t1 = 'adv_comp_table_graph';
const _t2 = 'adv_comp_piece_coeff';
const _t3 = 'adv_comp_eq_count';
const _t4 = 'adv_comp_fn';
const _t5 = 'adv_comp_graph_read';

final GenCheck _chk = GenCheck();
const _names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];

GenItem? _num(Random r, String t, String m, String stem, int ans, List<int> c, String l, String rt, {int? min}) {
  final w = <int>[];
  for (final x in c) {
    if (x != ans && !w.contains(x) && (min == null || x >= min)) w.add(x);
  }
  if (w.length < 4) return null;
  if (min != null) return numI(r, t, m, stem, ans, w, l, rt, min: min);
  return numI(r, t, m, stem, ans, w, l, rt);
}

String _sup(int n) => n.toString().split('').map((d) => d == '-' ? '⁻' : '⁰¹²³⁴⁵⁶⁷⁸⁹'[int.parse(d)]).join();

String _setN(int n) => '{${[for (var i = 1; i <= n; i++) i].join(',')}}';

String _tbl(String name, List<int> f) => [for (var i = 0; i < f.length; i++) '$name(${i + 1})=${f[i]}'].join(', ');

int _it(List<int> p, int x, int times) {
  var v = x;
  for (var i = 0; i < times; i++) {
    v = p[v - 1];
  }
  return v;
}

List<int>? _perm(Random r, int n, {int minNontrivial = 2}) {
  for (var t = 0; t < 80; t++) {
    final p = [for (var i = 1; i <= n; i++) i]..shuffle(r);
    final seen = List<bool>.filled(n + 1, false);
    final lens = <int>[];
    for (var i = 1; i <= n; i++) {
      if (seen[i]) continue;
      var j = i, len = 0;
      while (!seen[j]) {
        seen[j] = true;
        j = p[j - 1];
        len++;
      }
      lens.add(len);
    }
    if (lens.where((l) => l >= 2).length >= minNontrivial) return p;
  }
  return null;
}

// ───────── 유형 1. 표·그래프로 합성 읽기와 반복 합성 ─────────

GenItem? _t1TableSum(Random r) {
  final n = rI(r, 4, 5);
  final f = [for (var i = 0; i < n; i++) rI(r, 1, n)];
  final g = [for (var i = 0; i < n; i++) rI(r, 1, n)];
  final a = rI(r, 1, n), b = rI(r, 1, n);
  final gf = g[f[a - 1] - 1], fg = f[g[b - 1] - 1];
  final ans = gf + fg;
  return _num(
    r,
    _t1,
    'table_sum',
    'f, g는 ${_setN(n)}에서 자기 자신으로의 함수이고 ${_tbl('f', f)}, ${_tbl('g', g)}일 때, (g∘f)($a)+(f∘g)($b)의 값은?',
    ans,
    [f[a - 1] + g[b - 1], gf, fg, g[a - 1] + f[b - 1], ans + 1, ans - 1, ans + 2],
    '합성은 안쪽 함수부터 읽어. (g∘f)(a)는 f(a)를 먼저 구한 뒤 g에 넣어.',
    '(g∘f)($a)=g(f($a))=g(${f[a - 1]})=$gf이고 (f∘g)($b)=f(g($b))=f(${g[b - 1]})=$fg야. 합은 $ans야.',
  );
}

GenItem? _t1IterPerm(Random r) {
  final n = rI(r, 5, 6);
  final p = _perm(r, n);
  if (p == null) return null;
  final big = rI(r, 20, 120);
  final a = rI(r, 1, n);
  var b = rI(r, 1, n);
  if (a == b) b = b % n + 1;
  final ans = _it(p, a, big) + _it(p, b, big);
  return _num(
    r,
    _t1,
    'iter_perm',
    'X=${_setN(n)}에서 X로의 일대일대응 f가 ${_tbl('f', p)}일 때, f${_sup(big)}($a)+f${_sup(big)}($b)의 값은?',
    ans,
    [a + b, p[a - 1] + p[b - 1], ans + 1, ans - 1, _it(p, a, big + 1) + _it(p, b, big + 1), ans + 2, ans - 2, 2 * n],
    '원소를 따라가면 몇 칸짜리 순환인지 보여. 순환의 길이로 횟수를 나눈 나머지만 보면 돼.',
    'f를 따라가며 순환을 찾으면 각 원소가 제자리로 돌아오는 주기가 보여. $big을 주기로 나눈 나머지만큼만 이동하면 f${_sup(big)}($a)=${_it(p, a, big)}, f${_sup(big)}($b)=${_it(p, b, big)}이고 합은 $ans야.',
  );
}

typedef _St = ({String text, bool ok});

List<_St>? _iterStmts(Random r, List<int> p, int k) {
  final n = p.length;
  final out = <_St>[];
  final seen = <String>{};
  var guard = 0;
  while (out.length < k && guard++ < 60) {
    final kind = r.nextInt(3);
    final m = pk<int>(r, [2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 30]);
    final a = rI(r, 1, n);
    String text;
    bool ok;
    if (kind == 0) {
      text = m == 2 ? 'f∘f는 항등함수이다.' : 'f${_sup(m)}은 항등함수이다.';
      ok = [for (var x = 1; x <= n; x++) _it(p, x, m) == x].every((e) => e);
    } else if (kind == 1) {
      text = 'f${_sup(m)}($a)=$a이다.';
      ok = _it(p, a, m) == a;
    } else {
      text = 'f${_sup(m)}($a)=f($a)이다.';
      ok = _it(p, a, m) == p[a - 1];
    }
    if (seen.add(text)) out.add((text: text, ok: ok));
  }
  return out.length == k ? out : null;
}

GenItem? _t1ViewIter(Random r) {
  final n = rI(r, 5, 6);
  final p = _perm(r, n);
  if (p == null) return null;
  final s = _iterStmts(r, p, 3);
  if (s == null || !s.any((e) => e.ok) || s.every((e) => e.ok)) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (s[i].ok) i]);
  return txtI(
    r,
    _t1,
    'view_iter',
    'X=${_setN(n)}에서 X로의 일대일대응 f가 ${_tbl('f', p)}일 때, 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${s[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    'f를 따라가며 순환 구조를 먼저 파악해. 순환의 길이의 배수만큼 합성하면 제자리로 와.',
    '순환 구조로 확인하면 ${[for (var i = 0; i < 3; i++) '${_names[i]}은 ${s[i].ok ? '참' : '거짓'}'].join(', ')}이야. 답은 $correct이야.',
  );
}

GenItem? _t1CountView(Random r) {
  final n = rI(r, 5, 6);
  final p = _perm(r, n);
  if (p == null) return null;
  final s = _iterStmts(r, p, 4);
  if (s == null) return null;
  final cnt = s.where((e) => e.ok).length;
  return _num(
    r,
    _t1,
    'count_view',
    'X=${_setN(n)}에서 X로의 일대일대응 f가 ${_tbl('f', p)}일 때, 〈보기〉에서 옳은 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${_names[i]}. ${s[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '문장마다 f를 거듭 합성해서 확인해.',
    '${[for (var i = 0; i < 4; i++) '${_names[i]}은 ${s[i].ok ? '참' : '거짓'}'].join(', ')}이라서 옳은 것은 $cnt개야.',
    min: 0,
  );
}

GenItem? _t1CountN(Random r) {
  final n = rI(r, 5, 6);
  final p = _perm(r, n);
  if (p == null) return null;
  final big = pk<int>(r, [60, 80, 100, 120, 150]);
  var cnt = 0, lcm = 1;
  for (var m = 1; m <= big; m++) {
    if ([for (var x = 1; x <= n; x++) _it(p, x, m) == x].every((e) => e)) {
      cnt++;
      if (lcm == 1) lcm = m;
    }
  }
  if (cnt == 0) return null;
  _chk.ok(cnt == big ~/ lcm, true);
  return _num(
    r,
    _t1,
    'count_n',
    'X=${_setN(n)}에서 X로의 일대일대응 f가 ${_tbl('f', p)}일 때, fⁿ이 항등함수가 되는 $big 이하의 자연수 n의 개수를 구하시오.',
    cnt,
    [cnt + 1, cnt - 1, big ~/ (lcm + 1), big ~/ max(1, lcm - 1), lcm, cnt + 2, cnt - 2],
    '모든 순환의 길이의 최소공배수의 배수일 때만 항등함수가 돼.',
    '순환의 길이의 최소공배수가 $lcm이니까 n은 $lcm의 배수여야 해. $big 이하의 $lcm의 배수는 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 2. 구간식의 합성과 계수 결정 ─────────

class _Pw {
  _Pw(this.c, this.p1, this.q1, this.p2, this.q2);
  final int c, p1, q1, p2, q2;
  int at(int x) => x < c ? p1 * x + q1 : p2 * x + q2;
  String text(String n) => '$n(x)=${linS(p1, q1)} (x<${nS(c)}), $n(x)=${linS(p2, q2)} (x≥${nS(c)})';
}

_Pw _rpw(Random r) {
  final c = rI(r, -1, 3);
  return _Pw(c, zI(r, -3, 3), rI(r, -4, 4), zI(r, -3, 3), rI(r, -5, 5));
}

GenItem? _t2PieceVal(Random r) {
  final f = _rpw(r);
  final t = rI(r, -3, 4);
  final u = f.at(t), ans = f.at(u);
  return _num(
    r,
    _t2,
    'piece_val',
    '${f.text('f')}일 때, (f∘f)(${nS(t)})의 값은?',
    ans,
    [u, f.at(t + 1), f.at(u + 1), f.at(-u), ans + 1, ans - 1, ans + 2],
    '안쪽 값이 어느 구간에 들어가는지 매번 확인해서 식을 골라.',
    'f(${nS(t)})=${nS(u)}이야. ${nS(u)}은 ${u < f.c ? 'x<${nS(f.c)}' : 'x≥${nS(f.c)}'}에 속하니까 f(${nS(u)})=${nS(ans)}이야. 경계 ${nS(f.c)}가 어느 식에 속하는지 조심해.',
  );
}

GenItem? _t2PieceSum(Random r) {
  final f = _rpw(r);
  final quad = r.nextBool();
  final gp = zI(r, -2, 3), gq = rI(r, -3, 3);
  int g(int x) => quad ? x * x : gp * x + gq;
  final gT = quad ? 'g(x)=x²' : 'g(x)=${linS(gp, gq)}';
  final a = rI(r, -3, 3), b = rI(r, -3, 3), c = rI(r, -2, 4);
  final x1 = f.at(g(a)), x2 = g(f.at(b)), x3 = f.at(f.at(c));
  final ans = x1 + x2 + x3;
  return _num(
    r,
    _t2,
    'piece_sum',
    '${f.text('f')}이고 $gT일 때, (f∘g)(${nS(a)})+(g∘f)(${nS(b)})+(f∘f)(${nS(c)})의 값은?',
    ans,
    [x1, x2, x3, x1 + x2, ans + 1, ans - 1, ans + 2],
    '세 합성값을 따로 구해서 더해. 구간식은 값이 어디에 속하는지 보고 골라.',
    '(f∘g)(${nS(a)})=${nS(x1)}, (g∘f)(${nS(b)})=${nS(x2)}, (f∘f)(${nS(c)})=${nS(x3)}이야. 합은 ${nS(ans)}이야.',
  );
}

GenItem? _t2TwoPiece(Random r) {
  final f = _rpw(r), g = _rpw(r);
  final a = rI(r, -3, 4), b = rI(r, -3, 4);
  final x = f.at(g.at(a)), y = g.at(f.at(b));
  final ans = x - y;
  return _num(
    r,
    _t2,
    'two_piece',
    '${f.text('f')}, ${g.text('g')}일 때, (f∘g)(${nS(a)})−(g∘f)(${nS(b)})의 값은?',
    ans,
    [x + y, x, y, -ans, ans + 1, ans - 1, ans + 2],
    '합성의 순서를 바꾸지 않도록 안쪽부터 계산해.',
    '(f∘g)(${nS(a)})=f(g(${nS(a)}))=f(${nS(g.at(a))})=${nS(x)}이고 (g∘f)(${nS(b)})=g(f(${nS(b)}))=g(${nS(f.at(b))})=${nS(y)}야. 차는 ${nS(ans)}야.',
  );
}

GenItem? _t2ASum(Random r) {
  final c = rI(r, 2, 5), t = rI(r, -3, 1);
  if (t == 0) return null;
  final q = rI(r, -4, 4), m = rI(r, -3, 3), w = rI(r, -6, 8);
  // case1 (a t+q < c): t a² + q a + (q-w) = 0, case2 (a t+q >= c): a = (w-q-m)/t.
  final sols = <int>{};
  final disc = q * q - 4 * t * (q - w);
  if (disc >= 0) {
    final sq = sqrt(disc).round();
    if (sq * sq != disc) return null;
    for (final s in {sq, -sq}) {
      final num = -q + s;
      if (num % (2 * t) != 0) return null;
      final a = num ~/ (2 * t);
      if (a * t + q < c) sols.add(a);
    }
  }
  if (w - m >= c) {
    if ((w - q - m) % t != 0) return null;
    sols.add((w - q - m) ~/ t);
  }
  int f(int a, int x) => x < c ? a * x + q : x + m;
  final brute = {for (var a = -60; a <= 60; a++) if (f(a, f(a, t)) == w) a};
  _chk.ok(brute.length == sols.length && brute.containsAll(sols), true);
  if (sols.isEmpty) return null;
  final ans = sols.fold<int>(0, (x, y) => x + y);
  return _num(
    r,
    _t2,
    'a_sum',
    'f(x)=ax${sS(q)} (x<${nS(c)}), f(x)=${linS(1, m)} (x≥${nS(c)})에 대하여 (f∘f)(${nS(t)})=${nS(w)}를 만족하는 모든 a의 값의 합은?',
    ans,
    [sols.reduce(max), sols.reduce(min), -ans, ans + 1, ans - 1, ans + 2, ans * 2],
    'f(${nS(t)})=a${t == 1 ? '' : '·(${nS(t)})'}${sS(q)}이 어느 구간에 속하는지로 나누어 풀어.',
    'f(${nS(t)})의 값이 x<${nS(c)}에 속하는 경우와 x≥${nS(c)}에 속하는 경우로 나누어 방정식을 풀고, 각 경우의 조건을 만족하는 a만 모아. 모두 더하면 ${nS(ans)}이야.',
  );
}

GenItem? _t2IneqA(Random r) {
  final c = rI(r, 1, 3), d = rI(r, 3, 8);
  final t1 = c - rI(r, 1, 2), t2 = c + rI(r, 0, 1);
  final geOp = r.nextBool();
  final ask = r.nextBool();
  int f(int a, int x) => x < c ? x + a : -x + d;
  final ok = [
    for (var a = -60; a <= 60; a++)
      if (geOp ? f(a, f(a, t1)) >= f(a, f(a, t2)) : f(a, f(a, t1)) <= f(a, f(a, t2))) a,
  ];
  if (ok.isEmpty || ok.first == -60 || ok.last == 60) return null;
  final ans = ask ? ok.fold<int>(0, (x, y) => x + y) : ok.length;
  return _num(
    r,
    _t2,
    'ineq_a',
    'f(x)=x+a (x<${nS(c)}), f(x)=−x+$d (x≥${nS(c)})에 대하여 (f∘f)(${nS(t1)})${geOp ? '≥' : '≤'}(f∘f)(${nS(t2)})를 만족하는 정수 a의 ${ask ? '값의 합을' : '개수를'} 구하시오.',
    ans,
    [ok.fold<int>(0, (x, y) => x + y), ok.length, ans + 1, ans - 1, ans + 2, -ans, ok.last],
    'a의 값에 따라 f(${nS(t1)})이 어느 구간에 속하는지가 달라져. 경우를 나누어 부등식을 풀어.',
    '${nS(t1)}과 f(${nS(t1)})=${nS(t1)}+a가 속하는 구간으로 경우를 나누고 (f∘f)(${nS(t2)})와 비교해서 조건을 만족하는 정수 a를 모으면 ${ask ? '합이 ${nS(ans)}' : '개수가 ${nS(ans)}'}이야.',
    min: ask ? null : 1,
  );
}

// ───────── 유형 3. 합성한 방정식의 해와 함수의 개수 ─────────

List<double> _qr(int a, int b, double c) {
  final disc = b * b - 4 * a * c;
  if (disc < -1e-9) return [];
  if (disc.abs() < 1e-9) return [-b / (2.0 * a)];
  final s = sqrt(disc);
  return [(-b - s) / (2 * a), (-b + s) / (2 * a)];
}

List<double> _dedupe(List<double> xs) {
  final out = <double>[];
  for (final x in xs..sort()) {
    if (out.isEmpty || (x - out.last).abs() > 1e-7) out.add(x);
  }
  return out;
}

int _gridCount(double Function(double) fn) {
  var cnt = 0;
  double? prev;
  for (var i = -2560; i <= 2560; i++) {
    final x = i / 64.0;
    final v = fn(x);
    if (v == 0) {
      cnt++;
      prev = null;
      continue;
    }
    if (prev != null && prev.sign != v.sign) cnt++;
    prev = v;
  }
  return cnt;
}

({int a, int b, int c})? _rquad(Random r) {
  final a = pk<int>(r, [1, 1, -1]);
  return (a: a, b: pk<int>(r, [-4, -2, 0, 2, 4, -3, 3]), c: rI(r, -4, 4));
}

String _qT(int a, int b, int c) => quadS(a, b, c);

GenItem? _t3QuadFF(Random r) {
  final q = _rquad(r);
  if (q == null) return null;
  final k = rI(r, -6, 10);
  double fv(double x) => q.a * x * x + q.b * x + q.c;
  final xs = <double>[];
  for (final t in _qr(q.a, q.b, (q.c - k).toDouble())) {
    xs.addAll(_qr(q.a, q.b, q.c - t));
  }
  final cnt = _dedupe(xs).length;
  if (_gridCount((x) => fv(fv(x)) - k) != cnt) return null;
  return _num(
    r,
    _t3,
    'quad_ff',
    'f(x)=${_qT(q.a, q.b, q.c)}일 때, 방정식 f(f(x))=${nS(k)}의 서로 다른 실근의 개수는?',
    cnt,
    [0, 1, 2, 3, 4],
    'f(x)=t로 놓고 먼저 f(t)=${nS(k)}의 근 t를 구한 다음, 각 t에 대해 f(x)=t의 실근을 세어.',
    'f(t)=${nS(k)}의 근 t를 구하고, 각 t마다 f(x)=t의 서로 다른 실근을 세어. 서로 다른 t에서 나온 x는 겹치지 않으니까 모두 $cnt개야.',
    min: 0,
  );
}

GenItem? _t3AbsFF(Random r) {
  final m = pk<int>(r, [1, 1, 2]);
  final p = rI(r, -3, 4), q = rI(r, -3, 3);
  final k = rI(r, -4, 8);
  double fv(double x) => m * (x - p).abs() + q;
  // 대수적 계산
  var cnt = 0;
  final tr = <double>[];
  if (k > q) {
    tr.addAll([p + (k - q) / m, p - (k - q) / m]);
  } else if (k == q) {
    tr.add(p.toDouble());
  }
  for (final t in tr) {
    if (t > q) {
      cnt += 2;
    } else if (t == q) {
      cnt += 1;
    }
  }
  _chk.ok(_gridCount((x) => fv(fv(x)) - k) == cnt, true);
  final mT = m == 1 ? '' : '$m';
  return _num(
    r,
    _t3,
    'abs_ff',
    'f(x)=$mT|x${sS(-p)}|${sS(q)}일 때, 방정식 f(f(x))=${nS(k)}의 서로 다른 실근의 개수는?'.replaceAll('|x+0|', '|x|'),
    cnt,
    [0, 1, 2, 3, 4],
    '먼저 f(t)=${nS(k)}의 근 t를 구하고, 각 t에 대해 f(x)=t의 실근을 세어. 절댓값 함수는 값이 최솟값보다 크면 근이 둘이야.',
    'f(t)=${nS(k)}의 근 t마다 f(x)=t의 실근을 세는데, 절댓값 함수의 최솟값은 ${nS(q)}이야. t가 최솟값보다 크면 2개, 같으면 1개, 작으면 0개야. 모두 $cnt개야.',
    min: 0,
  );
}

GenItem? _t3FFSum(Random r) {
  final q = _rquad(r);
  if (q == null) return null;
  final k = rI(r, -6, 10);
  var sum = 0.0;
  var integer = true;
  final tRoots = _qr(q.a, q.b, (q.c - k).toDouble());
  final xs = <double>[];
  for (final t in tRoots) {
    final xr = _qr(q.a, q.b, q.c - t);
    xs.addAll(xr);
  }
  final d = _dedupe(xs);
  if (d.isEmpty) return null;
  for (final x in d) {
    sum += x;
  }
  // 비에타로 다시 계산
  var vieta = 0.0;
  for (final t in tRoots) {
    final disc = q.b * q.b - 4 * q.a * (q.c - t);
    if (disc > 1e-9) {
      vieta += -q.b / q.a;
    } else if (disc.abs() <= 1e-9) {
      vieta += -q.b / (2.0 * q.a);
    }
  }
  _chk.ok((vieta - sum).abs() < 1e-6, true);
  if ((sum - sum.round()).abs() > 1e-6) integer = false;
  if (!integer) return null;
  final ans = sum.round();
  return _num(
    r,
    _t3,
    'ff_sum',
    'f(x)=${_qT(q.a, q.b, q.c)}일 때, 방정식 f(f(x))=${nS(k)}의 서로 다른 실근의 합은?',
    ans,
    [-ans, q.b, -q.b, ans + 1, ans - 1, ans + 2, ans * 2],
    'f(x)=t의 두 근의 합은 근과 계수의 관계로 구해. 실근이 있는 t마다 더해.',
    'f(t)=${nS(k)}의 실근 t마다 f(x)=t의 실근의 합을 근과 계수의 관계로 구해서 더하면 ${nS(ans)}이야. 중근은 한 번만 더해.',
  );
}

GenItem? _t3FixedPts(Random r) {
  final q = _rquad(r);
  if (q == null) return null;
  double fv(double x) => q.a * x * x + q.b * x + q.c;
  final fp = _qr(q.a, q.b - 1, q.c.toDouble());
  final xs = <double>[];
  for (final y in fp) {
    xs.addAll(_qr(q.a, q.b, q.c - y));
  }
  final cnt = _dedupe(xs).length;
  if (_gridCount((x) => fv(fv(x)) - fv(x)) != cnt) return null;
  return _num(
    r,
    _t3,
    'fixed_pts',
    'f(x)=${_qT(q.a, q.b, q.c)}일 때, 방정식 f(f(x))=f(x)의 서로 다른 실근의 개수는?',
    cnt,
    [0, 1, 2, 3, 4],
    'f(x)=t로 놓으면 f(t)=t야. 먼저 이 방정식의 근을 구해.',
    'f(x)=t로 놓으면 f(t)=t이니까 t는 f의 고정점이야. 각 t마다 f(x)=t의 서로 다른 실근을 세면 $cnt개야.',
    min: 0,
  );
}

GenItem? _t3IdemCount(Random r) {
  final n = rI(r, 4, 5);
  final a = rI(r, 1, n);
  var b = rI(r, 1, n);
  final self = r.nextInt(3) == 0;
  if (self) {
    b = a;
  } else if (b == a) {
    b = a % n + 1;
  }
  var cnt = 0;
  final f = List<int>.filled(n, 0);
  void rec(int i) {
    if (i == n) {
      final ff = [for (final v in f) f[v]];
      var ok = true;
      for (var x = 0; x < n; x++) {
        if (ff[x] != f[x]) ok = false;
      }
      if (ok && f[a - 1] == b - 1) cnt++;
      return;
    }
    for (var v = 0; v < n; v++) {
      f[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  return _num(
    r,
    _t3,
    'idem_count',
    'X=${_setN(n)}에서 X로의 함수 f 중 f∘f=f이고 f($a)=$b인 것은 모두 몇 개인지 구하시오.',
    cnt,
    [cnt + 1, cnt - 1, cnt + 3, cnt * 2, pow(n, n).toInt(), cnt - 3, cnt + 5],
    'f∘f=f이면 치역의 원소 y는 f(y)=y를 만족해. 고정점의 개수로 나누어 세어.',
    self
        ? 'f($a)=$a이면 $a이 고정점이야. 나머지 원소 중 고정점이 될 것을 정하고 남은 원소는 고정점 중 하나로 보내서 세면 $cnt개야.'
        : 'f($a)=$b이면 f($b)=$b여야 해. 나머지 원소 중 고정점이 될 것을 정하고 남은 원소는 고정점 중 하나로 보내서 세면 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 4. 반복 합성의 규칙 ─────────

GenItem? _t4Shift(Random r) {
  final a = zI(r, -5, 5);
  final n = rI(r, 3, 9), x0 = rI(r, -8, 12);
  var v = x0;
  for (var i = 0; i < n; i++) {
    v += a;
  }
  return _num(
    r,
    _t4,
    'shift_n',
    'f(x)=x${sS(a)}일 때 f를 $n번 합성한 함수의 x=${nS(x0)}에서의 값은?',
    v,
    [x0 + a, x0 * n + a, x0 - n * a, x0 + (n - 1) * a, x0 + (n + 1) * a, v + 1, v - 1],
    'x에 같은 수를 n번 더하는 것과 같아.',
    'f를 $n번 합성하면 x${sS(a * n)}이야. x=${nS(x0)}을 넣으면 ${nS(v)}이야.',
  );
}

GenItem? _t4MulN(Random r) {
  final a = pk<int>(r, [2, 2, 3, -2]);
  final b = rI(r, -3, 4);
  final n = rI(r, 3, 5), x0 = rI(r, -3, 4);
  var v = x0;
  for (var i = 0; i < n; i++) {
    v = a * v + b;
  }
  return _num(
    r,
    _t4,
    'mul_n',
    'f(x)=${linS(a, b)}일 때 f를 $n번 합성한 함수의 x=${nS(x0)}에서의 값은?',
    v,
    [a * x0 + b, pow(a, n).toInt() * x0 + b, pow(a, n).toInt() * x0, v + b, -v, v + 1, v - 1, v + a],
    '한 번씩 차례로 대입해서 구해도 돼. 지수로 착각하면 안 돼.',
    '${nS(x0)}에서 시작해서 f를 $n번 차례로 적용하면 ${nS(v)}이야.',
  );
}

GenItem? _t4FindN(Random r) {
  final a = pk<int>(r, [1, 1, 2]);
  final b = a == 1 ? rI(r, 2, 5) : rI(r, 0, 2);
  final x0 = rI(r, -4, 3), target = rI(r, 20, 120);
  var v = x0, n = 0;
  while (v <= target && n < 500) {
    v = a * v + b;
    n++;
  }
  if (n >= 500 || n < 3) return null;
  return _num(
    r,
    _t4,
    'find_n',
    'f(x)=${linS(a, b)}일 때 f를 n번 합성한 함수의 x=${nS(x0)}에서의 값이 처음으로 $target보다 커지는 자연수 n의 값은?',
    n,
    [n + 1, n - 1, n + 2, n - 2, target ~/ max(1, b), (target - x0) ~/ max(1, b)],
    '한 번 합성할 때마다 값이 어떻게 변하는지 규칙을 찾아.',
    'f를 거듭 적용하며 값을 따라가면 n=$n에서 처음으로 $target보다 커져.',
    min: 1,
  );
}

GenItem? _t4ClosedCoeff(Random r) {
  final a0 = pk<int>(r, [2, 3, -2, 1]);
  final b0 = zI(r, -4, 5);
  final n = rI(r, 2, 3);
  int iter(int a, int b, int x) {
    var v = x;
    for (var i = 0; i < n; i++) {
      v = a * v + b;
    }
    return v;
  }

  final c1 = iter(a0, b0, 1) - iter(a0, b0, 0), c0 = iter(a0, b0, 0);
  final found = <(int, int)>[];
  for (var a = -8; a <= 8; a++) {
    if (n == 2 && (a0 > 0 ? a <= 0 : a >= 0)) continue;
    for (var b = -40; b <= 40; b++) {
      if (iter(a, b, 0) == c0 && iter(a, b, 1) - iter(a, b, 0) == c1) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ans = a0 + b0;
  return _num(
    r,
    _t4,
    'closed_coeff',
    'f(x)=ax+b에 대하여 f를 $n번 합성한 함수가 ${linS(c1, c0)}일 때, a+b의 값은? (단, a, b는 정수${n == 2 ? ', a${a0 > 0 ? '>' : '<'}0' : ''})',
    ans,
    [a0 * b0, a0, b0, c1, c0, ans + 1, ans - 1, -ans],
    '$n번 합성한 함수의 x의 계수와 상수항을 a, b로 나타내서 비교해.',
    '${n}번 합성하면 x의 계수가 a${_sup(n)}이고 상수항이 b에 관한 식이야. 계수와 상수항을 비교하면 a=${nS(a0)}, b=${nS(b0)}이야. a+b=${nS(ans)}이야.',
  );
}

GenItem? _t4Cycle(Random r) {
  final c = rI(r, -6, 8);
  final x0 = rI(r, -5, 7);
  final big = rI(r, 20, 2030);
  var v = x0;
  for (var i = 0; i < big; i++) {
    v = c - v;
  }
  _chk.ok(v == (big.isEven ? x0 : c - x0), true);
  return _num(
    r,
    _t4,
    'cycle_n',
    'f(x)=${nS(c)}−x일 때 f를 $big번 합성한 함수의 x=${nS(x0)}에서의 값은?',
    v,
    [x0, c - x0, -x0, c + x0, v + 1, v - 1, c],
    '두 번 합성하면 어떻게 되는지 먼저 확인해. 짝수번과 홀수번으로 나뉘어.',
    'f∘f(x)=x이니까 짝수번 합성하면 x, 홀수번 합성하면 f(x)야. $big은 ${big.isEven ? '짝수' : '홀수'}니까 ${nS(v)}이야.',
  );
}

// ───────── 유형 5. 두 그래프로 합성값 읽기 ─────────

String _pts(Map<int, int> m) => [for (final e in m.entries) '(${nS(e.key)}, ${nS(e.value)})'].join(', ');

Map<int, int> _fn(Random r, List<int> keys, {int lo = -4, int hi = 9}) => {for (final k in keys) k: rI(r, lo, hi)};

GenItem? _t5ReadGf(Random r) {
  final ks = ([for (var i = -3; i <= 6; i++) i]..shuffle(r)).take(2).toList()..sort();
  final f = _fn(r, ks);
  final gk = f.values.toSet().toList()..sort();
  final g = _fn(r, [...gk, if (gk.length == 1) gk.first + 1].toSet().toList()..sort());
  final a = pk<int>(r, ks);
  final ans = g[f[a]]!;
  return _num(
    r,
    _t5,
    'read_gf',
    '함수 y=f(x)의 그래프가 점 ${_pts(f)}를 지나고 함수 y=g(x)의 그래프가 점 ${_pts(g)}를 지날 때, (g∘f)(${nS(a)})의 값은?',
    ans,
    [f[a]!, g.values.first, g.values.last, a, ans + 1, ans - 1, g.keys.first],
    'f의 그래프에서 y값을 읽고, 그 값을 g의 x값으로 옮겨서 g의 y값을 읽어.',
    'f(${nS(a)})=${nS(f[a]!)}이고 g(${nS(f[a]!)})=${nS(ans)}이야. 그래서 (g∘f)(${nS(a)})=${nS(ans)}이야.',
  );
}

GenItem? _t5ReadChain(Random r) {
  final a = rI(r, -3, 4);
  final b = rI(r, -3, 6), c = rI(r, -3, 6), d = rI(r, -4, 8);
  final f = {a: b, a + 1: rI(r, -3, 6)};
  final g = {b: c, b + 2: rI(r, -3, 6)};
  final h = {c: d, c - 1: rI(r, -4, 8)};
  final ans = h[g[f[a]!]!]!;
  _chk.ok(ans == d, true);
  return _num(
    r,
    _t5,
    'read_chain',
    '함수 y=f(x), y=g(x), y=h(x)의 그래프가 각각 점 ${_pts(f)}, 점 ${_pts(g)}, 점 ${_pts(h)}를 지날 때, (h∘g∘f)(${nS(a)})의 값은?',
    d,
    [b, c, f[a + 1]!, g[b + 2]!, h[c - 1]!, a, d + 1, d - 1],
    '가장 안쪽 f부터 차례로 읽어. 읽은 y값을 다음 함수의 x값으로 옮겨.',
    'f(${nS(a)})=${nS(b)}, g(${nS(b)})=${nS(c)}, h(${nS(c)})=${nS(d)}이야. 그래서 (h∘g∘f)(${nS(a)})=${nS(d)}야.',
  );
}

GenItem? _t5ReadInv(Random r) {
  final a = rI(r, -3, 5), b = rI(r, -3, 7), c = rI(r, -5, 8);
  if (b == a) return null;
  return _num(
    r,
    _t5,
    'read_inv',
    '함수 y=f(x)의 그래프가 점 (${nS(a)}, ${nS(b)})를 지나고 함수 y=(g∘f)(x)의 그래프가 점 (${nS(a)}, ${nS(c)})를 지날 때, g(${nS(b)})의 값은?',
    c,
    [a, b, -c, c + 1, c - 1, a + b, c + 2],
    '(g∘f)(a)=g(f(a))야. f(a)가 g에 들어가는 값이야.',
    '(g∘f)(${nS(a)})=g(f(${nS(a)}))=g(${nS(b)})=${nS(c)}이야.',
  );
}

GenItem? _t5ReadSum(Random r) {
  final ks = [1, 2, 3, 4];
  final f = {for (final k in ks) k: rI(r, 1, 4)};
  final g = {for (final k in ks) k: rI(r, 1, 4)};
  final a = rI(r, 1, 4), b = rI(r, 1, 4);
  final x = g[f[a]!]!, y = f[g[b]!]!;
  final ans = x + y;
  return _num(
    r,
    _t5,
    'read_sum',
    '함수 y=f(x)의 그래프가 네 점 ${_pts(f)}를 지나고 함수 y=g(x)의 그래프가 네 점 ${_pts(g)}를 지날 때, (g∘f)($a)+(f∘g)($b)의 값은?',
    ans,
    [f[a]! + g[b]!, x, y, g[a]! + f[b]!, ans + 1, ans - 1, ans + 2],
    '두 그래프의 점에서 함숫값을 읽어 안쪽부터 합성해.',
    '(g∘f)($a)=g(${f[a]})=$x이고 (f∘g)($b)=f(${g[b]})=$y야. 합은 $ans야.',
  );
}

GenItem? _t5ViewRead(Random r) {
  final ks = [1, 2, 3, 4];
  final f = {for (final k in ks) k: rI(r, 1, 4)};
  final g = {for (final k in ks) k: rI(r, 1, 4)};
  final sts = <_St>[];
  for (var i = 0; i < 3; i++) {
    final a = rI(r, 1, 4);
    final fg = r.nextBool();
    final v = fg ? g[f[a]!]! : f[g[a]!]!;
    final claim = r.nextBool() ? v : v + pk<int>(r, [-2, -1, 1, 2]);
    sts.add((text: '${fg ? '(g∘f)' : '(f∘g)'}($a)=$claim', ok: claim == v));
  }
  if (!sts.any((e) => e.ok) || sts.every((e) => e.ok)) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (sts[i].ok) i]);
  return txtI(
    r,
    _t5,
    'view_read',
    '함수 y=f(x)의 그래프가 네 점 ${_pts(f)}를 지나고 함수 y=g(x)의 그래프가 네 점 ${_pts(g)}를 지날 때, 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${sts[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '합성의 순서를 지켜서 각각 구해 봐.',
    '${[for (var i = 0; i < 3; i++) '${_names[i]}은 ${sts[i].ok ? '옳아' : '옳지 않아'}'].join(', ')}. 답은 $correct이야.',
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, 'f, g는 {1,2,3,4}에서 자기 자신으로의 함수이고 f(1)=2, f(2)=4, f(3)=1, f(4)=3, g(1)=4, g(2)=3, g(3)=1, g(4)=2일 때, (g∘f)(2)+(f∘g)(3)의 값은?', '4', ['2', '3', '5', '6'], '합성은 안쪽 함수부터 읽어.', '(g∘f)(2)=g(f(2))=g(4)=2이고 (f∘g)(3)=f(g(3))=f(1)=2야. 합은 4야.'),
  _fx(_t1, 'X={1,2,3,4,5}에서 X로의 함수 f가 f(1)=3, f(3)=1, f(2)=5, f(5)=4, f(4)=2일 때, f⁵⁰(2)+f⁵⁰(1)의 값은?', '5', ['3', '4', '6', '7'], '원소를 따라가며 몇 칸짜리 순환인지 찾아.', '2→5→4→2는 세 칸 순환이야. 50=3×16+2라서 f⁵⁰(2)=f²(2)=f(5)=4야. 1→3→1은 두 칸 순환이고 50이 짝수라서 f⁵⁰(1)=1이야. 합은 5야.'),
  _fx(_t1, 'X={1,2,3,4,5}에서 X로의 함수 f가 f(1)=3, f(3)=1, f(2)=5, f(5)=4, f(4)=2일 때, 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\nㄱ. f⁶은 항등함수이다.\nㄴ. f∘f는 항등함수이다.\nㄷ. f³(1)=f(1)이다.', 'ㄱ, ㄷ', ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄴ, ㄷ'], '세 칸 순환과 두 칸 순환의 최소공배수를 생각해.', 'ㄱ은 3과 2의 최소공배수 6번 합성하면 모두 제자리로 와서 참이야. ㄴ은 f(f(2))=f(5)=4≠2라서 거짓이야. ㄷ은 f³(1)=f(f(3))=f(1)=3이고 f(1)=3이라서 참이야.'),
  _fx(_t1, 'X={1,2,3,4,5}에서 X로의 함수 f가 f(1)=3, f(3)=1, f(2)=5, f(5)=4, f(4)=2일 때, fⁿ이 항등함수가 되는 100 이하의 자연수 n의 개수를 구하시오.', '16', ['17', '15', '33', '50'], '순환 길이의 최소공배수의 배수일 때만 항등함수야.', '세 칸 순환이 제자리로 오려면 n이 3의 배수이고 두 칸 순환은 2의 배수여야 해. 그러니까 n은 6의 배수야. 100 이하의 6의 배수는 6×1부터 6×16=96까지 16개야.'),
  _fx(_t2, 'f(x)=2x (x<2), f(x)=x+2 (x≥2)일 때, (f∘f)(1)의 값은?', '4', ['2', '3', '6', '8'], '안쪽 값이 어느 구간에 속하는지 확인해.', 'f(1)=2야. 2≥2라서 f(2)=2+2=4야. 그래서 (f∘f)(1)=4야.'),
  _fx(_t2, 'f(x)=2x+1 (x<1), f(x)=−x+4 (x≥1)이고 g(x)=x²일 때, (f∘g)(−2)+(g∘f)(0)+(f∘f)(1)의 값은?', '2', ['0', '1', '3', '5'], '세 합성값을 따로 구해서 더해.', '(f∘g)(−2)=f(4)=0이야. (g∘f)(0)=g(1)=1이야. (f∘f)(1)=f(3)=1이야. 합은 2야.'),
  _fx(_t2, 'f(x)=ax+2 (x<3), f(x)=x−1 (x≥3)에 대하여 (f∘f)(1)=5를 만족하는 모든 a의 값의 합은?', '1', ['−3', '0', '2', '4'], 'f(1)=a+2가 어느 구간에 속하는지로 나누어 풀어.', 'a<1이면 f(a+2)=a(a+2)+2=5에서 a=1 또는 −3이고 a<1이니까 a=−3이야. a≥1이면 f(a+2)=a+1=5에서 a=4야. 합은 1이야.'),
  _fx(_t2, 'f(x)=x+a (x<2), f(x)=−x+6 (x≥2)에 대하여 (f∘f)(1)≥(f∘f)(2)를 만족하는 정수 a의 값의 합을 구하시오.', '6', ['3', '5', '7', '9'], 'a의 값에 따라 f(1)이 어느 구간에 속하는지 나누어 풀어.', '(f∘f)(2)=f(4)=2야. a<1이면 f(1+a)=1+2a≥2에서 a≥1/2인데 a<1인 정수는 없어. a≥1이면 f(1+a)=5−a≥2에서 a≤3이야. 정수 a는 1, 2, 3이고 합은 6이야.'),
  _fx(_t3, 'f(x)=x²일 때, 방정식 f(f(x))=16의 서로 다른 실근의 개수는?', '2', ['1', '3', '4', '5'], 'f(x)=t로 놓고 t부터 구해.', 'f(t)=t²=16에서 t=4 또는 −4야. f(x)=4이면 x=±2로 2개야. f(x)=−4는 실근이 없어. 모두 2개야.'),
  _fx(_t3, 'f(x)=x²−2x일 때, 방정식 f(f(x))=3의 서로 다른 실근의 개수는?', '3', ['1', '2', '4', '5'], 'f(t)=3의 근 t마다 f(x)=t의 실근을 세어.', 'f(t)=3에서 t=3 또는 −1이야. f(x)=3이면 x=3, −1로 2개야. f(x)=−1이면 x=1로 1개야. 모두 3개야.'),
  _fx(_t3, 'f(x)=|x−2|일 때, 방정식 f(f(x))=1의 서로 다른 실근의 개수는?', '4', ['2', '3', '5', '6'], 'f(t)=1의 근 t부터 구해.', 'f(t)=|t−2|=1에서 t=1 또는 3이야. f(x)=1이면 x=1, 3이고 f(x)=3이면 x=−1, 5야. 겹치는 근이 없어서 모두 4개야.'),
  _fx(_t3, 'X={1,2,3,4,5}에서 X로의 함수 f 중 f∘f=f이고 f(1)=2인 것은 모두 몇 개인지 구하시오.', '23', ['12', '20', '24', '27'], 'f∘f=f이면 치역의 원소 y는 f(y)=y를 만족해.', 'f(1)=2이니까 f(2)=2야. 3, 4, 5 중 f(x)=x인 것이 k개라고 하면, 나머지 3−k개는 고정점 k+1개 중 하나로 가. k=0이면 1가지, k=1이면 12가지, k=2이면 9가지, k=3이면 1가지라서 모두 23개야.'),
  _fx(_t4, 'f(x)=x−3일 때 f를 4번 합성한 함수의 x=10에서의 값은?', '−2', ['1', '2', '7', '22'], 'x에서 3을 4번 빼는 것과 같아.', '10−3×4=−2야.'),
  _fx(_t5, '그래프에서 f(1)=3, g(3)=2일 때 (g∘f)(1)의 값은?', '2', ['1', '3', '5', '6'], 'f의 y값을 읽어서 g의 x값으로 써.', '안쪽 f(1)=3을 g에 넣으면 g(3)=2야.'),
];

AdvUnit buildUnit281() => AdvUnit(
  levelId: 'H-FN-28-1',
  title: '합성함수 [심화]',
  groupLabel: '합성함수 심화',
  tail: '합성은 안쪽 함수부터, 값이 속한 구간을 매번 확인하며 계산해.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '표·그래프로 합성 읽기와 반복 합성', {
      'table_sum': _t1TableSum,
      'iter_perm': _t1IterPerm,
      'view_iter': _t1ViewIter,
      'count_view': _t1CountView,
      'count_n': _t1CountN,
    }),
    AdvTypeDef(_t2, '구간식의 합성과 계수 결정', {
      'piece_val': _t2PieceVal,
      'piece_sum': _t2PieceSum,
      'two_piece': _t2TwoPiece,
      'a_sum': _t2ASum,
      'ineq_a': _t2IneqA,
    }),
    AdvTypeDef(_t3, '합성한 방정식의 해와 함수의 개수', {
      'quad_ff': _t3QuadFF,
      'abs_ff': _t3AbsFF,
      'ff_sum': _t3FFSum,
      'fixed_pts': _t3FixedPts,
      'idem_count': _t3IdemCount,
    }),
    AdvTypeDef(_t4, '반복 합성의 규칙', {
      'shift_n': _t4Shift,
      'mul_n': _t4MulN,
      'find_n': _t4FindN,
      'closed_coeff': _t4ClosedCoeff,
      'cycle_n': _t4Cycle,
    }),
    AdvTypeDef(_t5, '두 그래프로 합성값 읽기', {
      'read_gf': _t5ReadGf,
      'read_chain': _t5ReadChain,
      'read_inv': _t5ReadInv,
      'read_sum': _t5ReadSum,
      'view_read': _t5ViewRead,
    }),
  ],
);