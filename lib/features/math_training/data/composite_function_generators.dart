import 'dart:math';

import 'package:morpheusmath/features/math_training/data/compose_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

String _n(int v) => GenKit.n(v);
String _s(int v) => GenKit.signed(v);
int _rng(Random r, int lo, int hi) => GenKit.range(r, lo, hi);
int _nz(Random r, int lo, int hi) => GenKit.nonZero(r, lo, hi);
T _pick<T>(Random r, List<T> xs) => GenKit.pick(r, xs);
String _t(int c, String v) => GenKit.term(c, v);
String _sg(String term) => term.startsWith('−') ? term : '+$term';

/// H-FN-28 합성함수 파라미터 생성기. 정답은 만들 때마다 다시 계산해 확인한다.
abstract final class CompositeGenerators {
  static final check = GenCheck();

  static const modes = <String, List<String>>{
    'comp_value': ['lin', 'triple', 'unknown', 'combo'],
    'comp_expr': ['form', 'inner', 'outer', 'same'],
    'comp_domain_count': ['range_sum', 'a_count', 'piece', 'count_fn'],
    'comp_order_compare': ['diff', 'exprdiff', 'eqsol', 'view'],
    'comp_commute_const': ['unk_b', 'unk_ab', 'const_g', 'which'],
    'comp_table': ['chain', 'sum', 'count', 'solve'],
    'comp_repeat_basic': ['add', 'mul', 'affine', 'find_k'],
  };

  static List<GenItem> generate({
    required String typeId,
    required int count,
    required Random random,
  }) {
    final ms = modes[typeId];
    if (ms == null || count <= 0) return const [];
    final seen = <String>{};
    final out = <GenItem>[];
    var turn = random.nextInt(ms.length);
    var guard = 0;
    while (out.length < count && guard < count * 80) {
      guard++;
      final mode = ms[turn % ms.length];
      turn++;
      final item = _make(typeId, mode, random);
      if (item == null) continue;
      if (!seen.add(GenKit.stemKey(item.stem))) continue;
      out.add(item);
    }
    return out;
  }

  static GenItem? _make(String typeId, String mode, Random r) =>
      _fns['$typeId.$mode']?.call(r);

  static final Map<String, GenItem? Function(Random)> _fns = {
    'comp_value.lin': _vLin,
    'comp_value.triple': _vTriple,
    'comp_value.unknown': _vUnknown,
    'comp_value.combo': _vCombo,
    'comp_expr.form': _eForm,
    'comp_expr.inner': _eInner,
    'comp_expr.outer': _eOuter,
    'comp_expr.same': _eSame,
    'comp_domain_count.range_sum': _dRangeSum,
    'comp_domain_count.a_count': _dACount,
    'comp_domain_count.piece': _dPiece,
    'comp_domain_count.count_fn': _dCountFn,
    'comp_order_compare.diff': _oDiff,
    'comp_order_compare.exprdiff': _oExprDiff,
    'comp_order_compare.eqsol': _oEqSol,
    'comp_order_compare.view': _oView,
    'comp_commute_const.unk_b': _cUnkB,
    'comp_commute_const.unk_ab': _cUnkAb,
    'comp_commute_const.const_g': _cConstG,
    'comp_commute_const.which': _cWhich,
    'comp_table.chain': _tChain,
    'comp_table.sum': _tSum,
    'comp_table.count': _tCount,
    'comp_table.solve': _tSolve,
    'comp_repeat_basic.add': _rAdd,
    'comp_repeat_basic.mul': _rMul,
    'comp_repeat_basic.affine': _rAffine,
    'comp_repeat_basic.find_k': _rFindK,
  };

  static String _pw(int base, int times) =>
      times <= 0 ? '1' : List.filled(times, '$base').join('×');

