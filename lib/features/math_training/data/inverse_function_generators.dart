import 'dart:math';

import 'package:morpheusmath/features/math_training/data/compose_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

String _n(int v) => GenKit.n(v);
String _s(int v) => GenKit.signed(v);
int _rng(Random r, int lo, int hi) => GenKit.range(r, lo, hi);
int _nz(Random r, int lo, int hi) => GenKit.nonZero(r, lo, hi);
T _pick<T>(Random r, List<T> xs) => GenKit.pick(r, xs);
String _t(int c, String v) => GenKit.term(c, v);

/// H-FN-29 역함수 파라미터 생성기. 정답은 만들 때마다 다시 계산해 확인한다.
abstract final class InverseGenerators {
  static final check = GenCheck();

  static const modes = <String, List<String>>{
    'inv_value_expr': ['value', 'expr', 'unk', 'find_a'],
    'inv_compose': ['ginv', 'finvg', 'eq', 'triple'],
    'inv_graph_yx': ['pt', 'meet', 'restrict', 'selfinv'],
    'inv_restrict_domain': ['val', 'choose', 'amin', 'exist'],
    'inv_of_compose': ['val', 'expr', 'order', 'eq'],
    'inv_swap': ['back', 'sum', 'view', 'table'],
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
    'inv_value_expr.value': _vValue,
    'inv_value_expr.expr': _vExpr,
    'inv_value_expr.unk': _vUnk,
    'inv_value_expr.find_a': _vFindA,
    'inv_compose.ginv': _cGinv,
    'inv_compose.finvg': _cFinvg,
    'inv_compose.eq': _cEq,
    'inv_compose.triple': _cTriple,
    'inv_graph_yx.pt': _gPt,
    'inv_graph_yx.meet': _gMeet,
    'inv_graph_yx.restrict': _gRestrict,
    'inv_graph_yx.selfinv': _gSelfInv,
    'inv_restrict_domain.val': _rVal,
    'inv_restrict_domain.choose': _rChoose,
    'inv_restrict_domain.amin': _rAmin,
    'inv_restrict_domain.exist': _rExist,
    'inv_of_compose.val': _oVal,
    'inv_of_compose.expr': _oExpr,
    'inv_of_compose.order': _oOrder,
    'inv_of_compose.eq': _oEq,
    'inv_swap.back': _sBack,
    'inv_swap.sum': _sSum,
    'inv_swap.view': _sView,
    'inv_swap.table': _sTable,
  };

  /// 역함수의 값을 f(x)=y를 직접 찾아 구한다(검산용).
  static int? _bruteInv(Lf f, int y) {
    for (var x = -400; x <= 400; x++) {
      if (f.at(x) == y) return x;
    }
    return null;
  }

  static Lf _lf(Random r, {List<int>? slopes, int bLo = -6, int bHi = 6}) =>
      Lf(_pick(r, slopes ?? [2, 3, 4, 5, -2, -3]), _rng(r, bLo, bHi));

  static String _vertex(int p) => p == 0 ? 'x²' : '(${GenKit.lin(1, -p)})²';

  static String _setX(String cmp, int v) => '{x|x$cmp${_n(v)}}';

  // ── inv_value_expr ───────────────────────────────────────────
  static GenItem? _vValue(Random r) {
    final f = _lf(r);
    final t = _rng(r, -4, 5);
    final c = f.at(t);
    check.ok(_bruteInv(f, c) == t, true);
    return GenKit.numItem(
      r,
      'inv_value_expr',
      'value',
      'f(x)=${f.s}일 때, f⁻¹(${_n(c)})의 값은?',
      t,
      [f.at(c), c, -t, t + 1, c - f.b, f.a],
      'f⁻¹(c)는 f(x)=c인 x의 값',
      'f⁻¹(${_n(c)})는 f(x)=${_n(c)}인 x의 값이야. ${f.s}=${_n(c)}에서 x=${_n(t)}이야. 그러니까 f⁻¹(${_n(c)})=${_n(t)}이야.',
    );
  }

