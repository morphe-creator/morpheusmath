import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-27-1 상수함수·항등함수와 합성 [심화]
const _t1 = 'adv_ci_coeff';
const _t2 = 'adv_ci_compose';
const _t3 = 'adv_ci_count_intersect';
const _t4 = 'adv_ci_rational_const';
const _t5 = 'adv_ci_comp_id';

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

String _aOf(String x) => x.replaceAll('x', 'a');

String _frac(int n, int d) {
  final g = n.gcd(d);
  var a = n ~/ g, b = d ~/ g;
  if (b < 0) {
    a = -a;
    b = -b;
  }
  return b == 1 ? nS(a) : '${nS(a)}/$b';
}

// ───────── 유형 1. 상수·항등이 되는 계수 조건 ─────────

({int p, int q, int t, int a0, int b0, int w})? _twoPts(Random r) {
  final p = rI(r, -4, 3), q = p + rI(r, 1, 6);
  final t = rI(r, -3, 3);
  if (t == p || t == q) return null;
  final b0 = rI(r, -8, 8), a0 = -(p + q);
  final w = t * t + a0 * t + b0;
  return (p: p, q: q, t: t, a0: a0, b0: b0, w: w);
}

GenItem? _t1PtsFt(Random r) {
  final k = _twoPts(r);
  if (k == null) return null;
  final found = <(int, int)>[];
  for (var a = -25; a <= 25; a++) {
    for (var b = -90; b <= 90; b++) {
      int f(int x) => x * x + a * x + b;
      if (f(k.p) == f(k.q) && f(k.t) == k.w) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (k.a0, k.b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [k.a0 + k.b0, k.a0 - k.b0, k.a0 * k.b0][ask];
  return _num(
    r,
    _t1,
    'pts_ft',
    'X={${nS(k.p)},${nS(k.q)}}에서 f(x)=x²+ax+b가 상수함수이고 f(${nS(k.t)})=${nS(k.w)}일 때, $what의 값은?',
    ans,
    [k.a0 + k.b0, k.a0 - k.b0, k.a0 * k.b0, k.a0, k.b0, -ans, ans + 1, ans - 1],
    'X의 두 원소에서 함숫값이 같아야 해. 축의 위치부터 구해.',
    'f(${nS(k.p)})=f(${nS(k.q)})에서 a=${nS(k.a0)}이야. f(${nS(k.t)})=${nS(k.w)}에서 b=${nS(k.b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t1PtsConst(Random r) {
  final k = _twoPts(r);
  if (k == null) return null;
  final c = k.p * k.p + k.a0 * k.p + k.b0;
  final found = <(int, int)>[];
  for (var a = -25; a <= 25; a++) {
    for (var b = -90; b <= 90; b++) {
      int f(int x) => x * x + a * x + b;
      if (f(k.p) == c && f(k.q) == c) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (k.a0, k.b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [k.a0 + k.b0, k.a0 - k.b0, k.a0 * k.b0][ask];
  return _num(
    r,
    _t1,
    'pts_const',
    'X={${nS(k.p)},${nS(k.q)}}에서 f(x)=x²+ax+b가 상수 ${nS(c)}을 값으로 갖는 상수함수일 때, $what의 값은?',
    ans,
    [k.a0 + k.b0, k.a0 - k.b0, k.a0 * k.b0, k.a0, k.b0, -ans, ans + 1],
    '두 원소의 함숫값이 같고 그 값이 상수야.',
    'f(${nS(k.p)})=f(${nS(k.q)})에서 a=${nS(k.a0)}이야. f(${nS(k.p)})=${nS(c)}에서 b=${nS(k.b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t1QuadZero(Random r) {
  final t = rI(r, -3, 3);
  final u = rI(r, -4, 4), v = rI(r, -4, 4);
  if (u == t || v == t || u == v) return null;
  final m = zI(r, -3, 3), e = rI(r, -6, 6);
  final ca = quadS(1, -(t + u), t * u), cb = quadS(1, -(t + v), t * v);
  final found = [
    for (var a = -25; a <= 25; a++)
      if ((a - t) * (a - u) == 0 && (a - t) * (a - v) == 0) a,
  ];
  _chk.ok(found.length == 1 && found.first == t, true);
  final c0 = m * t + e;
  final x0 = rI(r, -4, 8);
  return _num(
    r,
    _t1,
    'quad_zero',
    'f(x)=(${_aOf(ca)})x²+(${_aOf(cb)})x+(${_aOf(linS(m, e))}) (정의역은 실수 전체)가 상수함수일 때, f(${nS(x0)})의 값을 구하시오.',
    c0,
    [m * u + e, m * v + e, e, -c0, c0 + 1, c0 - 1, m * (u + v) + e],
    '상수함수이면 x²의 계수와 x의 계수가 모두 0이야.',
    '두 계수를 인수분해하면 공통인 값은 a=${nS(t)}뿐이야. 이때 f(x)=${nS(c0)}이니까 f(${nS(x0)})=${nS(c0)}이야. 한 계수만 0이 되는 a는 안 돼.',
  );
}

GenItem? _t1LinZero(Random r) {
  final s = rI(r, 2, 5);
  final pos = r.nextBool();
  final m = zI(r, -3, 3), e = rI(r, -6, 6);
  final found = [
    for (var a = -25; a <= 25; a++)
      if (a * a - s * s == 0 && (pos ? a > 0 : a < 0)) a,
  ];
  final a0 = pos ? s : -s;
  _chk.ok(found.length == 1 && found.first == a0, true);
  final c0 = m * a0 + e;
  final x0 = rI(r, -4, 8);
  return _num(
    r,
    _t1,
    'lin_zero',
    'f(x)=(${_aOf(quadS(1, 0, -s * s))})x+(${_aOf(linS(m, e))}) (정의역은 실수 전체)가 상수함수이고 a${pos ? '>' : '<'}0일 때, f(${nS(x0)})의 값을 구하시오.',
    c0,
    [m * -a0 + e, e, -c0, c0 + 1, c0 - 1, m * s + e + 1],
    'x의 계수가 0이어야 상수함수야. a의 부호 조건도 확인해.',
    'x의 계수가 0이니까 a²=${s * s}에서 a=±$s이야. a${pos ? '>' : '<'}0이니까 a=${nS(a0)}이야. f(x)=${nS(c0)}이니까 f(${nS(x0)})=${nS(c0)}이야.',
  );
}

GenItem? _t1QuadMin(Random r) {
  final h = rI(r, -3, 3), d = rI(r, 1, 4);
  final p = h - d, q = h + d;
  final a0 = -2 * h, b0 = rI(r, -8, 8);
  final t = rI(r, -4, 4);
  if (t == p || t == q) return null;
  final w = t * t + a0 * t + b0;
  final found = <(int, int)>[];
  for (var a = -25; a <= 25; a++) {
    for (var b = -90; b <= 90; b++) {
      int f(int x) => x * x + a * x + b;
      if (f(p) == f(q) && f(t) == w) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final mn = h * h + a0 * h + b0;
  var grid = 1 << 30;
  for (var x = -40; x <= 40; x++) {
    grid = min(grid, x * x + a0 * x + b0);
  }
  _chk.ok(grid == mn, true);
  return _num(
    r,
    _t1,
    'quad_min',
    '이차함수 f(x)=x²+ax+b에 대하여 X={${nS(p)},${nS(q)}}에서 f가 상수함수이고 f(${nS(t)})=${nS(w)}일 때, 실수 전체에서 f(x)의 최솟값은?',
    mn,
    [b0, w, -mn, mn + 1, mn - 1, a0 + b0],
    'f(${nS(p)})=f(${nS(q)}) 이니까 축은 두 점의 한가운데야.',
    '축이 x=${nS(h)}이니까 a=${nS(a0)}이야. f(${nS(t)})=${nS(w)}에서 b=${nS(b0)}이야. 최솟값은 f(${nS(h)})=${nS(mn)}이야.',
  );
}

// ───────── 유형 2. 합성과 상수·항등 ─────────

List<int> _comp(List<int> f) => [for (final v in f) f[v]];
bool _isConst(List<int> f) => f.every((v) => v == f.first);
bool _isId(List<int> f) {
  for (var i = 0; i < f.length; i++) {
    if (f[i] != i) return false;
  }
  return true;
}

bool _isBij(List<int> f) => f.toSet().length == f.length;
bool _isInc(List<int> f) {
  for (var i = 0; i + 1 < f.length; i++) {
    if (f[i] >= f[i + 1]) return false;
  }
  return true;
}

int _count(int n, int m, bool Function(List<int>) test) {
  var c = 0;
  final f = List<int>.filled(n, 0);
  void rec(int i) {
    if (i == n) {
      if (test(f)) c++;
      return;
    }
    for (var v = 0; v < m; v++) {
      f[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  return c;
}

List<int> _labels(Random r, int n, {int hi = 9}) {
  final all = [for (var i = 1; i <= hi; i++) i]..shuffle(r);
  return all.take(n).toList()..sort();
}

String _setT(List<int> l) => '{${l.join(',')}}';

GenItem? _t2ConstInner(Random r) {
  final c = rI(r, -5, 6);
  final quad = r.nextBool();
  final p = zI(r, -3, 3), q = rI(r, -6, 6), a2 = rI(r, 1, 2);
  int g(int x) => quad ? a2 * x * x + p * x + q : p * x + q;
  final gText = quad ? quadS(a2, p, q) : linS(p, q);
  final t = rI(r, -5, 8);
  final inner = r.nextBool(); // (g∘f)(t) 또는 (f∘g)(t)
  final ans = inner ? g(c) : c;
  final stem = inner
      ? 'f(x)=${nS(c)}, g(x)=$gText일 때, (g∘f)(${nS(t)})의 값은?'
      : 'f(x)=${nS(c)}, g(x)=$gText일 때, (f∘g)(${nS(t)})의 값은?';
  return _num(
    r,
    _t2,
    'const_inner',
    stem,
    ans,
    [g(c), c, g(t), g(g(c)), -ans, ans + 1, ans - 1, g(-c)],
    '합성은 안쪽 함수부터 계산해. 상수함수의 함숫값은 늘 같아.',
    inner
        ? 'f(${nS(t)})=${nS(c)}이니까 (g∘f)(${nS(t)})=g(${nS(c)})=${nS(g(c))}이야.'
        : 'g를 먼저 계산해도 f는 상수함수라서 (f∘g)(${nS(t)})=${nS(c)}이야.',
  );
}

GenItem? _t2CompPerm(Random r) {
  final n = rI(r, 3, 5);
  final lab = _labels(r, n);
  final ia = r.nextInt(n);
  var ic = r.nextInt(n);
  if (ic == ia) ic = (ic + 1) % n;
  final ib = r.nextInt(n);
  // 검증: f가 일대일대응이고 g∘f가 상수이면 g는 상수함수. g(ia)=ib이면 모든 g값이 ib.
  var ok = true;
  final fs = <List<int>>[];
  void perm(List<int> cur, Set<int> used) {
    if (cur.length == n) {
      fs.add(List.of(cur));
      return;
    }
    for (var v = 0; v < n; v++) {
      if (used.contains(v)) continue;
      cur.add(v);
      used.add(v);
      perm(cur, used);
      cur.removeLast();
      used.remove(v);
    }
  }

  perm([], {});
  final gs = <List<int>>[];
  final g = List<int>.filled(n, 0);
  void rec(int i) {
    if (i == n) {
      gs.add(List.of(g));
      return;
    }
    for (var v = 0; v < n; v++) {
      g[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  final vals = <int>{};
  for (final f in fs.take(8)) {
    for (final gg in gs) {
      if (gg[ia] != ib) continue;
      final gf = [for (final v in f) gg[v]];
      if (_isConst(gf)) vals.add(gg[ic]);
    }
  }
  ok = vals.length == 1 && vals.first == ib;
  _chk.ok(ok, true);
  final asksum = r.nextBool();
  final ans = asksum ? lab[ib] * n : lab[ib];
  final X = _setT(lab);
  return _num(
    r,
    _t2,
    'comp_perm',
    'X=$X에서 X로의 두 함수 f, g에 대하여 f는 일대일대응이고 g∘f는 상수함수이다. g(${lab[ia]})=${lab[ib]}일 때, ${asksum ? 'g(${lab.join(')+g(')})의 값은?' : 'g(${lab[ic]})의 값은?'}',
    ans,
    asksum
        ? [lab.fold<int>(0, (x, y) => x + y), lab[ib] * (n - 1), lab[ib] * (n + 1), lab[ib], ans + n, ans - n]
        : [for (final v in lab) v, lab[ic] + 1, lab[ib] + 1],
    'f가 일대일대응이면 f(x)는 X의 모든 원소를 한 번씩 지나가. g∘f가 상수이면 g의 값이 모두 같아.',
    'f가 X의 모든 원소를 지나가니까 g(f(x))가 상수이면 g의 모든 함숫값이 같아. g(${lab[ia]})=${lab[ib]}이니까 g는 늘 ${lab[ib]}이야. 답은 ${nS(ans)}이야.',
  );
}

typedef _Stmt = ({String text, bool Function(List<int>) a, bool Function(List<int>) b, bool truth, String why});

List<_Stmt> _stmts() => [
  (
    text: 'f∘f가 상수함수이면 f는 상수함수이다.',
    a: (f) => _isConst(_comp(f)),
    b: _isConst,
    truth: false,
    why: 'f(1)이 2, f(2)와 f(3)이 3인 f는 f∘f가 상수 3이지만 f는 상수함수가 아니야.',
  ),
  (
    text: 'f가 일대일대응이면 f∘f는 상수함수가 아니다.',
    a: _isBij,
    b: (f) => !_isConst(_comp(f)),
    truth: true,
    why: '일대일대응끼리 합성해도 일대일대응이라서 상수함수가 될 수 없어.',
  ),
  (
    text: 'f∘f가 항등함수이면 f는 일대일대응이다.',
    a: (f) => _isId(_comp(f)),
    b: _isBij,
    truth: true,
    why: 'f(a)=f(b)이면 a=f(f(a))=f(f(b))=b라서 일대일이고, 원소의 개수가 같으니까 일대일대응이야.',
  ),
  (
    text: 'f가 상수함수이면 f∘f는 상수함수이다.',
    a: _isConst,
    b: (f) => _isConst(_comp(f)),
    truth: true,
    why: 'f가 늘 c이면 f∘f는 늘 f(c)라서 상수함수야.',
  ),
  (
    text: 'f∘f가 일대일대응이면 f는 일대일대응이다.',
    a: (f) => _isBij(_comp(f)),
    b: _isBij,
    truth: true,
    why: 'f∘f가 일대일이면 f도 일대일이고, 원소의 개수가 같으니까 일대일대응이야.',
  ),
  (
    text: 'f가 항등함수이면 f∘f는 항등함수이다.',
    a: _isId,
    b: (f) => _isId(_comp(f)),
    truth: true,
    why: 'f(x)=x이면 f(f(x))=x야.',
  ),
  (
    text: 'f∘f가 항등함수이면 f는 항등함수이다.',
    a: (f) => _isId(_comp(f)),
    b: _isId,
    truth: false,
    why: 'f가 두 원소만 서로 바꾸는 일대일대응이면 f∘f는 항등함수지만 f는 항등함수가 아니야.',
  ),
  (
    text: 'f가 일대일함수이면 f∘f는 항등함수이다.',
    a: _isBij,
    b: (f) => _isId(_comp(f)),
    truth: false,
    why: 'f가 원소 세 개를 돌려 보내는 일대일대응이면 f∘f는 항등함수가 아니야.',
  ),
  (
    text: 'f∘f가 상수함수이면 f는 일대일대응이 아니다.',
    a: (f) => _isConst(_comp(f)),
    b: (f) => !_isBij(f),
    truth: true,
    why: 'f가 일대일대응이면 f∘f도 일대일대응이라서 상수함수일 수 없어.',
  ),
  (
    text: 'f가 일대일대응이면 f∘f도 일대일대응이다.',
    a: _isBij,
    b: (f) => _isBij(_comp(f)),
    truth: true,
    why: '일대일대응끼리의 합성은 일대일대응이야.',
  ),
];

bool _holds(_Stmt s, int n) {
  final f = List<int>.filled(n, 0);
  var ok = true;
  void rec(int i) {
    if (!ok) return;
    if (i == n) {
      if (s.a(f) && !s.b(f)) ok = false;
      return;
    }
    for (var v = 0; v < n; v++) {
      f[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  return ok;
}

({List<_Stmt> picks, int n, List<int> lab})? _pickStmts(Random r, int k) {
  final n = rI(r, 3, 4);
  final all = _stmts()..shuffle(r);
  final picks = all.take(k).toList();
  for (final s in picks) {
    _chk.ok(_holds(s, n) == s.truth, true);
  }
  if (!picks.any((s) => s.truth)) return null;
  if (k == 3 && picks.every((s) => s.truth)) return null;
  return (picks: picks, n: n, lab: _labels(r, n));
}

GenItem? _t2ViewComp(Random r) {
  final k = _pickStmts(r, 3);
  if (k == null) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (k.picks[i].truth) i]);
  return txtI(
    r,
    _t2,
    'view_comp',
    'X=${_setT(k.lab)}에서 X로의 함수 f에 대하여 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${k.picks[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '옳지 않은 것은 반례를 하나 찾으면 돼. 옳은 것은 일대일, 상수, 항등의 성질로 확인해.',
    [for (var i = 0; i < 3; i++) '${_names[i]}은 ${k.picks[i].truth ? '옳아' : '옳지 않아'}. ${k.picks[i].why}'].join(' '),
  );
}

GenItem? _t2CountComp(Random r) {
  final k = _pickStmts(r, 4);
  if (k == null) return null;
  final cnt = k.picks.where((s) => s.truth).length;
  return _num(
    r,
    _t2,
    'count_comp',
    'X=${_setT(k.lab)}에서 X로의 함수 f에 대하여 〈보기〉에서 옳은 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${_names[i]}. ${k.picks[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '문장마다 반례가 있는지 확인해.',
    '옳은 것은 $cnt개야. ${[for (var i = 0; i < 4; i++) '${_names[i]}은 ${k.picks[i].truth ? '옳아' : '옳지 않아'}.'].join(' ')}',
    min: 0,
  );
}

// ───────── 유형 3. 개수와 교집합 ─────────

GenItem? _t3ConstOrId(Random r) {
  final n = rI(r, 3, 5);
  final lab = _labels(r, n);
  final v = r.nextInt(3);
  final cnt = switch (v) {
    0 => _count(n, n, (f) => _isConst(f) || _isId(f)),
    1 => _count(n, n, (f) => _isConst(f) || _isBij(f)),
    _ => _count(n, n, (f) => _isBij(f) && !_isId(f)),
  };
  var fact = 1;
  for (var i = 2; i <= n; i++) {
    fact *= i;
  }
  final expect = switch (v) { 0 => n + 1, 1 => n + fact, _ => fact - 1 };
  _chk.ok(cnt == expect, true);
  final cond = switch (v) {
    0 => '상수함수 또는 항등함수',
    1 => '상수함수 또는 일대일대응',
    _ => '항등함수가 아닌 일대일대응',
  };
  return _num(
    r,
    _t3,
    'const_or_id',
    'X=${_setT(lab)}에서 X로의 함수 중 $cond인 것은 모두 몇 개인가?',
    cnt,
    [cnt + 1, cnt - 1, n, fact, pow(n, n).toInt(), cnt + 2, cnt - 2, n * 2],
    '두 조건이 겹치는지 먼저 확인하고, 겹치지 않으면 각각의 개수를 더해.',
    '상수함수는 $n개, 항등함수는 1개, 일대일대응은 $fact개야. 겹치는 것을 빼고 세면 $cnt개야.',
    min: 1,
  );
}

GenItem? _t3ConstOrInc(Random r) {
  final n = rI(r, 2, 3);
  final m = rI(r, n + 1, 5);
  final x = _labels(r, n), y = _labels(r, m);
  final cnt = _count(n, m, (f) => _isConst(f) || _isInc(f));
  var comb = 1;
  for (var i = 0; i < n; i++) {
    comb = comb * (m - i) ~/ (i + 1);
  }
  _chk.ok(cnt == m + comb, true);
  final chain = [for (final v in x) 'f($v)'].join('<');
  return _num(
    r,
    _t3,
    'const_or_inc',
    'X=${_setT(x)}에서 Y=${_setT(y)}로의 함수 f 중 상수함수이거나 $chain인 것은 모두 몇 개인가?',
    cnt,
    [cnt + 1, cnt - 1, m, comb, pow(m, n).toInt(), cnt + 2, cnt - 2],
    '두 조건을 동시에 만족하는 함수가 있는지 확인해.',
    '상수함수는 $m개야. $chain인 함수는 Y에서 원소 $n개를 고르면 크기 순서로 정해지니까 $comb개야. 겹치는 것이 없어서 모두 $cnt개야.',
    min: 1,
  );
}

GenItem? _t3InvFixed(Random r) {
  final n = rI(r, 4, 5);
  final lab = _labels(r, n);
  final swap = r.nextBool();
  final i0 = r.nextInt(n);
  var i1 = r.nextInt(n);
  if (i1 == i0) i1 = (i1 + 1) % n;
  final cnt = _count(n, n, (f) => _isBij(f) && _isId(_comp(f)) && (swap ? f[i0] == i1 : f[i0] == i0));
  List<int> inv = [1, 1, 2, 4, 10, 26];
  final expect = swap ? inv[n - 2] : inv[n - 1];
  _chk.ok(cnt == expect, true);
  final cond = swap ? 'f(${lab[i0]})=${lab[i1]}' : 'f(${lab[i0]})=${lab[i0]}';
  return _num(
    r,
    _t3,
    'inv_fixed',
    'X=${_setT(lab)}에서 X로의 일대일대응 f 중 $cond이고 f∘f가 항등함수인 것은 모두 몇 개인가?',
    cnt,
    [cnt + 1, cnt - 1, inv[n], inv[n - 1] + 1, cnt + 2, cnt * 2, 6],
    'f∘f가 항등함수이면 원소를 두 개씩 맞바꾸거나 그대로 두는 모양이야.',
    swap
        ? '${lab[i0]}과 ${lab[i1]}를 맞바꾸고 나머지 ${n - 2}개는 맞바꾸거나 그대로 두면 되니까 $cnt개야.'
        : '${lab[i0]}은 그대로 두고 나머지 ${n - 1}개를 맞바꾸거나 그대로 두면 되니까 $cnt개야.',
    min: 1,
  );
}

GenItem? _t3CompConst(Random r) {
  final n = rI(r, 3, 5);
  final lab = _labels(r, n);
  final cnt = _count(n, n, (f) => _isConst(_comp(f)));
  // 직접 센 값과 공식(Σ 1,2..)을 비교하지 않고 열거 결과만 쓴다.
  final all = _count(n, n, (f) => true);
  return _num(
    r,
    _t3,
    'comp_const',
    'X=${_setT(lab)}에서 X로의 함수 f 중 f∘f가 상수함수인 것은 모두 몇 개인가?',
    cnt,
    [cnt + 1, cnt - 1, n, all, cnt + n, cnt - n, cnt * 2],
    'f∘f가 상수 c라고 놓고 c마다 세어 봐. f(c)=c이어야 해.',
    'f∘f가 상수 c이면 f(c)=c이고 나머지 원소는 c로 가거나 c로 가는 원소로 가야 해. c마다 센 뒤 합하면 $cnt개야.',
    min: 1,
  );
}

GenItem? _t3InvCount(Random r) {
  final n = rI(r, 3, 5);
  final lab = _labels(r, n);
  final notId = r.nextBool();
  final cnt = _count(n, n, (f) => _isBij(f) && _isId(_comp(f)) && (!notId || !_isId(f)));
  const inv = [1, 1, 2, 4, 10, 26];
  _chk.ok(cnt == inv[n] - (notId ? 1 : 0), true);
  return _num(
    r,
    _t3,
    'inv_count',
    'X=${_setT(lab)}에서 X로의 일대일대응 f 중 f∘f가 항등함수${notId ? '이고 f는 항등함수가 아닌' : '인'} 것은 모두 몇 개인가?',
    cnt,
    [cnt + 1, cnt - 1, inv[n], inv[n] - 1, cnt + 2, cnt * 2],
    '바꾸는 쌍의 개수로 나누어 세어 봐.',
    '바꾸는 쌍이 0개이면 항등함수 1개, 그 이상이면 쌍을 고르는 방법을 세어 합해. ${notId ? '항등함수를 빼면' : '모두 합하면'} $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 4. 분수꼴이 상수함수가 될 조건 ─────────

bool _ratConst(int a, int m, int p, int n) {
  // (ax+m)/(px+n)이 정의되는 모든 정수 x에서 같은 값인지 교차곱으로 확인.
  int? x0;
  for (var x = -9; x <= 9; x++) {
    if (p * x + n == 0) continue;
    if (x0 == null) {
      x0 = x;
      continue;
    }
    if ((a * x + m) * (p * x0 + n) != (a * x0 + m) * (p * x + n)) return false;
  }
  return true;
}

String _ratText(String a, int m, int p, int n) => '($a${m == 0 ? '' : sS(m)})/(${linS(p, n)})';

({int p, int n, int k, int a0, int m}) _ratCore(Random r) {
  final p = pk<int>(r, [1, 2, 3, -1, -2]);
  final n = zI(r, -6, 6);
  final k = zI(r, -5, 5);
  return (p: p, n: n, k: k, a0: k * p, m: k * n);
}

GenItem? _t4RatK(Random r) {
  final c = _ratCore(r);
  if (c.m.abs() > 40) return null;
  final found = [for (var a = -60; a <= 60; a++) if (_ratConst(a, c.m, c.p, c.n)) a];
  _chk.ok(found.length == 1 && found.first == c.a0, true);
  return _num(
    r,
    _t4,
    'rat_k',
    'f(x)=${_ratText('ax', c.m, c.p, c.n)} (x≠${_frac(-c.n, c.p)})가 상수함수일 때, a의 값은?',
    c.a0,
    [c.k, -c.a0, c.m, c.a0 + 1, c.a0 - 1, c.p, c.n],
    '분자가 분모의 상수배여야 해.',
    '${nS(c.m)}=k·(${nS(c.n)})에서 k=${nS(c.k)}이야. a=k·(${nS(c.p)})=${nS(c.a0)}이야. 이때 f(x)=${nS(c.k)}이야.',
  );
}

GenItem? _t4RatQuad(Random r) {
  final rr = rI(r, -3, 2), ss = rr + rI(r, 1, 4);
  final m = pk<int>(r, [1, 1, 2, 3, -1, -2]);
  final a0 = -m * (rr + ss), b0 = m * rr * ss;
  bool isConst(int a, int b) {
    int? x0;
    for (var x = -9; x <= 9; x++) {
      if (x == rr || x == ss) continue;
      if (x0 == null) {
        x0 = x;
        continue;
      }
      final n1 = m * x * x + a * x + b, d1 = (x - rr) * (x - ss);
      final n0 = m * x0 * x0 + a * x0 + b, d0 = (x0 - rr) * (x0 - ss);
      if (n1 * d0 != n0 * d1) return false;
    }
    return true;
  }

  final found = <(int, int)>[];
  for (var a = -70; a <= 70; a++) {
    for (var b = -120; b <= 120; b++) {
      if (isConst(a, b)) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(3);
  final what = ['ab', 'a+b', 'a−b'][ask];
  final ans = [a0 * b0, a0 + b0, a0 - b0][ask];
  final num = '${m == 1 ? '' : (m == -1 ? '−' : nS(m))}x²+ax+b';
  return _num(
    r,
    _t4,
    'rat_quad',
    'f(x)=($num)/(${quadS(1, -(rr + ss), rr * ss)}) (x≠${nS(rr)}, x≠${nS(ss)})가 상수함수일 때, $what의 값은?',
    ans,
    [a0 * b0, a0 + b0, a0 - b0, a0, b0, -ans, ans + 1, ans - 1],
    '분자의 최고차 계수와 분모의 최고차 계수 비가 상수값이야. 분자가 분모의 그 배여야 해.',
    '분자가 분모의 ${nS(m)}배여야 하니까 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야. 이때 f(x)=${nS(m)}이야.',
  );
}

GenItem? _t4ConstValue(Random r) {
  final c = _ratCore(r);
  if (c.m.abs() > 40) return null;
  final found = [for (var a = -60; a <= 60; a++) if (_ratConst(a, c.m, c.p, c.n)) a];
  _chk.ok(found.length == 1 && found.first == c.a0, true);
  var t = rI(r, -4, 5);
  if (c.p * t + c.n == 0) t += 1;
  if (c.p * t + c.n == 0) return null;
  _chk.ok((c.a0 * t + c.m) == c.k * (c.p * t + c.n), true);
  return _num(
    r,
    _t4,
    'const_value',
    'f(x)=${_ratText('ax', c.m, c.p, c.n)} (x≠${_frac(-c.n, c.p)})가 상수함수일 때, f(${nS(t)})의 값은?',
    c.k,
    [c.a0, -c.k, c.m, c.k + 1, c.k - 1, c.n, c.p],
    '상수함수이면 어느 x에서든 값이 같아. 분자가 분모의 몇 배인지 봐.',
    '분자가 분모의 k배이어야 하니까 ${nS(c.m)}=k·(${nS(c.n)})에서 k=${nS(c.k)}이야. 따라서 f(x)는 늘 ${nS(c.k)}이고 f(${nS(t)})=${nS(c.k)}이야.',
  );
}

GenItem? _t4AbFromValue(Random r) {
  final c = zI(r, -5, 5), k = zI(r, -5, 5);
  final a0 = k, b0 = k * c;
  var w = rI(r, -4, 5);
  if (w + c == 0) w += 1;
  final found = <(int, int)>[];
  for (var a = -40; a <= 40; a++) {
    for (var b = -120; b <= 120; b++) {
      if (_ratConst(a, b, 1, c) && a * w + b == k * (w + c)) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [a0 + b0, a0 - b0, a0 * b0][ask];
  return _num(
    r,
    _t4,
    'ab_from_value',
    'f(x)=(ax+b)/(${linS(1, c)}) (x≠${nS(-c)})가 상수함수이고 f(${nS(w)})=${nS(k)}일 때, $what의 값은?',
    ans,
    [a0 + b0, a0 - b0, a0 * b0, a0, b0, -ans, ans + 1],
    '상수함수의 값이 k이면 분자는 분모의 k배야.',
    'f(x)=${nS(k)}이니까 ax+b=${k == 1 ? '' : (k == -1 ? '−' : nS(k))}(${linS(1, c)})이야. a=${nS(a0)}, b=${nS(b0)}이고 $what=${nS(ans)}이야.',
  );
}

GenItem? _t4PickKind(Random r) {
  final c = _ratCore(r);
  if (c.m.abs() > 40) return null;
  final isC = r.nextBool();
  final e = isC ? 0 : pk<int>(r, [-3, -2, -1, 1, 2, 3]);
  final m = c.m + e;
  final ac = c.a0;
  final truth = _ratConst(ac, m, c.p, c.n);
  _chk.ok(truth == isC, true);
  final stem = 'f(x)=${_ratText('${tS(ac, 'x')}', m, c.p, c.n)} (x≠${_frac(-c.n, c.p)})이 상수함수인지 고르시오.'.replaceAll('(${tS(ac, 'x')}', '(${tS(ac, 'x')}');
  final good = isC ? '상수함수이다. 값은 ${nS(c.k)}이다' : '상수함수가 아니다';
  final bads = isC
      ? ['상수함수가 아니다', '항등함수이다', 'x=0에서만 상수이다', '정의되지 않는다']
      : ['상수함수이다. 값은 ${nS(c.k)}이다', '항등함수이다', 'x=0에서만 상수이다', '정의되지 않는다'];
  return txtI(
    r,
    _t4,
    'pick_kind',
    stem,
    good,
    bads,
    '분자가 분모의 상수배인지 확인해. 약분이 되면 상수함수야.',
    isC
        ? '분자 ${tS(ac, 'x')}${sS(m)}이 분모 ${linS(c.p, c.n)}의 ${nS(c.k)}배라서 약분하면 ${nS(c.k)}이야.'
        : '분자가 분모의 상수배가 아니라서 약분이 안 되고, x에 따라 값이 달라져.',
  );
}

// ───────── 유형 5. 합성이 항등함수가 되게 하기 ─────────

String _gText(int a, int b, int d) {
  // g(x)=(a x + b)/d, d>0
  final num = '${a == 1 ? '' : (a == -1 ? '−' : nS(a))}x${b == 0 ? '' : sS(b)}';
  if (d == 1) return 'g(x)=$num';
  if (b == 0) return 'g(x)=$num/$d';
  return 'g(x)=($num)/$d';
}

GenItem? _t5PickG(Random r) {
  final p = pk<int>(r, [2, 3, 4, 2, 3, -2, -3]);
  final q = rI(r, -6, 6);
  // g(x)=(x−q)/p. p<0이면 (−x+q)/|p|.
  final ca = p > 0 ? 1 : -1, cb = p > 0 ? -q : q, cd = p.abs();
  final wr = <(int, int, int)>[
    (1, q, cd),
    (p, -q, 1),
    (-ca, cb, cd),
    (ca, -cb, cd),
    (1, cb, 1),
    (cd, cb, 1),
  ];
  bool isInv(int a, int b, int d) => a * p == d && a * q + b == 0;
  _chk.ok(isInv(ca, cb, cd), true);
  final bads = <String>[];
  for (final w in wr) {
    if (isInv(w.$1, w.$2, w.$3)) continue;
    final t = _gText(w.$1, w.$2, w.$3);
    if (!bads.contains(t) && t != _gText(ca, cb, cd)) bads.add(t);
  }
  if (bads.length < 4) return null;
  return txtI(
    r,
    _t5,
    'pick_g',
    'f(x)=${linS(p, q)}일 때 (g∘f)(x)=x가 되도록 g(x)를 정하면?',
    _gText(ca, cb, cd),
    bads.take(4).toList(),
    'g는 f의 역함수야. y=f(x)를 x에 대해 풀어.',
    'y=${linS(p, q)}에서 x=(y${sS(-q)})/${nS(p)}이야. 문자를 바꾸면 ${_gText(ca, cb, cd)}이야.',
  );
}

GenItem? _t5CompIdG(Random r) {
  final p = pk<int>(r, [2, 3, 4, 5, -2, -3]);
  final q = rI(r, -6, 6);
  final u0 = rI(r, -5, 6);
  final w = p * u0 + q;
  final found = [for (var u = -80; u <= 80; u++) if (p * u + q == w) u];
  _chk.ok(found.length == 1 && found.first == u0, true);
  return _num(
    r,
    _t5,
    'comp_id_g',
    'f(x)=${linS(p, q)}이고 (g∘f)(x)=x일 때, g(${nS(w)})의 값은?',
    u0,
    [-u0, w, p * w + q, u0 + 1, u0 - 1, q, p],
    '(g∘f)(x)=x이면 g(f(x))=x야. f(x)=${nS(w)}가 되는 x를 찾아.',
    'g(f(x))=x이니까 f(x)=${nS(w)}가 되는 x가 g(${nS(w)})야. ${linS(p, q)}=${nS(w)}에서 x=${nS(u0)}이니까 g(${nS(w)})=${nS(u0)}이야.',
  );
}

GenItem? _t5SelfInv(Random r) {
  final b0 = rI(r, -6, 6);
  final p = rI(r, -3, 3);
  var w = -p + b0;
  final found = <(int, int)>[];
  for (var a = -6; a <= 6; a++) {
    for (var b = -40; b <= 40; b++) {
      var ok = true, idf = true;
      for (var x = -6; x <= 6; x++) {
        final fx = a * x + b;
        if (a * fx + b != x) ok = false;
        if (fx != x) idf = false;
      }
      if (ok && !idf && a * p + b == w) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (-1, b0), true);
  var t = rI(r, -5, 6);
  if (t == p) t += 1;
  final ans = -t + b0;
  return _num(
    r,
    _t5,
    'self_inv',
    'f(x)=ax+b에 대하여 f∘f가 항등함수이고 f는 항등함수가 아니다. f(${nS(p)})=${nS(w)}일 때, f(${nS(t)})의 값은?',
    ans,
    [t + b0, -ans, b0, ans + 1, ans - 1, w, ans + 2],
    'f(f(x))=a²x+ab+b=x에서 a와 b의 조건을 구해.',
    'a²=1이고 ab+b=0이야. 항등함수가 아니니까 a=−1이고 b는 임의야. f(${nS(p)})=${nS(w)}에서 b=${nS(b0)}이니까 f(${nS(t)})=${nS(ans)}이야.',
  );
}

GenItem? _t5TableG(Random r) {
  final n = rI(r, 3, 4);
  final lab = _labels(r, n);
  final perm = [for (var i = 0; i < n; i++) i]..shuffle(r);
  if (_isId(perm)) return null;
  // g∘f=항등을 만족하는 g를 모두 찾는다(하나뿐).
  final gs = <List<int>>[];
  final g = List<int>.filled(n, 0);
  void rec(int i) {
    if (i == n) {
      var ok = true;
      for (var x = 0; x < n; x++) {
        if (g[perm[x]] != x) ok = false;
      }
      if (ok) gs.add(List.of(g));
      return;
    }
    for (var v = 0; v < n; v++) {
      g[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  _chk.ok(gs.length == 1, true);
  final i1 = r.nextInt(n);
  var i2 = r.nextInt(n);
  if (i2 == i1) i2 = (i2 + 1) % n;
  final ans = lab[gs.first[lab.indexOf(lab[i1])]] + lab[gs.first[i2]];
  final table = [for (var i = 0; i < n; i++) 'f(${lab[i]})=${lab[perm[i]]}'].join(', ');
  return _num(
    r,
    _t5,
    'table_g',
    'X=${_setT(lab)}에서 X로의 일대일대응 f가 $table이다. (g∘f)(x)=x를 만족하는 함수 g에 대하여 g(${lab[i1]})+g(${lab[i2]})의 값은?',
    ans,
    [lab[i1] + lab[i2], ans + 1, ans - 1, lab[perm[i1]] + lab[perm[i2]], ans + 2, ans - 2, 2 * ans],
    'g(f(x))=x이니까 f가 보내는 값을 거꾸로 되짚으면 돼.',
    'g(${lab[i1]})는 f(x)=${lab[i1]}가 되는 x이고 g(${lab[i2]})는 f(x)=${lab[i2]}가 되는 x야. 두 값을 더하면 $ans이야.',
  );
}

GenItem? _t5CountG(Random r) {
  final n = rI(r, 2, 3);
  final m = rI(r, n + 1, 5);
  final x = _labels(r, n), y = _labels(r, m);
  final inj = r.nextInt(4) != 0;
  final img = [...List.generate(m, (i) => i)]..shuffle(r);
  final f = inj ? img.take(n).toList() : [img.first, ...List.filled(n - 1, img.first)];
  var cnt = 0;
  final g = List<int>.filled(m, 0);
  void rec(int i) {
    if (i == m) {
      var ok = true;
      for (var t = 0; t < n; t++) {
        if (g[f[t]] != t) ok = false;
      }
      if (ok) cnt++;
      return;
    }
    for (var v = 0; v < n; v++) {
      g[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  _chk.ok(cnt == (inj ? pow(n, m - n).toInt() : 0), true);
  final table = [for (var i = 0; i < n; i++) 'f(${x[i]})=${y[f[i]]}'].join(', ');
  return _num(
    r,
    _t5,
    'count_g',
    'X=${_setT(x)}에서 Y=${_setT(y)}로의 함수 f가 $table이다. Y에서 X로의 함수 g 중 g∘f가 X의 항등함수인 것은 모두 몇 개인가?',
    cnt,
    [cnt + 1, cnt - 1, pow(n, m).toInt(), n, m - n, cnt * n, 0, 1],
    'g(f(x))=x인 점에서는 g의 값이 정해져. f가 일대일인지 먼저 확인해.',
    inj
        ? 'f가 일대일이라서 f의 함숫값 ${n}개에서 g의 값이 정해지고, 나머지 ${m - n}개에서는 g의 값을 마음대로 정할 수 있어. $n의 ${m - n}제곱이니까 $cnt개야.'
        : 'f가 일대일이 아니라서 같은 함숫값에서 g의 값이 둘로 갈라져야 해. 그런 g는 없으니까 0개야.',
    min: 0,
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t4, 'f(x)=(ax+10)/(2x+5) (x≠−5/2)가 상수함수일 때, a의 값은?', '4', ['2', '5', '8', '10'], '분자가 분모의 상수배여야 해.', 'ax+10=k(2x+5)에서 2k=a이고 5k=10이니까 k=2, a=4야. 이때 f(x)=2야. a=2는 k의 값이야.'),
  _fx(_t4, 'f(x)=(x²+ax+b)/(x²−x−2) (x≠−1, x≠2)가 상수함수일 때, ab의 값은?', '2', ['−3', '−2', '3', '4'], '최고차 계수가 같으니까 분자와 분모가 같아야 해.', '분자와 분모의 최고차 계수가 모두 1이라서 k=1이야. 분자가 분모와 같으니까 a=−1, b=−2이고 ab=2야.'),
  _fx(_t1, 'X={−1,3}에서 f(x)=x²+ax+b가 상수함수이고 f(1)=−2일 때, a+b의 값은?', '−3', ['−1', '1', '3', '−5'], 'f(−1)=f(3)이니까 축은 x=1이야.', 'f(−1)=f(3)에서 1−a+b=9+3a+b이니까 a=−2야. f(1)=1+a+b=−2에서 b=−1이야. a+b=−3이야.'),
  _fx(_t1, 'f(x)=(a²−a−2)x²+(a²−4)x+3a (정의역은 실수 전체)가 상수함수일 때, f(7)의 값을 구하시오.', '6', ['3', '0', '−3', '12'], '상수함수이면 x²의 계수와 x의 계수가 모두 0이야.', 'a²−a−2=(a−2)(a+1)=0에서 a=2 또는 −1이야. a²−4=(a−2)(a+2)=0에서 a=2 또는 −2야. 둘을 동시에 만족하는 값은 a=2야. f(x)=3a=6이니까 f(7)=6이야. a=−1은 x의 항이 남아.'),
  _fx(_t2, 'f(x)=−2, g(x)=3x−1일 때, (g∘f)(4)의 값은?', '−7', ['−2', '−1', '5', '11'], '안쪽 함수 f부터 계산해.', 'f(4)=−2이니까 (g∘f)(4)=g(−2)=3·(−2)−1=−7이야. (f∘g)(4)는 −2야.'),
  _fx(_t2, 'X={1,2,3}에서 X로의 두 함수 f, g에 대하여 f는 일대일대응이고 g∘f는 상수함수이다. g(1)=2일 때, g(3)의 값은?', '2', ['1', '3', '4', '5'], 'f가 일대일대응이면 f(x)는 1, 2, 3을 한 번씩 지나가.', 'g∘f가 상수이면 g(1), g(2), g(3)이 모두 같아. g(1)=2이니까 g(3)=2야.'),
  _fx(_t2, 'X={1,2,3}에서 X로의 함수 f에 대하여 〈보기〉에서 옳은 것만을 있는 대로 고른 것은?\nㄱ. f∘f가 상수함수이면 f는 상수함수이다.\nㄴ. f가 일대일대응이면 f∘f는 상수함수가 아니다.\nㄷ. f∘f가 항등함수이면 f는 일대일대응이다.', 'ㄴ, ㄷ', ['ㄱ', 'ㄴ', 'ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ'], '옳지 않은 것은 반례를 찾아.', 'ㄱ은 f(1)=2, f(2)=3, f(3)=3이면 f∘f는 상수 3이지만 f는 상수함수가 아니야. ㄴ은 일대일대응끼리의 합성이라 일대일대응이야. ㄷ은 f(a)=f(b)이면 a=b라서 일대일이고, 원소의 개수가 같아서 일대일대응이야.'),
  _fx(_t3, 'X={1,2,3,4}에서 X로의 일대일대응 f 중 f∘f가 항등함수인 것은 모두 몇 개인가?', '10', ['9', '7', '6', '24'], '원소를 두 개씩 맞바꾸거나 그대로 두는 모양이야.', '맞바꾸는 쌍이 0개이면 1개, 한 쌍이면 6개, 두 쌍이면 3개야. 모두 10개야.'),
  _fx(_t3, 'X={1,2,3}에서 X로의 함수 중 상수함수 또는 항등함수인 것은 모두 몇 개인가?', '4', ['1', '3', '5', '27'], '두 조건이 겹치는지 확인해.', '상수함수는 3개, 항등함수는 1개야. 원소가 3개라서 겹치는 함수가 없어. 모두 4개야.'),
  _fx(_t3, 'X={1,2,3}에서 Y={1,2,3,4}로의 함수 f 중 상수함수이거나 f(1)<f(2)<f(3)인 것은 모두 몇 개인가?', '8', ['4', '7', '9', '12'], '두 조건을 동시에 만족하는 함수는 없어.', '상수함수는 4개야. f(1)<f(2)<f(3)인 함수는 Y에서 원소 3개를 고르면 정해지니까 4개야. 합하면 8개야.'),
  _fx(_t3, 'X={1,2,3,4}에서 X로의 일대일대응 f 중 f(1)=1이고 f∘f가 항등함수인 것은 모두 몇 개인가?', '4', ['2', '3', '6', '10'], 'f(1)=1이면 나머지 2, 3, 4만 생각하면 돼.', '2, 3, 4를 그대로 두는 1개, 두 개를 맞바꾸는 3개로 모두 4개야. 10은 f(1)=1 조건이 없을 때의 개수야.'),
  _fx(_t3, 'X={1,2,3,4}에서 X로의 함수 f 중 f∘f가 상수함수인 것은 모두 몇 개인가?', '40', ['24', '36', '44', '64'], 'f∘f가 상수 c라고 놓고 c마다 세어 봐.', 'f∘f가 상수 c이면 f(c)=c야. 나머지 세 원소 중 c로 가는 원소를 j개 정하고 남은 원소는 그 j개 중 하나로 가야 해. j=3이면 1가지, j=2이면 6가지, j=1이면 3가지라서 c마다 10가지야. 모두 4×10=40개야.'),
  _fx(_t4, 'f(x)=(2x+2)/(x+1) (x≠−1)이 상수함수인지 고르시오.', '상수함수이다. 값은 2이다', ['상수함수가 아니다', '항등함수이다', 'x=0에서만 상수이다', '정의되지 않는다'], '분자가 분모의 상수배인지 확인해.', '2(x+1)/(x+1)=2야. x≠−1에서 약분되니까 상수함수야.'),
  _fx(_t5, 'f(x)=2x+1일 때 (g∘f)(x)=x가 되도록 g(x)를 정하면?', 'g(x)=(x−1)/2', ['g(x)=2x−1', 'g(x)=x/2', 'g(x)=−2x+1', 'g(x)=x+1'], 'g는 f의 역함수야.', 'y=2x+1에서 x=(y−1)/2이야. 문자를 바꾸면 g(x)=(x−1)/2야.'),
];

AdvUnit buildUnit271() => AdvUnit(
  levelId: 'H-FN-27-1',
  title: '상수함수·항등함수와 합성 [심화]',
  groupLabel: '상수함수·항등함수 심화',
  tail: '상수함수는 모든 x가 같은 값으로 가고, 항등함수는 f(x)=x야.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '상수·항등이 되는 계수 조건', {
      'pts_ft': _t1PtsFt,
      'pts_const': _t1PtsConst,
      'quad_zero': _t1QuadZero,
      'lin_zero': _t1LinZero,
      'quad_min': _t1QuadMin,
    }),
    AdvTypeDef(_t2, '합성과 상수·항등', {
      'const_inner': _t2ConstInner,
      'comp_perm': _t2CompPerm,
      'view_comp': _t2ViewComp,
      'count_comp': _t2CountComp,
    }),
    AdvTypeDef(_t3, '개수와 교집합', {
      'const_or_id': _t3ConstOrId,
      'const_or_inc': _t3ConstOrInc,
      'inv_fixed': _t3InvFixed,
      'comp_const': _t3CompConst,
      'inv_count': _t3InvCount,
    }),
    AdvTypeDef(_t4, '분수꼴이 상수함수가 될 조건', {
      'rat_k': _t4RatK,
      'rat_quad': _t4RatQuad,
      'const_value': _t4ConstValue,
      'ab_from_value': _t4AbFromValue,
      'pick_kind': _t4PickKind,
    }),
    AdvTypeDef(_t5, '합성이 항등함수가 되게 하기', {
      'pick_g': _t5PickG,
      'comp_id_g': _t5CompIdG,
      'self_inv': _t5SelfInv,
      'table_g': _t5TableG,
      'count_g': _t5CountG,
    }),
  ],
);