  // ── comp_value ───────────────────────────────────────────────
  static GenItem? _vLin(Random r) {
    final f = Lf(_nz(r, -3, 4), _rng(r, -6, 6));
    final g = Lf(_nz(r, -3, 4), _rng(r, -6, 6));
    final quad = r.nextBool();
    final c = _rng(r, -5, 5);
    final k = _rng(r, -3, 4);
    final gs = quad ? GenKit.poly([1, 0, c]) : g.s;
    int gv(int x) => quad ? x * x + c : g.at(x);
    final gf = r.nextBool();
    final ans = gf ? gv(f.at(k)) : f.at(gv(k));
    final viaExpr = quad
        ? (gf
              ? GenKit.evalPoly([f.a * f.a, 2 * f.a * f.b, f.b * f.b + c], k)
              : GenKit.evalPoly([f.a, 0, f.a * c + f.b], k))
        : (gf ? g.after(f).at(k) : f.after(g).at(k));
    check.ok(ans == viaExpr, true);
    final other = gf ? f.at(gv(k)) : gv(f.at(k));
    final name = gf ? 'g∘f' : 'f∘g';
    final inner = gf ? f.at(k) : gv(k);
    final outerFn = gf ? 'g' : 'f';
    return GenKit.numItem(
      r,
      'comp_value',
      'lin',
      'f(x)=${f.s}, g(x)=$gs일 때, ($name)(${_n(k)})의 값은?',
      ans,
      [other, f.at(k) + gv(k), gv(k), f.at(k), ans + 1],
      '안쪽 함수부터 한 겹씩 계산',
      '(g∘f)(x)=g(f(x))처럼 안쪽 함수를 먼저 계산해. ${gf ? 'f' : 'g'}(${_n(k)})=${_n(inner)}이고 $outerFn(${_n(inner)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _vTriple(Random r) {
    final f = Lf(_nz(r, -2, 3), _rng(r, -3, 3));
    final g = Lf(_nz(r, -3, 3), _rng(r, -4, 4));
    final quad = r.nextBool();
    final c = _rng(r, -5, 5);
    final h = Lf(_nz(r, -3, 3), _rng(r, -5, 5));
    final k = _rng(r, -2, 4);
    int hv(int x) => quad ? x * x + c : h.at(x);
    final hs = quad ? GenKit.poly([1, 0, c]) : h.s;
    final a1 = f.at(k);
    final a2 = g.at(a1);
    final ans = hv(a2);
    final gf = g.after(f);
    final viaExpr = quad ? (gf.at(k) * gf.at(k) + c) : h.after(gf).at(k);
    check.ok(ans == viaExpr, true);
    final cands = [
      hv(f.at(g.at(k))),
      f.at(g.at(hv(k))),
      g.at(f.at(hv(k))),
      hv(g.at(k)),
      hv(a1),
    ];
    return GenKit.numItem(
      r,
      'comp_value',
      'triple',
      'f(x)=${f.s}, g(x)=${g.s}, h(x)=$hs일 때, (h∘g∘f)(${_n(k)})의 값은?',
      ans,
      cands,
      'f, g, h 순서로 안쪽부터 계산',
      '안쪽부터 차례로 구해. f(${_n(k)})=${_n(a1)}, g(${_n(a1)})=${_n(a2)}, h(${_n(a2)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _vUnknown(Random r) {
    final a = _rng(r, 1, 4);
    final b = _rng(r, 1, 3);
    final c = _rng(r, -5, 3);
    final t = _rng(r, 2, 4);
    final v = (a + b) * (a + b) + c;
    var sols = 0;
    for (var x = 1; x <= 30; x++) {
      if ((x + b) * (x + b) + c == v) sols++;
    }
    check.ok(sols == 1, true);
    final ans = a * (t * t + c) + b;
    final cands = [
      (a * t + b) * (a * t + b) + c,
      a * t * t + c,
      a * (t * t + c),
      ans + a,
      ans - b,
    ];
    return GenKit.numItem(
      r,
      'comp_value',
      'unknown',
      'f(x)=ax+$b (a>0), g(x)=${GenKit.poly([1, 0, c])}에 대하여 (g∘f)(1)=${_n(v)}일 때, (f∘g)(${_n(t)})의 값은?',
      ans,
      cands,
      '(g∘f)(1)로 a를 먼저 구함',
      '(g∘f)(1)=g(a+$b)=(a+$b)²${_s(c)}=${_n(v)}에서 (a+$b)²=${_n(v - c)}이야. a>0이므로 a+$b=${a + b}이고 a=$a이야. f(x)=${Lf(a, b).s}이고 g(${_n(t)})=${_n(t * t + c)}이라서 (f∘g)(${_n(t)})=f(${_n(t * t + c)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _vCombo(Random r) {
    final f = Lf(_nz(r, -3, 4), _rng(r, -5, 5));
    final g = Lf(_nz(r, -3, 4), _rng(r, -5, 5));
    final p = _rng(r, -2, 3);
    final q = _rng(r, -2, 3);
    if (p == q) return null;
    final minus = r.nextInt(3) == 0;
    final gf = g.after(f);
    final fg = f.after(g);
    final v1 = g.at(f.at(p));
    final v2 = f.at(g.at(q));
    check.ok(v1 == gf.at(p) && v2 == fg.at(q), true);
    final ans = minus ? v1 - v2 : v1 + v2;
    final op = minus ? '−' : '+';
    final cands = [
      minus ? f.at(g.at(p)) - g.at(f.at(q)) : f.at(g.at(p)) + g.at(f.at(q)),
      minus ? v2 - v1 : v1 + v2 + 1,
      minus ? v1 + v2 : v1 - v2,
      f.at(p) + g.at(q),
      ans + 2,
    ];
    return GenKit.numItem(
      r,
      'comp_value',
      'combo',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (g∘f)(${_n(p)})$op(f∘g)(${_n(q)})의 값은?',
      ans,
      cands,
      '두 합성값을 따로 구한 뒤 합침',
      '(g∘f)(${_n(p)})=g(f(${_n(p)}))=g(${_n(f.at(p))})=${_n(v1)}이야. (f∘g)(${_n(q)})=f(g(${_n(q)}))=f(${_n(g.at(q))})=${_n(v2)}이야. 그러니까 ${_n(v1)}$op${v2 < 0 ? '(${_n(v2)})' : _n(v2)}=${_n(ans)}이야.',
    );
  }
  // ── comp_expr ────────────────────────────────────────────────
  static GenItem? _eForm(Random r) {
    final f = Lf(_pick(r, [1, 2, 3, -1, -2]), _nz(r, -4, 4));
    final quad = r.nextBool();
    final gf = r.nextBool();
    final c = _rng(r, -4, 5);
    final g = Lf(_pick(r, [2, 3, -1, -2, 4]), _rng(r, -5, 5));
    String right;
    final wrongs = <String>[];
    String gStr;
    if (quad) {
      gStr = GenKit.poly([1, 0, c]);
      final gfC = [f.a * f.a, 2 * f.a * f.b, f.b * f.b + c];
      final fgC = [f.a, 0, f.a * c + f.b];
      right = GenKit.poly(gf ? gfC : fgC);
      check.ok(
        GenKit.evalPoly(gf ? gfC : fgC, 3) ==
            (gf ? (f.at(3) * f.at(3) + c) : f.at(3 * 3 + c)),
        true,
      );
      wrongs.addAll([
        GenKit.poly(gf ? fgC : gfC),
        GenKit.poly([f.a * f.a, 0, f.b * f.b + c]),
        GenKit.poly([f.a * f.a, f.a * f.b, f.b * f.b + c]),
        GenKit.poly([1, f.a + f.b, c]),
        GenKit.poly([f.a, 0, c + f.b]),
      ]);
    } else {
      gStr = g.s;
      final comp = gf ? g.after(f) : f.after(g);
      right = comp.s;
      check.ok(comp.at(2) == (gf ? g.at(f.at(2)) : f.at(g.at(2))), true);
      final other = gf ? f.after(g) : g.after(f);
      wrongs.addAll([
        other.s,
        Lf(f.a + g.a, f.b + g.b).s,
        Lf(f.a * g.a, comp.b + 1).s,
        Lf(f.a * g.a, comp.b - 1).s,
        Lf(comp.a, f.b * g.b).s,
      ]);
    }
    final name = gf ? 'g∘f' : 'f∘g';
    return GenKit.textItem(
      r,
      'comp_expr',
      'form',
      'f(x)=${f.s}, g(x)=$gStr일 때, ($name)(x)는?',
      right,
      wrongs,
      '바깥 함수의 x 자리에 안쪽 식을 통째로 넣음',
      '${gf ? '(g∘f)(x)=g(f(x))' : '(f∘g)(x)=f(g(x))'}니까 바깥 함수의 x 자리에 안쪽 식을 괄호째 넣어. 정리한 식은 $right.',
    );
  }

  static GenItem? _eInner(Random r) {
    final f = Lf(_pick(r, [2, 3, 4, -2, -3]), _rng(r, -4, 4));
    final g = Lf(_pick(r, [2, 3, -1, -2, 4]), _rng(r, -4, 4));
    final comp = f.after(g);
    final k = _rng(r, -2, 4);
    final ans = g.at(k);
    final viaSolve = (comp.a * k + comp.b - f.b);
    check.ok(viaSolve % f.a == 0 && viaSolve ~/ f.a == ans, true);
    final cands = [
      comp.at(k),
      ans + 1,
      ans - 1,
      comp.a * k + comp.b - f.b,
      (comp.a * k + comp.b) ~/ f.a,
    ];
    return GenKit.numItem(
      r,
      'comp_expr',
      'inner',
      'f(x)=${f.s}이고 (f∘g)(x)=${comp.s}일 때, g(${_n(k)})의 값은?',
      ans,
      cands,
      'f(g(x))에서 g(x)를 한 덩어리로 봄',
      '(f∘g)(x)=f(g(x))=${GenKit.term(f.a, 'g(x)')}${f.b == 0 ? '' : _s(f.b)}이야. 이것이 ${comp.s}와 같으니까 g(x)=${g.s}이야. 그러니까 g(${_n(k)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _eOuter(Random r) {
    final p = _pick(r, [1, 1, 2]);
    final q = _nz(r, -4, 4);
    final u = _rng(r, -4, 4);
    final w = _rng(r, -5, 5);
    final f = Lf(p, q);
    final comp = [p * p, 2 * p * q + u * p, q * q + u * q + w];
    final x0 = _rng(r, -2, 3);
    final k = f.at(x0);
    final ans = k * k + u * k + w;
    check.ok(GenKit.evalPoly(comp, x0) == ans, true);
    final cands = [
      GenKit.evalPoly(comp, k),
      GenKit.evalPoly(comp, x0 + 1),
      ans + 1,
      ans - 1,
      x0 * x0 + u * x0 + w,
    ];
    return GenKit.numItem(
      r,
      'comp_expr',
      'outer',
      'f(x)=${f.s}이고 (g∘f)(x)=${GenKit.poly(comp)}일 때, g(${_n(k)})의 값은?',
      ans,
      cands,
      'f(x)=${_n(k)}가 되는 x를 찾음',
      'g(${_n(k)})는 f(x)=${_n(k)}일 때 (g∘f)(x)의 값이야. ${f.s}=${_n(k)}에서 x=${_n(x0)}이야. 그러니까 g(${_n(k)})=(g∘f)(${_n(x0)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _eSame(Random r) {
    final a = _rng(r, 2, 4);
    final b = _nz(r, -3, 3);
    final c = a * a;
    final d = b * (a + 1);
    var sols = 0;
    for (var x = 1; x <= 20; x++) {
      if (x * x == c && d % (x + 1) == 0) sols++;
    }
    check.ok(sols == 1, true);
    final k = _rng(r, -2, 4);
    final ans = a * k + b;
    final cands = [
      c * k + d,
      ans + 1,
      ans - 1,
      a * k,
      -a * k + b,
    ];
    return GenKit.numItem(
      r,
      'comp_expr',
      'same',
      'f(x)=ax+b (a>0)에 대하여 (f∘f)(x)=${GenKit.lin(c, d)}일 때, f(${_n(k)})의 값은?',
      ans,
      cands,
      '(f∘f)(x)=a²x+ab+b와 비교',
      '(f∘f)(x)=f(ax+b)=a²x+ab+b야. a²=$c이고 a>0이니까 a=$a이야. ab+b=b(a+1)=${_n(d)}에서 b=${_n(b)}이야. f(x)=${Lf(a, b).s}이라서 f(${_n(k)})=${_n(ans)}이야.',
    );
  }

  // ── comp_domain_count ────────────────────────────────────────
  static GenItem? _dRangeSum(Random r) {
    final u = _rng(r, 0, 2);
    final p = _rng(r, 0, 2);
    final c = _pick(r, [0, 1, -1, 2]);
    final domF = [u + 1, u + 2, u + 3];
    final fv = [for (final x in domF) x + p];
    final lo = fv.first - _rng(r, 0, 1);
    final hi = fv.last + _rng(r, 0, 1);
    final domG = [for (var x = lo; x <= hi; x++) x];
    final vals = <int>{for (final v in fv) v * v + c};
    final ans = vals.fold<int>(0, (a, b) => a + b);
    check.ok(fv.every(domG.contains), true);
    final sumG = <int>{for (final x in domG) x * x + c}.fold<int>(0, (a, b) => a + b);
    final cands = [
      sumG,
      fv.fold<int>(0, (a, b) => a + b),
      [for (final v in fv) v * v + c].fold<int>(0, (a, b) => a + b) + 1,
      ans + 2,
      ans - 1,
    ];
    final fText = p == 0 ? 'x' : 'x+$p';
    return GenKit.numItem(
      r,
      'comp_domain_count',
      'range_sum',
      'f(x)=$fText (정의역 {${domF.join(',')}}), g(x)=${GenKit.poly([1, 0, c])} (정의역 {${domG.join(',')}})일 때, g∘f의 치역의 모든 원소의 합은?',
      ans,
      cands,
      'f의 값이 g의 정의역 안에 있는지 확인',
      'f의 값은 ${fv.join(', ')}이고 모두 g의 정의역에 있어. g∘f의 값은 ${[for (final v in fv) 'g(${_n(v)})=${_n(v * v + c)}'].join(', ')}이야. 서로 다른 값을 모두 더하면 ${_n(ans)}이야.',
      min: 1,
    );
  }

  static GenItem? _dACount(Random r) {
    final slope = _pick(r, [1, 1, 2]);
    final dom = _pick(r, [
      [1, 2, 3],
      [0, 1, 2],
      [1, 2, 3, 4],
      [2, 3, 4],
    ]);
    final lo = _rng(r, 0, 4);
    final hi = lo + _rng(r, 5, 9);
    var brute = 0;
    for (var a = -40; a <= 40; a++) {
      final vs = [for (final x in dom) slope * x + a];
      if (vs.every((v) => v >= lo && v <= hi)) brute++;
    }
    final span = slope * (dom.last - dom.first);
    final ans = max(0, hi - lo - span + 1);
    check.ok(ans == brute, true);
    if (ans < 2) return null;
    final fText = slope == 1 ? 'x+a' : '${slope}x+a';
    return GenKit.numItem(
      r,
      'comp_domain_count',
      'a_count',
      'f(x)=$fText (정의역 {${dom.join(',')}})와 g (정의역 {x|$lo≤x≤$hi})에 대하여 g∘f가 정의되도록 하는 정수 a의 개수는?',
      ans,
      [ans + 1, ans - 1, hi - lo + 1, hi - lo - span, ans + 2],
      'f의 치역이 g의 정의역에 포함되어야 함',
      'f의 값은 ${dom.map((x) => '${slope * x}+a').join(', ')}이야. 가장 작은 값 ≥ $lo, 가장 큰 값 ≤ $hi이어야 해. a의 범위가 ${hi - lo - span + 1}개의 정수를 담아서 $ans개야.',
      min: 0,
    );
  }

  static GenItem? _dPiece(Random r) {
    final m = _pick(r, [2, 3, 4, 5]);
    final pm = _pick(r, [2, 3]);
    int f(int x) => x <= 0 ? x + m : pm * x;
    final s = -_rng(r, 1, 6);
    final t = _rng(r, 1, 4);
    final v1 = f(f(s));
    final v2 = f(f(t));
    final ans = v1 + v2;
    int f2(int x) {
      if (x > 0) return pm * x;
      return x + m;
    }
    check.ok(f2(f2(s)) + f2(f2(t)) == ans, true);
    final cands = [
      f(s) + f(t),
      (s + m) + pm * pm * t,
      pm * pm * s + pm * pm * t,
      ans + 1,
      ans - 2,
    ];
    return GenKit.numItem(
      r,
      'comp_domain_count',
      'piece',
      'f(x)=x+$m (x≤0), f(x)=${pm}x (x>0)일 때, (f∘f)(${_n(s)})+(f∘f)(${_n(t)})의 값은?',
      ans,
      cands,
      '안쪽 값이 어느 범위인지 보고 식을 고름',
      'f(${_n(s)})=${_n(f(s))}이고 ${_n(f(s))}는 ${f(s) <= 0 ? '0 이하' : '0보다 커'}서 f(${_n(f(s))})=${_n(v1)}이야. f($t)=${f(t)}이고 ${f(t)}는 0보다 커서 f(${f(t)})=${_n(v2)}이야. 그러니까 ${_n(v1)}+${_n(v2)}=${_n(ans)}이야.',
      min: null,
    );
  }

  static GenItem? _dCountFn(Random r) {
    final n = _pick(r, [3, 3, 4]);
    final labs = GenKit.labels(r, n);
    final e = GenKit.labelStr(labs.first);
    final e2 = GenKit.labelStr(labs[1]);
    final total = GenKit.ipow(n, n);
    final kind = _pick(r, ['A', 'B', 'D', 'E']);
    var brute = 0;
    final img = List<int>.filled(n, 0);
    for (var code = 0; code < total; code++) {
      var v = code;
      for (var i = 0; i < n; i++) {
        img[i] = v % n;
        v ~/= n;
      }
      final ff0 = img[img[0]];
      final ok = switch (kind) {
        'A' => img[0] != 0 && ff0 == 0,
        'B' => ff0 == 0,
        'D' => ff0 != 0,
        _ => img[0] == 1 && img[1] == 0,
      };
      if (ok) brute++;
    }
    final a = (n - 1) * GenKit.ipow(n, n - 2);
    final b = GenKit.ipow(n, n - 1) + a;
    final ans = switch (kind) {
      'A' => a,
      'B' => b,
      'D' => total - b,
      _ => GenKit.ipow(n, n - 2),
    };
    check.ok(ans == brute, true);
    final cond = switch (kind) {
      'A' => 'f($e)≠$e이고 (f∘f)($e)=$e인',
      'B' => '(f∘f)($e)=$e인',
      'D' => '(f∘f)($e)≠$e인',
      _ => 'f($e)=$e2이고 (f∘f)($e)=$e인',
    };
    final why = switch (kind) {
      'A' => 'f($e)는 $e가 아닌 ${n - 1}가지 중 하나이고, 그러면 f(그 값)=$e로 정해져. 나머지 ${n - 2}개는 각각 $n가지야. ${n - 1}×${_pw(n, n - 2)}=$ans개야.',
      'B' => 'f($e)=$e이면 나머지 ${n - 1}개가 자유라서 ${_pw(n, n - 1)}개이고, f($e)≠$e이면 ${n - 1}×${_pw(n, n - 2)}=$a개야. 합이 $ans개야.',
      'D' => '전체 ${_pw(n, n)}=$total개에서 (f∘f)($e)=$e인 $b개를 빼면 $ans개야.',
      _ => 'f($e)=$e2이면 f($e2)=$e로 정해져. 나머지 ${n - 2}개는 각각 $n가지라서 ${_pw(n, n - 2)}=$ans개야.',
    };
    return GenKit.numItem(
      r,
      'comp_domain_count',
      'count_fn',
      'X=${GenKit.setLabels(labs)}에서 X로의 함수 f 중 $cond 것은 모두 몇 개인가?',
      ans,
      [total, GenKit.ipow(n, n - 1), ans + n, ans - 1, a + b, (n - 1) * n],
      '조건에 맞게 f의 값을 차례로 정함',
      why,
      min: 0,
    );
  }

  // ── comp_order_compare ───────────────────────────────────────
  static GenItem? _oDiff(Random r) {
    final f = Lf(_nz(r, -3, 4), _rng(r, -5, 5));
    final quad = r.nextInt(3) == 0;
    final g = Lf(_nz(r, -3, 4), _rng(r, -5, 5));
    final c = _rng(r, -4, 4);
    final k = _rng(r, -3, 4);
    int gv(int x) => quad ? x * x + c : g.at(x);
    final fg = f.at(gv(k));
    final gf = gv(f.at(k));
    final ans = fg - gf;
    if (ans == 0) return null;
    if (!quad) check.ok(f.after(g).at(k) - g.after(f).at(k) == ans, true);
    final gs = quad ? GenKit.poly([1, 0, c]) : g.s;
    return GenKit.numItem(
      r,
      'comp_order_compare',
      'diff',
      'f(x)=${f.s}, g(x)=$gs일 때, (f∘g)(${_n(k)})−(g∘f)(${_n(k)})의 값은?',
      ans,
      [-ans, 0, fg, gf, ans + 1],
      '두 순서를 각각 계산해서 비교',
      '(f∘g)(${_n(k)})=f(g(${_n(k)}))=f(${_n(gv(k))})=${_n(fg)}이야. (g∘f)(${_n(k)})=g(f(${_n(k)}))=g(${_n(f.at(k))})=${_n(gf)}이야. 그러니까 차는 ${_n(ans)}이야.',
    );
  }

  static GenItem? _oExprDiff(Random r) {
    final f = Lf(_nz(r, -3, 4), _rng(r, -5, 5));
    final g = Lf(_nz(r, -3, 4), _rng(r, -5, 5));
    final ans = f.after(g).b - g.after(f).b;
    if (f.after(g).a != g.after(f).a || ans == 0) return null;
    for (final x in [-2, 0, 3]) {
      check.ok(f.at(g.at(x)) - g.at(f.at(x)) == ans, true);
    }
    return GenKit.numItem(
      r,
      'comp_order_compare',
      'exprdiff',
      'f(x)=${f.s}, g(x)=${g.s}일 때, 모든 실수 x에 대하여 (f∘g)(x)−(g∘f)(x)의 값은?',
      ans,
      [-ans, 0, ans + 1, ans - 1, f.b - g.b],
      '두 합성식의 x의 계수는 같고 상수항만 다름',
      '(f∘g)(x)=${f.after(g).s}이고 (g∘f)(x)=${g.after(f).s}이야. x의 계수가 같아서 차는 상수 ${_n(ans)}이야.',
    );
  }

  static GenItem? _oEqSol(Random r) {
    final q = _pick(r, [-5, -3, -1, 1, 3, 5, 7]);
    final c = _rng(r, 0, 3);
    final x0 = (1 - q) ~/ 2;
    final lhs = (x0 * x0 + c) + q;
    final rhs = (x0 + q) * (x0 + q) + c;
    check.ok(lhs == rhs, true);
    final gs = GenKit.poly([1, 0, c]);
    return GenKit.numItem(
      r,
      'comp_order_compare',
      'eqsol',
      'f(x)=x${_s(q)}, g(x)=$gs일 때, (f∘g)(x)=(g∘f)(x)를 만족하는 실수 x의 값은?',
      x0,
      [q, -q, 1 - q, (q - 1), x0 + 1, -x0],
      '두 합성식을 전개해서 같게 놓음',
      '(f∘g)(x)=${GenKit.poly([1, 0, c + q])}이고 (g∘f)(x)=${GenKit.poly([1, 2 * q, q * q + c])}이야. 같게 놓으면 ${_n(2 * q)}x=${_n(q - q * q)}에서 x=${_n(x0)}이야.',
    );
  }

  static const _viewPool = <(String, bool, String)>[
    ('(g∘f)(x)=g(f(x))이다.', true, '안쪽 f를 먼저 계산하니까 g(f(x))야.'),
    ('(g∘f)(x)=f(g(x))이다.', false, '순서가 반대야. g∘f는 f를 먼저 적용해.'),
    ('g∘f=f∘g가 항상 성립한다.', false, '합성은 교환법칙이 성립하지 않아.'),
    ('h∘(g∘f)=(h∘g)∘f이다.', true, '결합법칙은 성립해.'),
    ('g∘f가 정의되려면 f의 치역이 g의 정의역에 포함되어야 한다.', true, '합성이 가능한 조건이야.'),
    ('g∘f가 정의되려면 g의 치역이 f의 정의역에 포함되어야 한다.', false, '치역과 정의역의 방향이 반대야.'),
    ('(f∘f)(x)=f(f(x))이다.', true, 'f를 두 번 적용한 거야.'),
    ('(f∘f)(x)=(f(x))²이다.', false, 'f(f(x))와 f(x)의 제곱은 달라.'),
  ];

  static GenItem? _oView(Random r) {
    final idx = List<int>.generate(_viewPool.length, (i) => i)..shuffle(r);
    final pick = idx.take(3).toList();
    final askTrue = r.nextBool();
    final good = <int>[
      for (var i = 0; i < 3; i++)
        if (_viewPool[pick[i]].$2 == askTrue) i,
    ];
    if (good.isEmpty) return null;
    final correct = GenKit.combo(good);
    final wrongs = <String>[
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. ${_viewPool[pick[i]].$1}',
    ].join('\n');
    final why = [
      for (var i = 0; i < 3; i++)
        '${names[i]}은 ${_viewPool[pick[i]].$2 ? '옳아' : '옳지 않아'}. ${_viewPool[pick[i]].$3}',
    ].join(' ');
    return GenKit.textItem(
      r,
      'comp_order_compare',
      'view',
      '합성이 가능한 함수 f, g, h에 대하여 〈보기〉에서 ${askTrue ? '옳은' : '옳지 않은'} 것만을 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrongs,
      '각 문장이 합성의 정의와 맞는지 확인',
      '$why 그러니까 ${askTrue ? '옳은' : '옳지 않은'} 것은 $correct이야.',
    );
  }

  // ── comp_commute_const ───────────────────────────────────────
  static GenItem? _cUnkB(Random r) {
    final p = _pick(r, [2, 3, 4, -1, -2, -3]);
    final q = _nz(r, -6, 6);
    final m = _pick(r, [2, 3, 4, -1, -2, -3]);
    if ((q * (m - 1)) % (p - 1) != 0) return null;
    final b = q * (m - 1) ~/ (p - 1);
    if (b.abs() > 9) return null;
    final f = Lf(p, q);
    final g = Lf(m, b);
    check.ok(f.after(g) == g.after(f), true);
    final cands = [q, -b, b + 1, b - 1, q * (m - 1), p - 1 + b];
    return GenKit.numItem(
      r,
      'comp_commute_const',
      'unk_b',
      'f(x)=${f.s}, g(x)=${GenKit.lin(m, 0)}+b에 대하여 f∘g=g∘f가 성립할 때, 상수 b의 값은?',
      b,
      cands,
      '두 합성식의 상수항을 비교',
      '(f∘g)(x)=${_t(p * m, 'x')}${_sg(_t(p, 'b'))}${_s(q)}이고 (g∘f)(x)=${_t(m * p, 'x')}${_s(m * q)}+b야. 상수항을 같게 놓으면 ${_t(p, 'b')}${_s(q)}=${_n(m * q)}+b에서 b=${_n(b)}이야.',
    );
  }

  static GenItem? _cUnkAb(Random r) {
    final p = _pick(r, [2, 3, 4, -2, -3]);
    final q = _nz(r, -5, 5);
    final a = _pick(r, [2, 3, 4, 5, -2, -3]);
    if ((q * (a - 1)) % (p - 1) != 0) return null;
    final b = q * (a - 1) ~/ (p - 1);
    final k = _pick(r, [1, 2, 3, -1]);
    final denom = k * (p - 1) + q;
    final v = a * k + b;
    if (denom == 0) return null;
    final num = v * (p - 1) + q;
    check.ok(num % denom == 0 && num ~/ denom == a, true);
    final f = Lf(p, q);
    check.ok(f.after(Lf(a, b)) == Lf(a, b).after(f), true);
    final prod = r.nextBool();
    final ans = prod ? a * b : a + b;
    final key = prod ? 'ab' : 'a+b';
    final cands = [
      prod ? a + b : a * b,
      -ans,
      ans + 1,
      ans - 1,
      prod ? a - b : a * b - 1,
    ];
    return GenKit.numItem(
      r,
      'comp_commute_const',
      'unk_ab',
      'f(x)=${f.s}, g(x)=ax+b에 대하여 g($k)=${_n(v)}이고 f∘g=g∘f일 때, $key의 값은?',
      ans,
      cands,
      'f∘g=g∘f의 상수항 조건과 g(k) 조건을 연립',
      '(f∘g)(x)=${_n(p)}(ax+b)${_s(q)}이고 (g∘f)(x)=a(${f.s})+b야. 상수항을 비교하면 ${_n(p)}b${_s(q)}=${_t(q, 'a')}+b이야. 여기에 g($k)=${_t(k, 'a')}+b=${_n(v)}를 연립하면 a=${_n(a)}, b=${_n(b)}이야. 그러니까 $key=${_n(ans)}이야.',
    );
  }

  static GenItem? _cConstG(Random r) {
    final p = _pick(r, [2, 3, 4, -1, -2, -3]);
    final c = _nz(r, -5, 5);
    final q = c * (1 - p);
    if (q == 0 || q.abs() > 20) return null;
    final f = Lf(p, q);
    check.ok(f.at(c) == c, true);
    final cands = [q, -c, p + q, c + 1, c - 1, q ~/ p];
    return GenKit.numItem(
      r,
      'comp_commute_const',
      'const_g',
      'f(x)=${f.s}, g(x)=c (c는 상수)에 대하여 f∘g=g∘f일 때, c의 값은?',
      c,
      cands,
      'f∘g는 f(c), g∘f는 c',
      '(f∘g)(x)=f(c)=${_t(p, 'c')}${_s(q)}이고 (g∘f)(x)=c야. 같게 놓으면 ${_t(p, 'c')}${_s(q)}=c에서 ${_t(p - 1, 'c')}=${_n(-q)}이므로 c=${_n(c)}이야.',
    );
  }

  static GenItem? _cWhich(Random r) {
    final p = _pick(r, [2, 3, 4, -1, -2, -3]);
    final q = _nz(r, -6, 6);
    final f = Lf(p, q);
    bool commutes(Lf g) => f.after(g) == g.after(f);
    final goods = <Lf>[];
    for (var m = -3; m <= 4; m++) {
      if (m == 0 || m == 1) continue;
      final num = q * (m - 1);
      if (num % (p - 1) != 0) continue;
      final g = Lf(m, num ~/ (p - 1));
      if (g == f || g.b.abs() > 9) continue;
      goods.add(g);
    }
    if (goods.isEmpty) return null;
    final good = _pick(r, goods);
    check.ok(commutes(good), true);
    final wrongs = <Lf>[];
    var guard = 0;
    while (wrongs.length < 4 && guard < 200) {
      guard++;
      final g = Lf(_nz(r, -3, 4), _rng(r, -6, 6));
      if (commutes(g) || wrongs.contains(g) || g == good) continue;
      wrongs.add(g);
    }
    if (wrongs.length < 4) return null;
    return GenKit.textItem(
      r,
      'comp_commute_const',
      'which',
      'f(x)=${f.s}일 때, f∘g=g∘f를 만족하는 일차함수 g(x)는?',
      'g(x)=${good.s}',
      [for (final w in wrongs) 'g(x)=${w.s}'],
      '두 합성식의 x의 계수와 상수항을 비교',
      'g(x)=mx+n이라 하면 (f∘g)(x)=${_t(p * good.a, 'x')}${_sg(_t(p, 'n'))}${_s(q)}이고 (g∘f)(x)=${_t(good.a * p, 'x')}${_s(good.a * q)}+n이야. 상수항이 같으려면 ${_t(p - 1, 'n')}=${_n(q * (good.a - 1))}이어야 해. g(x)=${good.s}가 이 조건을 만족해.',
    );
  }

  // ── comp_table ───────────────────────────────────────────────
  static List<int> _fam(Random r) => _pick(r, [
    [1, 2, 3],
    [1, 2, 3, 4],
    [2, 3, 4],
    [1, 3, 5],
    [0, 1, 2],
  ]);

  static List<int> _map(Random r, List<int> xs) {
    for (var t = 0; t < 40; t++) {
      final m = [for (var i = 0; i < xs.length; i++) xs[r.nextInt(xs.length)]];
      if (m.toSet().length >= 2) return m;
    }
    return List<int>.from(xs);
  }

  static String _defs(String name, List<int> xs, List<int> m) =>
      [for (var i = 0; i < xs.length; i++) '$name(${xs[i]})=${m[i]}'].join(', ');

  static int _ap(List<int> xs, List<int> m, int x) => m[xs.indexOf(x)];

  static GenItem? _tChain(Random r) {
    final xs = _fam(r);
    final f = _map(r, xs);
    final g = _map(r, xs);
    final a = _pick(r, xs);
    final gf = r.nextBool();
    final first = gf ? f : g;
    final second = gf ? g : f;
    final mid = _ap(xs, first, a);
    final ans = _ap(xs, second, mid);
    final cands = [
      _ap(xs, gf ? g : f, _ap(xs, gf ? g : f, a)),
      _ap(xs, first, a),
      _ap(xs, second, a),
      _ap(xs, first, _ap(xs, second, a)),
      _ap(xs, first, mid),
    ];
    final name = gf ? 'g∘f' : 'f∘g';
    final step1 = gf ? 'f' : 'g';
    final step2 = gf ? 'g' : 'f';
    return GenKit.numItem(
      r,
      'comp_table',
      'chain',
      'X={${xs.join(',')}}에서 X로의 함수 f, g가 ${_defs('f', xs, f)}, ${_defs('g', xs, g)}이다. ($name)($a)의 값은?',
      ans,
      cands,
      '안쪽 함수의 값을 먼저 읽고 바깥 함수에 다시 넣음',
      '$step1($a)=$mid이고 $step2($mid)=$ans이야. 그러니까 ($name)($a)=$ans이야.',
    );
  }

  static GenItem? _tSum(Random r) {
    final xs = _fam(r);
    final f = _map(r, xs);
    final g = _map(r, xs);
    final kinds = ['g∘f', 'f∘g', 'f∘f', 'g∘g'];
    final terms = <(String, int)>[];
    for (var i = 0; i < 3; i++) {
      terms.add((_pick(r, kinds), _pick(r, xs)));
    }
    int ev(String k, int a) {
      int ap(String fn, int x) => fn == 'f' ? _ap(xs, f, x) : _ap(xs, g, x);
      return ap(k[0], ap(k[2], a));
    }
    final vals = [for (final t in terms) ev(t.$1, t.$2)];
    final ans = vals.fold<int>(0, (a, b) => a + b);
    final desc = [for (final t in terms) '(${t.$1})(${t.$2})'].join('+');
    final why = [
      for (var i = 0; i < 3; i++)
        '(${terms[i].$1})(${terms[i].$2})=${terms[i].$1[0]}(${terms[i].$1[2]}(${terms[i].$2}))=${vals[i]}',
    ].join('이고 ');
    final cands = [ans + 1, ans - 1, ans + 2, ans - 2, ans + xs.length];
    return GenKit.numItem(
      r,
      'comp_table',
      'sum',
      'X={${xs.join(',')}}에서 X로의 함수 f, g가 ${_defs('f', xs, f)}, ${_defs('g', xs, g)}이다. $desc의 값은?',
      ans,
      cands,
      '항마다 안쪽부터 읽어 더함',
      '$why이야. 그러니까 합은 $ans이야.',
      min: 0,
    );
  }

  static GenItem? _tCount(Random r) {
    final xs = _fam(r);
    final f = _map(r, xs);
    final g = _map(r, xs);
    var ans = 0;
    final same = <int>[];
    for (final x in xs) {
      if (_ap(xs, g, _ap(xs, f, x)) == _ap(xs, f, _ap(xs, g, x))) {
        ans++;
        same.add(x);
      }
    }
    final cands = [ans + 1, ans - 1, xs.length, ans + 2, 0];
    final detail = [
      for (final x in xs)
        'x=$x일 때 ${_ap(xs, g, _ap(xs, f, x))}와 ${_ap(xs, f, _ap(xs, g, x))}',
    ].join(', ');
    return GenKit.numItem(
      r,
      'comp_table',
      'count',
      'X={${xs.join(',')}}에서 X로의 함수 f, g가 ${_defs('f', xs, f)}, ${_defs('g', xs, g)}이다. (g∘f)(x)=(f∘g)(x)를 만족하는 X의 원소 x의 개수는?',
      ans,
      cands,
      '각 x마다 두 합성값을 비교',
      '각 x에서 (g∘f)(x)와 (f∘g)(x)의 값을 차례로 구하면 $detail이야. ${same.isEmpty ? '같은 x가 없어서 0개야.' : '같은 x는 ${same.join(', ')}라서 $ans개야.'}',
      min: 0,
    );
  }

  static GenItem? _tSolve(Random r) {
    final xs = _fam(r);
    final f = _map(r, xs);
    final g = _map(r, xs);
    final v = _pick(r, xs);
    final sol = [
      for (final x in xs)
        if (_ap(xs, g, _ap(xs, f, x)) == v) x,
    ];
    if (sol.isEmpty) return null;
    final ans = sol.fold<int>(0, (a, b) => a + b);
    final cands = [ans + 1, ans - 1, xs.fold<int>(0, (a, b) => a + b), ans + 2, v];
    return GenKit.numItem(
      r,
      'comp_table',
      'solve',
      'X={${xs.join(',')}}에서 X로의 함수 f, g가 ${_defs('f', xs, f)}, ${_defs('g', xs, g)}이다. (g∘f)(x)=$v를 만족하는 x의 값의 합은?',
      ans,
      cands,
      'g의 값이 $v가 되는 x부터 거꾸로 찾음',
      '각 x에서 g(f(x))를 구하면 ${[for (final x in xs) 'x=$x일 때 ${_ap(xs, g, _ap(xs, f, x))}'].join(', ')}이야. $v가 되는 x는 ${sol.join(', ')}이라서 합은 $ans이야.',
      min: 0,
    );
  }

  // ── comp_repeat_basic ────────────────────────────────────────
  static String _rep(int n) => List.filled(n, 'f').join('∘');

  static GenItem? _rAdd(Random r) {
    final k = _nz(r, -3, 5);
    final n = _pick(r, [3, 3, 4, 5]);
    final a = _rng(r, -3, 5);
    var v = a;
    for (var i = 0; i < n; i++) {
      v = v + k;
    }
    check.ok(v == a + n * k, true);
    final ans = a + n * k;
    return GenKit.numItem(
      r,
      'comp_repeat_basic',
      'add',
      'f(x)=x${_s(k)}일 때, (${_rep(n)})(${_n(a)})의 값은?',
      ans,
      [a + k, a + (n - 1) * k, a + (n + 1) * k, a * n + k, ans - k],
      'f를 한 번 쓸 때마다 ${_n(k)}씩 더해짐',
      'f를 $n번 쓰면 ${_n(a)}에 ${_n(k)}를 $n번 더하는 거야. ${_n(a)}${_s(n * k)}=${_n(ans)}이야.',
    );
  }

  static GenItem? _rMul(Random r) {
    final p = _pick(r, [2, 3, -2, -1]);
    final n = _pick(r, [3, 4]);
    final a = _nz(r, -3, 3);
    var v = a;
    for (var i = 0; i < n; i++) {
      v *= p;
    }
    final ans = GenKit.ipow(p, n) * a;
    check.ok(v == ans, true);
    return GenKit.numItem(
      r,
      'comp_repeat_basic',
      'mul',
      'f(x)=${GenKit.term(p, 'x')}일 때, (${_rep(n)})(${_n(a)})의 값은?',
      ans,
      [p * a, GenKit.ipow(p, n - 1) * a, GenKit.ipow(p, n + 1) * a, p * n * a, -ans],
      'f를 한 번 쓸 때마다 ${_n(p)}배가 됨',
      'f를 $n번 쓰면 ${_n(a)}에 ${_n(p)}를 $n번 곱하는 거야. 그러니까 ${_n(ans)}이야.',
    );
  }

  static GenItem? _rAffine(Random r) {
    final f = Lf(_pick(r, [2, 3, -1, -2]), _nz(r, -3, 3));
    final n = f.a.abs() >= 3 ? 2 : _pick(r, [2, 3]);
    final k = _rng(r, -2, 3);
    var v = k;
    var comp = const Lf(1, 0);
    for (var i = 0; i < n; i++) {
      v = f.at(v);
      comp = f.after(comp);
    }
    check.ok(comp.at(k) == v, true);
    final once = f.at(k);
    return GenKit.numItem(
      r,
      'comp_repeat_basic',
      'affine',
      'f(x)=${f.s}일 때, (${_rep(n)})(${_n(k)})의 값은?',
      v,
      [once, f.at(f.at(f.at(k))) + 1, v + 1, v - 1, f.a * f.a * k + f.b],
      '한 번 쓸 때마다 결과를 다시 f에 넣음',
      '${[for (var i = 0, x = k; i < n; i++) 'f(${_n(x)})=${_n(x = f.at(x))}'].join(', ')}이야. 그러니까 ${_n(v)}이야.',
    );
  }

  static GenItem? _rFindK(Random r) {
    final k = _nz(r, -3, 5);
    final n = _pick(r, [3, 3, 4]);
    final a = _rng(r, -3, 5);
    final v = a + n * k;
    final c = _rng(r, -2, 6);
    final ans = c + k;
    return GenKit.numItem(
      r,
      'comp_repeat_basic',
      'find_k',
      'f(x)=x+k이고 (${_rep(n)})(${_n(a)})=${_n(v)}일 때, f(${_n(c)})의 값은?',
      ans,
      [c + n * k, c + 1, c - 1, v - c, ans + k],
      'f를 n번 쓰면 x에 nk가 더해짐',
      '(${_rep(n)})(x)=x+${n}k야. ${_n(a)}+${n}k=${_n(v)}에서 k=${_n(k)}이야. 그러니까 f(${_n(c)})=${_n(ans)}이야.',
    );
  }
}