  static GenItem? _vExpr(Random r) {
    final f = Lf(_pick(r, [2, 3, 4, 5, -2, -3]), _nz(r, -6, 6));
    final right = f.invS;
    for (final x in [3, -4, 7]) {
      final y = f.at(x);
      final back = f.inv(y);
      check.ok(back == x, true);
    }
    final wrongs = <String>[
      Lf(f.a, -f.b).invS,
      GenKit.lin(f.a, -f.b),
      '1/(${f.s})',
      Lf(-f.a, f.b).invS,
      '(x${_s(-f.b)})/${f.b.abs()}',
      Lf(f.a, f.b + 1).invS,
    ];
    return GenKit.textItem(
      r,
      'inv_value_expr',
      'expr',
      'f(x)=${f.s}의 역함수 f⁻¹(x)는?',
      right,
      wrongs,
      'y=f(x)에서 x를 y로 나타낸 뒤 x와 y를 바꿈',
      'y=${f.s}에서 x를 y로 나타내면 x=${f.invS.replaceAll('x', 'y')}이야. x와 y를 바꾸면 f⁻¹(x)=$right이야.',
    );
  }

  static GenItem? _vUnk(Random r) {
    final f = Lf(_rng(r, 1, 4), _rng(r, -5, 5));
    final q = _rng(r, -3, 4);
    final s = q + _nz(r, -3, 3);
    final p = f.at(q);
    final rr = f.at(s);
    final a = (p - rr) ~/ (q - s);
    check.ok(a == f.a && (p - rr) % (q - s) == 0, true);
    final t = _rng(r, -3, 5);
    final ans = f.at(t);
    return GenKit.numItem(
      r,
      'inv_value_expr',
      'unk',
      '일차함수 f(x)=ax+b (a>0)에 대하여 f⁻¹(${_n(p)})=${_n(q)}, f⁻¹(${_n(rr)})=${_n(s)}일 때, f(${_n(t)})의 값은?',
      ans,
      [f.at(t + 1), ans + f.a, ans - 1, p + rr, -ans, f.inv(t) ?? ans + 3],
      'f⁻¹(c)=d는 f(d)=c',
      'f⁻¹(${_n(p)})=${_n(q)}에서 f(${_n(q)})=${_n(p)}이고 f⁻¹(${_n(rr)})=${_n(s)}에서 f(${_n(s)})=${_n(rr)}이야. 연립하면 a=${_n(f.a)}, b=${_n(f.b)}야. f(x)=${f.s}라서 f(${_n(t)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _vFindA(Random r) {
    final a = _nz(r, -4, 4);
    final c = _nz(r, -5, 5);
    final t = _nz(r, -3, 3);
    final v = a * t + c;
    final u = _rng(r, -3, 4);
    final w = a * u + c;
    if (u == t) return null;
    final f = Lf(a, c);
    check.ok(_bruteInv(f, v) == t && _bruteInv(f, w) == u, true);
    return GenKit.numItem(
      r,
      'inv_value_expr',
      'find_a',
      'f(x)=ax${_s(c)}에 대하여 f⁻¹(${_n(v)})=${_n(t)}일 때, f⁻¹(${_n(w)})의 값은?',
      u,
      [-u, u + 1, u - 1, w, t, a],
      'f⁻¹(c)=d를 f(d)=c로 바꿔 a를 구함',
      'f⁻¹(${_n(v)})=${_n(t)}에서 f(${_n(t)})=${_n(v)}이야. ${_t(t, 'a')}${_s(c)}=${_n(v)}에서 a=${_n(a)}이야. f(x)=${f.s}이고 f(x)=${_n(w)}에서 x=${_n(u)}이야. 그러니까 f⁻¹(${_n(w)})=${_n(u)}이야.',
    );
  }
  // ── inv_compose ──────────────────────────────────────────────
  static GenItem? _cGinv(Random r) {
    final f = _lf(r);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4]);
    final x0 = _rng(r, -3, 5);
    final v = f.at(x0);
    check.ok(_bruteInv(f, v) == x0, true);
    final ans = g.at(x0);
    final wrongGinv = f.inv(g.at(v));
    return GenKit.numItem(
      r,
      'inv_compose',
      'ginv',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (g∘f⁻¹)(${_n(v)})의 값은?',
      ans,
      [g.at(v), wrongGinv ?? ans + 2, f.at(g.at(x0)), x0, ans + 1, -ans],
      '안쪽의 f⁻¹부터 계산',
      '(g∘f⁻¹)(${_n(v)})=g(f⁻¹(${_n(v)}))야. f⁻¹(${_n(v)})는 f(x)=${_n(v)}인 x라서 ${_n(x0)}이야. g(${_n(x0)})=${_n(ans)}이야.',
    );
  }

  static GenItem? _cFinvg(Random r) {
    final f = _lf(r, slopes: [2, 3, 4, -2, -3]);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4]);
    final v = _rng(r, -3, 5);
    final gv = g.at(v);
    final ans = f.inv(gv);
    if (ans == null) return null;
    check.ok(_bruteInv(f, gv) == ans, true);
    return GenKit.numItem(
      r,
      'inv_compose',
      'finvg',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (f⁻¹∘g)(${_n(v)})의 값은?',
      ans,
      [f.at(gv), g.inv(f.at(v)) ?? ans + 2, gv, ans + 1, ans - 1, -ans],
      'g를 먼저 적용하고 f⁻¹를 적용',
      '(f⁻¹∘g)(${_n(v)})=f⁻¹(g(${_n(v)}))야. g(${_n(v)})=${_n(gv)}이고 f⁻¹(${_n(gv)})는 f(x)=${_n(gv)}인 x라서 ${_n(ans)}이야.',
    );
  }

  static GenItem? _cEq(Random r) {
    final f = _lf(r, slopes: [2, 3, 4, -2, -3]);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4]);
    final x0 = _rng(r, -3, 5);
    final t = f.inv(g.at(x0));
    if (t == null) return null;
    check.ok(f.inv(g.at(x0)) == t && _bruteInv(f, g.at(x0)) == t, true);
    return GenKit.numItem(
      r,
      'inv_compose',
      'eq',
      'f(x)=${f.s}, g(x)=${g.s}에 대하여 (f⁻¹∘g)(a)=${_n(t)}일 때, a의 값은?',
      x0,
      [f.at(t), t, x0 + 2, x0 + 1, x0 - 1, -x0],
      'f⁻¹(g(a))=t이면 g(a)=f(t)',
      '(f⁻¹∘g)(a)=f⁻¹(g(a))=${_n(t)}이면 g(a)=f(${_n(t)})=${_n(f.at(t))}이야. ${g.s.replaceAll('x', 'a')}=${_n(f.at(t))}에서 a=${_n(x0)}이야.',
    );
  }

  static GenItem? _cTriple(Random r) {
    final f = _lf(r, slopes: [2, 3, 4, -2]);
    final g = _lf(r, slopes: [2, 3, -1, -2, 4]);
    final t = _rng(r, -3, 4);
    final y = g.at(f.at(t));
    final ans = f.inv(y);
    if (ans == null) return null;
    check.ok(_bruteInv(f, y) == ans, true);
    return GenKit.numItem(
      r,
      'inv_compose',
      'triple',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (f⁻¹∘g∘f)(${_n(t)})의 값은?',
      ans,
      [y, g.at(t), f.at(y), ans + 1, ans - 1, t],
      'f, g, f⁻¹ 순서로 안쪽부터 계산',
      'f(${_n(t)})=${_n(f.at(t))}, g(${_n(f.at(t))})=${_n(y)}이야. f⁻¹(${_n(y)})는 f(x)=${_n(y)}인 x라서 ${_n(ans)}이야.',
    );
  }

  // ── inv_graph_yx ─────────────────────────────────────────────
  static GenItem? _gPt(Random r) {
    final f = _lf(r, slopes: [2, 3, 4, -2, -3]);
    final v = _rng(r, -3, 5);
    final x0 = _rng(r, -3, 5);
    final p = f.at(x0);
    if (r.nextBool()) {
      final ans = f.at(v);
      return GenKit.numItem(
        r,
        'inv_graph_yx',
        'pt',
        'f(x)=${f.s}일 때, y=f⁻¹(x)의 그래프가 점 (a, ${_n(v)})를 지난다. a의 값은?',
        ans,
        [f.inv(v) ?? ans + 2, v, -ans, ans + 1, ans - 1, f.b],
        'f⁻¹(a)=v는 f(v)=a',
        '점 (a, ${_n(v)})가 y=f⁻¹(x)의 그래프 위에 있으면 f⁻¹(a)=${_n(v)}이야. 그러니까 a=f(${_n(v)})=${_n(ans)}이야.',
      );
    }
    check.ok(_bruteInv(f, p) == x0, true);
    return GenKit.numItem(
      r,
      'inv_graph_yx',
      'pt',
      'f(x)=${f.s}일 때, y=f⁻¹(x)의 그래프가 점 (${_n(p)}, b)를 지난다. b의 값은?',
      x0,
      [f.at(p), p, -x0, x0 + 1, x0 - 1, f.b],
      'f⁻¹(c)=b는 f(b)=c',
      '점 (${_n(p)}, b)가 y=f⁻¹(x)의 그래프 위에 있으면 f⁻¹(${_n(p)})=b이야. f(b)=${_n(p)}에서 b=${_n(x0)}이야.',
    );
  }

  static GenItem? _gMeet(Random r) {
    final a = _pick(r, [2, 3, 4]);
    final x0 = _nz(r, -4, 5);
    final b = x0 * (1 - a);
    if (b.abs() > 16) return null;
    final f = Lf(a, b);
    var cnt = 0;
    var hit = 0;
    for (var x = -200; x <= 200; x++) {
      if (f.at(f.at(x)) == x) {
        cnt++;
        hit = x;
      }
    }
    check.ok(cnt == 1 && hit == x0, true);
    final ans = 2 * x0;
    return GenKit.numItem(
      r,
      'inv_graph_yx',
      'meet',
      'f(x)=${f.s}의 그래프와 역함수 y=f⁻¹(x)의 그래프의 교점의 x좌표와 y좌표의 합은?',
      ans,
      [x0, -ans, ans + 2, ans - 2, b, 4 * x0],
      '교점은 직선 y=x 위에 있음',
      '증가하는 함수와 그 역함수의 그래프는 직선 y=x에서 만나. ${f.s}=x에서 x=${_n(x0)}이야. 교점은 (${_n(x0)}, ${_n(x0)})라서 합은 ${_n(ans)}이야.',
    );
  }

  static GenItem? _gRestrict(Random r) {
    final p = _nz(r, -2, 4);
    final q = _rng(r, -3, 4);
    final sq = _rng(r, 1, 4);
    final v = q + sq * sq;
    final ge = r.nextBool();
    final ans = ge ? p + sq : p - sq;
    var hit = 0;
    for (var x = -60; x <= 60; x++) {
      if ((x - p) * (x - p) + q == v && (ge ? x >= p : x <= p)) hit = x;
    }
    check.ok(hit == ans, true);
    final f = '${_vertex(p)}${_s(q)}'.replaceAll('+0', '');
    return GenKit.numItem(
      r,
      'inv_graph_yx',
      'restrict',
      '정의역이 ${ge ? _setX('≥', p) : _setX('≤', p)}, 공역이 {y|y≥${_n(q)}}인 함수 f(x)=$f는 일대일대응이다. 이때 f⁻¹(${_n(v)})의 값은?',
      ans,
      [ge ? p - sq : p + sq, sq, v, ans + 1, ans - 1, p],
      '정의역 쪽 갈래를 골라 x를 구함',
      'f⁻¹(${_n(v)})는 f(x)=${_n(v)}인 x야. (x${_s(-p)})²=${_n(sq * sq)}에서 x${_s(-p)}=±$sq이고, 정의역이 ${ge ? 'x≥' : 'x≤'}${_n(p)}이므로 x=${_n(ans)}이야.',
    );
  }

  static GenItem? _gSelfInv(Random r) {
    final b = _rng(r, -6, 6);
    final f = Lf(-1, b);
    final k = _rng(r, -3, 5);
    final v = f.at(k);
    final m = _rng(r, -4, 6);
    if (m == k) return null;
    check.ok(f.at(f.at(m)) == m, true);
    final ans = f.at(m);
    return GenKit.numItem(
      r,
      'inv_graph_yx',
      'selfinv',
      'f(x)=ax+b (a≠1)에 대하여 f=f⁻¹이고 f(${_n(k)})=${_n(v)}일 때, f(${_n(m)})의 값은?',
      ans,
      [m + b, -ans, ans + 1, ans - 1, v + m, m],
      'f=f⁻¹이면 f(f(x))=x',
      'f=f⁻¹이면 f(f(x))=x야. a²x+ab+b=x에서 a²=1이고 a≠1이니까 a=−1이야. f(${_n(k)})=${_n(-k)}+b=${_n(v)}에서 b=${_n(b)}야. f(x)=${f.s}라서 f(${_n(m)})=${_n(ans)}이야.',
    );
  }

  // ── inv_restrict_domain ──────────────────────────────────────
  static bool _injectiveOnRay(List<int> c, int t, bool ge) {
    final seen = <double>{};
    for (var i = 0; i <= 80; i++) {
      final x = ge ? t + i * 0.5 : t - i * 0.5;
      final y = c[0] * x * x + c[1] * x + c[2];
      if (!seen.add((y * 1e6).roundToDouble())) return false;
    }
    return true;
  }

  static GenItem? _rVal(Random r) {
    final p = _nz(r, -3, 4);
    final q = _rng(r, -3, 4);
    final sq = _rng(r, 1, 4);
    final v = q + sq * sq;
    final ge = r.nextBool();
    final ans = ge ? p + sq : p - sq;
    var hit = 0;
    for (var x = -60; x <= 60; x++) {
      if (GenKit.evalPoly([1, -2 * p, p * p + q], x) == v && (ge ? x >= p : x <= p)) hit = x;
    }
    check.ok(hit == ans, true);
    final f = GenKit.poly([1, -2 * p, p * p + q]);
    return GenKit.numItem(
      r,
      'inv_restrict_domain',
      'val',
      '정의역이 ${ge ? _setX('≥', p) : _setX('≤', p)}, 공역이 {y|y≥${_n(q)}}인 함수 f(x)=$f는 역함수를 갖는다. f⁻¹(${_n(v)})의 값은?',
      ans,
      [ge ? p - sq : p + sq, sq, v, ans + 1, ans - 1, p],
      '정의역에 맞는 x를 고름',
      'f⁻¹(${_n(v)})는 f(x)=${_n(v)}인 x야. f(x)=(x${_s(-p)})²${_s(q)}라서 (x${_s(-p)})²=${_n(sq * sq)}이고 x${_s(-p)}=±$sq이야. 정의역이 ${ge ? 'x≥' : 'x≤'}${_n(p)}이므로 x=${_n(ans)}이야.',
    );
  }

  static GenItem? _rChoose(Random r) {
    final p = _nz(r, -3, 4);
    final q = _rng(r, -3, 4);
    final ge = r.nextBool();
    final f = GenKit.poly([1, -2 * p, p * p + q]);
    final right = ge ? _setX('≥', p) : _setX('≤', p);
    final wrongs = ge
        ? ['실수 전체', _setX('≥', p + 1), _setX('≤', p + 1), _setX('≥', p - 1), _setX('≥', q)]
        : ['실수 전체', _setX('≤', p - 1), _setX('≥', p - 1), _setX('≤', p + 1), _setX('≤', q)];
    check.ok(_injectiveOnRay([1, -2 * p, p * p + q], p, ge), true);
    return GenKit.textItem(
      r,
      'inv_restrict_domain',
      'choose',
      '함수 f(x)=$f의 공역이 {y|y≥${_n(q)}}일 때, f가 역함수를 갖도록 하는 정의역으로 옳은 것은?',
      right,
      wrongs,
      '일대일이면서 치역이 공역과 같아야 함',
      'f(x)=(x${_s(-p)})²${_s(q)}라서 꼭짓점의 x좌표는 ${_n(p)}이고 최솟값은 ${_n(q)}야. 꼭짓점을 경계로 한쪽만 잡아야 일대일이 되고 치역이 {y|y≥${_n(q)}}가 돼. 그래서 정의역은 $right이야.',
    );
  }

  static GenItem? _rAmin(Random r) {
    final p = _nz(r, -4, 5);
    final c0 = p * p + _rng(r, -3, 4);
    final ge = r.nextBool();
    final coefs = [1, -2 * p, c0];
    var best = ge ? 99 : -99;
    for (var t = -12; t <= 12; t++) {
      if (_injectiveOnRay(coefs, t, ge)) {
        if (ge && t < best) best = t;
        if (!ge && t > best) best = t;
      }
    }
    check.ok(best == p, true);
    return GenKit.numItem(
      r,
      'inv_restrict_domain',
      'amin',
      'f(x)=${GenKit.poly(coefs)}의 정의역이 {x|x${ge ? '≥' : '≤'}t}일 때, f가 일대일함수가 되도록 하는 상수 t의 ${ge ? '최솟값' : '최댓값'}은?',
      p,
      [-p, c0, p + 1, p - 1, 2 * p, p * p],
      '꼭짓점의 x좌표 기준으로 한쪽만 잡음',
      'f(x)=(x${_s(-p)})²${_s(c0 - p * p)}라서 꼭짓점의 x좌표는 ${_n(p)}이야. 정의역이 ${ge ? 'x≥t' : 'x≤t'}일 때 꼭짓점을 넘지 않아야 일대일이야. 그러니까 t는 ${ge ? '${_n(p)} 이상' : '${_n(p)} 이하'}이고 ${ge ? '최솟값' : '최댓값'}은 ${_n(p)}이야.',
    );
  }

  static const _existPool = <(String, bool)>[
    ('f(x)=3x+1', true),
    ('f(x)=−2x+5', true),
    ('f(x)=x³', true),
    ('f(x)=x³+2', true),
    ('f(x)=−x', true),
    ('f(x)=4', false),
    ('f(x)=x²', false),
    ('f(x)=x²+1', false),
    ('f(x)=|x|', false),
    ('f(x)=x²−2x', false),
    ('f(x)=−7', false),
    ('f(x)=(x−1)²', false),
  ];

  static GenItem? _rExist(Random r) {
    final idx = List<int>.generate(_existPool.length, (i) => i)..shuffle(r);
    final pick = idx.take(3).toList();
    final askTrue = r.nextBool();
    final good = <int>[
      for (var i = 0; i < 3; i++)
        if (_existPool[pick[i]].$2 == askTrue) i,
    ];
    if (good.isEmpty) return null;
    final correct = GenKit.combo(good);
    final wrongs = <String>[
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. ${_existPool[pick[i]].$1}',
    ].join('\n');
    final why = [
      for (var i = 0; i < 3; i++)
        '${names[i]}은 ${_existPool[pick[i]].$2 ? '일대일대응이라서 역함수가 있어' : '일대일대응이 아니라서 역함수가 없어'}.',
    ].join(' ');
    return GenKit.textItem(
      r,
      'inv_restrict_domain',
      'exist',
      '정의역과 공역이 모두 실수 전체인 함수 중 역함수가 ${askTrue ? '존재하는' : '존재하지 않는'} 것만을 〈보기〉에서 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrongs,
      '일대일대응인지 확인',
      '역함수는 일대일대응일 때만 있어. $why 그러니까 ${askTrue ? '역함수가 존재하는' : '역함수가 존재하지 않는'} 것은 $correct이야.',
    );
  }

  // ── inv_of_compose ───────────────────────────────────────────
  static GenItem? _oVal(Random r) {
    final f = _lf(r, slopes: [2, 3, -1, -2, 4], bLo: -4, bHi: 4);
    final g = _lf(r, slopes: [1, 2, 3, -1, -2], bLo: -5, bHi: 5);
    final x0 = _rng(r, -3, 5);
    final comp = f.after(g);
    final v = comp.at(x0);
    check.ok(_bruteInv(comp, v) == x0, true);
    return GenKit.numItem(
      r,
      'inv_of_compose',
      'val',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (f∘g)⁻¹(${_n(v)})의 값은?',
      x0,
      [f.inv(g.at(v)) ?? x0 + 2, g.inv(f.at(v)) ?? x0 - 2, v, x0 + 1, -x0, comp.a],
      '합성함수 f∘g의 식을 먼저 구함',
      '(f∘g)(x)=f(g(x))=${comp.s}야. (f∘g)⁻¹(${_n(v)})는 (f∘g)(x)=${_n(v)}인 x라서 ${comp.s}=${_n(v)}에서 x=${_n(x0)}이야.',
    );
  }

  static GenItem? _oExpr(Random r) {
    final f = _lf(r, slopes: [2, 3, -1, -2, 4], bLo: -4, bHi: 4);
    final g = _lf(r, slopes: [1, 2, 3, -1, -2], bLo: -5, bHi: 5);
    final comp = f.after(g);
    for (final x in [-3, 2, 6]) {
      check.ok(comp.inv(comp.at(x)) == x, true);
    }
    final wrongs = <String>[
      g.after(f).invS,
      comp.s,
      Lf(comp.a, -comp.b).invS,
      Lf(comp.a, comp.b + 1).invS,
      Lf(-comp.a, comp.b).invS,
      Lf(comp.a, comp.b - 1).invS,
    ];
    return GenKit.textItem(
      r,
      'inv_of_compose',
      'expr',
      'f(x)=${f.s}, g(x)=${g.s}일 때, (f∘g)⁻¹(x)는?',
      comp.invS,
      wrongs,
      '(f∘g)(x)를 구한 뒤 그 역함수를 구함',
      '(f∘g)(x)=f(g(x))=${comp.s}야. y=${comp.s}에서 x를 y로 나타내고 x와 y를 바꾸면 (f∘g)⁻¹(x)=${comp.invS}이야.',
    );
  }

  static GenItem? _oOrder(Random r) {
    final names = ['f', 'g', 'h'];
    final pairs = [
      for (final a in names)
        for (final b in names)
          if (a != b) (a, b),
    ];
    final (x, y) = _pick(r, pairs);
    final phr = r.nextInt(3);
    final stem = switch (phr) {
      0 => '($x∘$y)⁻¹와 같은 함수는?',
      1 => '일대일대응 $x, $y에 대하여 ($x∘$y)⁻¹와 같은 것은?',
      _ => '합성함수 $x∘$y의 역함수를 $x, $y의 역함수로 나타낸 것은?',
    };
    return GenKit.textItem(
      r,
      'inv_of_compose',
      'order',
      stem,
      '$y⁻¹∘$x⁻¹',
      ['$x⁻¹∘$y⁻¹', '$x∘$y⁻¹', '$y∘$x⁻¹', '$y⁻¹∘$x', '$x⁻¹∘$y'],
      '(f∘g)⁻¹=g⁻¹∘f⁻¹',
      '$x∘$y는 $y를 먼저 적용하고 $x를 나중에 적용해. 되돌릴 때는 순서를 거꾸로 해서 $x⁻¹를 먼저 적용하고 $y⁻¹를 나중에 적용해야 해. 그래서 ($x∘$y)⁻¹=$y⁻¹∘$x⁻¹이야.',
    );
  }

  static GenItem? _oEq(Random r) {
    final f = _lf(r, slopes: [2, 3, -1, -2, 4], bLo: -4, bHi: 4);
    final g = _lf(r, slopes: [1, 2, 3, -1, -2], bLo: -5, bHi: 5);
    final t = _rng(r, -3, 5);
    final comp = f.after(g);
    final ans = comp.at(t);
    check.ok(_bruteInv(comp, ans) == t, true);
    return GenKit.numItem(
      r,
      'inv_of_compose',
      'eq',
      'f(x)=${f.s}, g(x)=${g.s}에 대하여 (f∘g)⁻¹(a)=${_n(t)}일 때, a의 값은?',
      ans,
      [comp.inv(t) ?? ans + 2, t, -ans, ans + 1, ans - 1, g.at(f.at(t))],
      '(f∘g)⁻¹(a)=t이면 (f∘g)(t)=a',
      '(f∘g)⁻¹(a)=${_n(t)}이면 (f∘g)(${_n(t)})=a야. (f∘g)(x)=${comp.s}라서 a=${_n(ans)}이야.',
    );
  }

  // ── inv_swap ─────────────────────────────────────────────────
  static GenItem? _sBack(Random r) {
    final a = _rng(r, -3, 6);
    final b = a + _nz(r, -5, 5);
    final inv = r.nextBool();
    if (inv) {
      return GenKit.numItem(
        r,
        'inv_swap',
        'back',
        '일대일대응 f에 대하여 f⁻¹(${_n(b)})=${_n(a)}일 때, f(${_n(a)})의 값은?',
        b,
        [a, -b, b + 1, b - 1, a + b, -a],
        'f⁻¹(b)=a이면 f(a)=b',
        'f⁻¹(${_n(b)})=${_n(a)}는 f(${_n(a)})=${_n(b)}와 같은 뜻이야. 그러니까 f(${_n(a)})=${_n(b)}이야.',
      );
    }
    return GenKit.numItem(
      r,
      'inv_swap',
      'back',
      '일대일대응 f에 대하여 f(${_n(a)})=${_n(b)}일 때, f⁻¹(${_n(b)})의 값은?',
      a,
      [b, -a, a + 1, a - 1, a + b, -b],
      'f(a)=b이면 f⁻¹(b)=a',
      'f(${_n(a)})=${_n(b)}는 f⁻¹(${_n(b)})=${_n(a)}와 같은 뜻이야. 그러니까 f⁻¹(${_n(b)})=${_n(a)}이야.',
    );
  }

  static GenItem? _sSum(Random r) {
    final p = _rng(r, -3, 6);
    final q = p + _nz(r, -4, 4);
    final s = _rng(r, -3, 6);
    final rr = s + _nz(r, -4, 4);
    final minus = r.nextBool();
    final ans = minus ? p - rr : p + rr;
    final op = minus ? '−' : '+';
    return GenKit.numItem(
      r,
      'inv_swap',
      'sum',
      '일대일대응 f에 대하여 f(${_n(p)})=${_n(q)}, f⁻¹(${_n(rr)})=${_n(s)}일 때, f⁻¹(${_n(q)})${op}f(${_n(s)})의 값은?',
      ans,
      [minus ? q - s : q + s, minus ? p + rr : p - rr, ans + 1, ans - 1, -ans, p + q],
      '각 조건을 f와 f⁻¹ 방향으로 바꿔 읽음',
      'f(${_n(p)})=${_n(q)}이므로 f⁻¹(${_n(q)})=${_n(p)}이야. f⁻¹(${_n(rr)})=${_n(s)}이므로 f(${_n(s)})=${_n(rr)}이야. 그러니까 ${_n(p)}$op${rr < 0 ? '(${_n(rr)})' : _n(rr)}=${_n(ans)}이야.',
    );
  }

  static const _swapPool = <(String, bool, String)>[
    ('f(a)=b이면 f⁻¹(b)=a이다.', true, '역함수의 정의야.'),
    ('f(a)=b이면 f⁻¹(a)=b이다.', false, 'f⁻¹(b)=a가 맞아. x와 y의 자리가 바뀌어.'),
    ('모든 x에 대하여 f⁻¹(f(x))=x이다.', true, '역함수는 f의 결과를 원래 값으로 되돌려.'),
    ('f⁻¹(x)=1/f(x)이다.', false, '역함수는 역수가 아니야.'),
    ('(f⁻¹)⁻¹=f이다.', true, '되돌린 것을 다시 되돌리면 원래 함수야.'),
    ('f⁻¹(x)는 f(x)와 항상 같다.', false, '일반적으로 달라.'),
    ('모든 x에 대하여 f(f⁻¹(x))=x이다.', true, 'f와 f⁻¹는 서로 되돌려.'),
    ('f의 그래프와 f⁻¹의 그래프는 x축에 대하여 대칭이다.', false, '직선 y=x에 대하여 대칭이야.'),
    ('f의 그래프와 f⁻¹의 그래프는 직선 y=x에 대하여 대칭이다.', true, 'x와 y를 바꾼 그래프야.'),
  ];

  static GenItem? _sView(Random r) {
    final idx = List<int>.generate(_swapPool.length, (i) => i)..shuffle(r);
    final pick = idx.take(3).toList();
    final askTrue = r.nextBool();
    final good = <int>[
      for (var i = 0; i < 3; i++)
        if (_swapPool[pick[i]].$2 == askTrue) i,
    ];
    if (good.isEmpty) return null;
    final correct = GenKit.combo(good);
    final wrongs = <String>[
      for (final c in GenKit.allCombos)
        if (GenKit.combo(c) != correct) GenKit.combo(c),
    ];
    const names = ['ㄱ', 'ㄴ', 'ㄷ'];
    final lines = [
      for (var i = 0; i < 3; i++) '${names[i]}. ${_swapPool[pick[i]].$1}',
    ].join('\n');
    final why = [
      for (var i = 0; i < 3; i++)
        '${names[i]}은 ${_swapPool[pick[i]].$2 ? '옳아' : '옳지 않아'}. ${_swapPool[pick[i]].$3}',
    ].join(' ');
    return GenKit.textItem(
      r,
      'inv_swap',
      'view',
      '일대일대응 f와 그 역함수 f⁻¹에 대하여 〈보기〉에서 ${askTrue ? '옳은' : '옳지 않은'} 것만을 있는 대로 고른 것은?\n〈보기〉\n$lines',
      correct,
      wrongs,
      '역함수의 뜻과 그래프 성질로 판단',
      '$why 그러니까 ${askTrue ? '옳은' : '옳지 않은'} 것은 $correct이야.',
    );
  }

  static GenItem? _sTable(Random r) {
    final n = _pick(r, [3, 4]);
    final xs = _pick(r, [
      [1, 2, 3, 4],
      [2, 4, 6, 8],
      [1, 3, 5, 7],
    ]).take(n).toList();
    final ys = List<int>.from(xs)..shuffle(r);
    final inv = {for (var i = 0; i < n; i++) ys[i]: xs[i]};
    final qs = (List<int>.from(xs)..shuffle(r)).take(2).toList();
    final minus = r.nextBool();
    final ans = minus ? inv[qs[0]]! - inv[qs[1]]! : inv[qs[0]]! + inv[qs[1]]!;
    final op = minus ? '−' : '+';
    final defs = [for (var i = 0; i < n; i++) 'f(${xs[i]})=${ys[i]}'].join(', ');
    final why = [
      for (final q in qs) 'f(${inv[q]})=$q이므로 f⁻¹($q)=${inv[q]}',
    ].join('이고 ');
    return GenKit.numItem(
      r,
      'inv_swap',
      'table',
      'X={${xs.join(',')}}에서 X로의 일대일대응 f가 $defs일 때, f⁻¹(${qs[0]})${op}f⁻¹(${qs[1]})의 값은?',
      ans,
      [
        minus ? ys[xs.indexOf(qs[0])] - ys[xs.indexOf(qs[1])] : ys[xs.indexOf(qs[0])] + ys[xs.indexOf(qs[1])],
        ans + 1,
        ans - 1,
        minus ? inv[qs[0]]! + inv[qs[1]]! : inv[qs[0]]! - inv[qs[1]]!,
        -ans,
        qs[0] + qs[1],
      ],
      '표를 거꾸로 읽어 f⁻¹의 값을 구함',
      '$why이야. 그러니까 ${inv[qs[0]]}$op${inv[qs[1]]}=$ans이야.',
    );
  }
}
