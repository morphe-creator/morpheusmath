import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-25-2 일대일대응과 이차함수 [심화]
const _t1 = 'adv_bij_quad_ends';
const _t2 = 'adv_bij_letter_dom';
const _t3 = 'adv_bij_quad_line';
const _t4 = 'adv_bij_half_line';
const _t5 = 'adv_bij_convex';

final GenCheck _chk = GenCheck();

/// y=a(x−h)²+v.
class _Qf {
  _Qf(this.a, this.h, this.v);
  final int a, h, v;
  List<int> get co => quadHV(a, h, v);
  String get expr => quadS(co[0], co[1], co[2]);
  String exprK(String k) => '${quadS(co[0], co[1], 0)}+$k';
  int at(int x) => a * (x - h) * (x - h) + v;
  QSeg seg(Img d) => QSeg(co[0], co[1], co[2], d.$1, d.$2, d.$3, d.$4);
  QSeg segK(int k, Img d) => QSeg(co[0], co[1], k, d.$1, d.$2, d.$3, d.$4);
  /// 꼭짓점의 y값을 상수 k로 쓴 식.
  String vertexK(String k) => '$k${sS(-a * h * h)}'.replaceAll(RegExp(r'\+0$'), '');
}

_Qf _rq(Random r, {bool unit = false}) {
  final a = unit ? pk<int>(r, [1, -1]) : pk<int>(r, [1, 1, -1, -1, 2, -2]);
  return _Qf(a, rI(r, -3, 4), rI(r, -6, 6));
}

GenItem? _num(Random r, String t, String m, String stem, int ans, List<int> c, String l, String rt, {int? min}) {
  final w = <int>[];
  for (final x in c) {
    if (x != ans && !w.contains(x) && (min == null || x >= min)) w.add(x);
  }
  if (w.length < 4) return null;
  if (min != null) return numI(r, t, m, stem, ans, w, l, rt, min: min);
  return numI(r, t, m, stem, ans, w, l, rt);
}

String _xs(Img d) => domSet(d.$1, d.$2, d.$3, d.$4);
const _names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];

// ───────── 유형 1. 이차함수의 정의역·공역 상수 구하기 ─────────

GenItem? _t1RayA(Random r) {
  final f = _rq(r);
  final ge = r.nextBool();
  final d = rayOf(ge, f.h);
  final cod = rayOf(f.a > 0, f.v);
  final found = [for (var k = -80; k <= 80; k++) if (qsegsBijective([f.segK(k, d)], cod.$1, cod.$2, cod.$3, cod.$4)) k];
  _chk.ok(found.length == 1 && found.first == f.co[2], true);
  final k0 = f.co[2];
  return _num(
    r,
    _t1,
    'ray_a',
    '함수 f(x)=${f.exprK('a')}가 정의역 ${_xs(d)}에서 공역 ${ySet(cod)}로 가는 일대일대응일 때, 상수 a의 값은?',
    k0,
    [f.v, -k0, k0 + 1, k0 - 1, k0 + 2, k0 - 2],
    '정의역이 축의 한쪽 반직선이면 치역은 꼭짓점의 y값에서 시작해.',
    '축은 x=${nS(f.h)}이고 꼭짓점의 y값은 ${f.vertexK('a')}이야. 정의역이 축 x=${nS(f.h)}에서 시작하는 반직선이라서 치역은 ${ySet(cod)}야. ${f.vertexK('a')}=${nS(f.v)}에서 a=${nS(k0)}이야.',
  );
}

GenItem? _t1Ends(Random r) {
  final f = _rq(r);
  final right = r.nextBool();
  final p = right ? f.h + rI(r, 0, 2) : f.h - rI(r, 3, 5);
  final q = right ? p + rI(r, 2, 4) : f.h - rI(r, 0, 2);
  if (p >= q) return null;
  final yp = f.at(p), yq = f.at(q);
  final lo = min(yp, yq), hi = max(yp, yq);
  if (lo == hi) return null;
  final letterUpper = r.nextBool();
  final d = (p.toDouble(), true, q.toDouble(), true);
  final found = <(int, int)>[];
  for (var k = -80; k <= 80; k++) {
    for (var l = -80; l <= 80; l++) {
      if (letterUpper) {
        if (l > lo && qsegsBijective([f.segK(k, d)], lo.toDouble(), true, l.toDouble(), true)) {
          found.add((k, l));
        }
      } else if (l < hi && qsegsBijective([f.segK(k, d)], l.toDouble(), true, hi.toDouble(), true)) {
        found.add((k, l));
      }
    }
  }
  final k0 = f.co[2];
  final l0 = letterUpper ? hi : lo;
  final shift = k0 - f.co[2];
  _chk.ok(found.length == 1 && found.first == (k0, l0 + shift), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [k0 + l0, k0 - l0, k0 * l0][ask];
  final known = letterUpper ? lo : hi;
  final cod = letterUpper ? '{y|${nS(known)}≤y≤b}' : '{y|b≤y≤${nS(known)}}';
  return _num(
    r,
    _t1,
    'both_ends',
    '함수 f(x)=${f.exprK('a')}가 정의역 ${_xs(d)}에서 공역 $cod로 가는 일대일대응일 때, $what의 값은?',
    ans,
    [k0 + l0, k0 - l0, k0 * l0, k0, l0, -ans, ans + 1, ans - 1],
    '정의역이 축의 한쪽이라서 양 끝이 공역의 양 끝과 대응해.',
    '정의역이 축의 ${right ? '오른쪽' : '왼쪽'}이니까 ${(f.a > 0) == right ? '늘어나는' : '줄어드는'} 쪽이야. 알려진 끝으로 a=${nS(k0)}를 구하고 나머지 끝으로 b=${nS(l0)}를 구하면 $what=${nS(ans)}이야.',
  );
}

({String text, bool ok}) _viewQ(Random r, int kind) {
  final f = _rq(r, unit: true);
  var p = rI(r, -4, 2), q = p + rI(r, 2, 4);
  if (kind == 1) {
    p = f.h - rI(r, 1, 2);
    q = f.h + rI(r, 1, 2);
  } else if (r.nextBool()) {
    p = f.h + rI(r, 0, 2);
    q = p + rI(r, 2, 3);
  } else {
    q = f.h - rI(r, 0, 2);
    p = q - rI(r, 2, 3);
  }
  var lo = min(f.at(p), f.at(q)), hi = max(f.at(p), f.at(q));
  if (kind == 2) {
    if (r.nextBool()) {
      hi += pk<int>(r, [-1, 1]);
    } else {
      lo += pk<int>(r, [-1, 1]);
    }
  }
  if (lo >= hi) {
    hi = lo + 1;
  }
  final d = (p.toDouble(), true, q.toDouble(), true);
  final ok = qsegsBijective([f.seg(d)], lo.toDouble(), true, hi.toDouble(), true);
  return (text: 'f(x)=${f.expr}, X=${_xs(d)}, Y={y|${nS(lo)}≤y≤${nS(hi)}}', ok: ok);
}

List<({String text, bool ok})>? _viewList(Random r, int n) {
  final list = <({String text, bool ok})>[];
  for (var i = 0; i < n; i++) {
    list.add(_viewQ(r, pk<int>(r, [0, 0, 1, 2])));
  }
  if (!list.any((e) => e.ok)) return null;
  if (n == 3 && list.every((e) => e.ok)) return null;
  return list;
}

GenItem? _t1View(Random r) {
  final list = _viewList(r, 3);
  if (list == null) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (list[i].ok) i]);
  return txtI(
    r,
    _t1,
    'view_quad',
    '〈보기〉에서 X에서 Y로의 일대일대응인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${list[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '축이 정의역 안쪽에 없는지, 양 끝의 함숫값이 Y의 양 끝과 같은지 확인해.',
    '축이 정의역 안쪽에 들어가면 일대일이 아니고, 양 끝의 함숫값이 Y의 양 끝과 다르면 일대일대응이 아니야. 답은 $correct이야.',
  );
}

GenItem? _t1Count(Random r) {
  final list = _viewList(r, 4);
  if (list == null) return null;
  final cnt = list.where((e) => e.ok).length;
  return _num(
    r,
    _t1,
    'count_view',
    '〈보기〉의 대응 중 X에서 Y로의 일대일대응인 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${_names[i]}. ${list[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '대응마다 축의 위치와 양 끝의 함숫값을 확인해.',
    '조건을 만족하는 대응은 $cnt개야.',
    min: 0,
  );
}

GenItem? _t1RayAb(Random r) {
  final a = pk<int>(r, [1, -1]);
  final k = zI(r, -3, 4);
  final ge = r.nextBool();
  final a0 = rI(r, -6, 6), b0 = rI(r, -6, 6);
  final f = QSeg(a, a0, b0, 0, true, 1, true);
  final m = (a * k * k + a0 * k + b0);
  final axis = -a0 / (2.0 * a);
  if (ge ? axis > k : axis < k) return null;
  final d = rayOf(ge, k);
  final cod = rayOf(a > 0, m);
  final found = [
    for (var p = -40; p <= 40; p++)
      if (qsegsBijective([QSeg(a, p, b0, d.$1, d.$2, d.$3, d.$4)], cod.$1, cod.$2, cod.$3, cod.$4)) p,
  ];
  _chk.ok(found.length == 1 && found.first == a0 && f.c == b0, true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [a0 + b0, a0 - b0, a0 * b0][ask];
  return _num(
    r,
    _t1,
    'ray_pq',
    '함수 f(x)=${a == 1 ? '' : '−'}x²+ax+b가 정의역 ${_xs(d)}에서 공역 ${ySet(cod)}로 가는 일대일대응이고 f(0)=${nS(b0)}일 때, $what의 값은?',
    ans,
    [a0 + b0, a0 - b0, a0 * b0, a0, b0, -ans, ans + 1, ans - 1],
    'f(0)으로 b를 구하고, 반직선의 끝에서의 함숫값이 공역의 끝이라는 조건으로 a를 구해.',
    'b=f(0)=${nS(b0)}이야. 반직선의 끝 x=${nS(k)}에서의 함숫값이 공역의 끝 ${nS(m)}이니까 ${a == 1 ? '' : '−'}${k * k}${sS(a0 * k)}${sS(b0)}=${nS(m)}에서 a=${nS(a0)}이야. 축이 반직선의 바깥쪽에 있어서 일대일대응이야. $what=${nS(ans)}이야.',
  );
}
// ───────── 유형 2. 문자가 들어 있는 정의역과 공역 ─────────

GenItem? _t2EndA(Random r) {
  final f = _rq(r);
  final right = r.nextBool();
  final dd = rI(r, 2, 4);
  final a0 = right ? f.h + dd : f.h - dd;
  final y1 = f.v, y2 = f.v + f.a * dd * dd;
  final lo = min(y1, y2), hi = max(y1, y2);
  bool ok(int a) => qsegsBijective(
    [f.seg(right ? (f.h.toDouble(), true, a.toDouble(), true) : (a.toDouble(), true, f.h.toDouble(), true))],
    lo.toDouble(),
    true,
    hi.toDouble(),
    true,
  );
  final found = [for (var a = f.h - 20; a <= f.h + 20; a++) if ((right ? a > f.h : a < f.h) && ok(a)) a];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return _num(
    r,
    _t2,
    'end_a',
    '함수 f(x)=${f.expr}가 정의역 ${right ? '{x|${nS(f.h)}≤x≤a}' : '{x|a≤x≤${nS(f.h)}}'}에서 공역 {y|${nS(lo)}≤y≤${nS(hi)}}로 가는 일대일대응일 때, 상수 a의 값은? (단, a${right ? '>' : '<'}${nS(f.h)})',
    a0,
    [hi, lo, dd, -a0, a0 + 1, a0 - 1, f.h + dd + 1],
    '축 x=${nS(f.h)}가 정의역의 끝이니까 반대쪽 끝의 함숫값이 공역의 다른 끝이야.',
    'f(${nS(f.h)})=${nS(f.v)}이고 f(a)=${nS(y2)}이어야 해. ${f.a == 1 ? '' : tS(f.a, '')}(a${sS(-f.h)})²=${nS(y2 - f.v)}에서 a${sS(-f.h)}=${right ? '' : '−'}$dd이고 a=${nS(a0)}이야.',
  );
}

({int a0, int b0, _Qf f, bool right, int lo, int hi})? _twoCore(Random r) {
  final f = _rq(r);
  final right = r.nextBool();
  final u = rI(r, 1, 3), w = u + rI(r, 1, 2);
  final a0 = right ? f.h + u : f.h - w;
  final b0 = right ? f.h + w : f.h - u;
  final lo = min(f.at(a0), f.at(b0)), hi = max(f.at(a0), f.at(b0));
  if (lo == hi) return null;
  return (a0: a0, b0: b0, f: f, right: right, lo: lo, hi: hi);
}

List<(int, int)> _pairs(_Qf f, int lo, int hi, {bool? right}) {
  final out = <(int, int)>[];
  for (var a = f.h - 14; a <= f.h + 14; a++) {
    for (var b = a + 1; b <= f.h + 14; b++) {
      if (right != null && (right ? a < f.h : b > f.h)) continue;
      if (qsegsBijective([f.seg((a.toDouble(), true, b.toDouble(), true))], lo.toDouble(), true, hi.toDouble(), true)) out.add((a, b));
    }
  }
  return out;
}

GenItem? _t2TwoEnds(Random r) {
  final k = _twoCore(r);
  if (k == null) return null;
  final found = _pairs(k.f, k.lo, k.hi, right: k.right);
  _chk.ok(found.length == 1 && found.first == (k.a0, k.b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'b−a', 'ab'][ask];
  final ans = [k.a0 + k.b0, k.b0 - k.a0, k.a0 * k.b0][ask];
  return _num(
    r,
    _t2,
    'two_ends',
    '함수 f(x)=${k.f.expr}가 정의역 {x|a≤x≤b}에서 공역 {y|${nS(k.lo)}≤y≤${nS(k.hi)}}로 가는 일대일대응일 때, $what의 값은? (단, ${k.right ? '${nS(k.f.h)}≤a<b' : 'a<b≤${nS(k.f.h)}'})',
    ans,
    [k.a0 + k.b0, k.b0 - k.a0, k.a0 * k.b0, k.a0, k.b0, -ans, ans + 1, ans - 1],
    '정의역이 축의 한쪽이라서 f(a), f(b)가 공역의 양 끝이야. ${k.right ? '늘어나는' : '줄어드는'} 쪽이니까 짝을 맞춰.',
    '${(k.f.a > 0) == k.right ? 'f(a)=${nS(k.lo)}, f(b)=${nS(k.hi)}' : 'f(a)=${nS(k.hi)}, f(b)=${nS(k.lo)}'}로 두고 이차방정식을 풀면 a=${nS(k.a0)}, b=${nS(k.b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t2RayVal(Random r) {
  final f = _rq(r);
  final ge = r.nextBool();
  final d = rayOf(ge, f.h);
  final cod = rayOf(f.a > 0, f.v);
  final found = [for (var k = -80; k <= 80; k++) if (qsegsBijective([f.segK(k, d)], cod.$1, cod.$2, cod.$3, cod.$4)) k];
  final k0 = f.co[2];
  _chk.ok(found.length == 1 && found.first == k0, true);
  final t = rI(r, -4, 4);
  final ans = f.at(t);
  return _num(
    r,
    _t2,
    'ray_val',
    '함수 f(x)=${f.exprK('k')}가 정의역 ${_xs(d)}에서 공역 ${ySet(cod)}로 가는 일대일대응일 때, f(${nS(t)})의 값을 구하시오.',
    ans,
    [k0, f.v, -ans, ans + 1, ans - 1, ans + 2],
    '꼭짓점의 y값이 공역의 끝이야. 그것으로 k를 먼저 구해.',
    '꼭짓점의 y값 ${f.vertexK('k')}가 ${nS(f.v)}이니까 k=${nS(k0)}이야. f(x)=${f.expr}이니까 f(${nS(t)})=${nS(ans)}이야.',
  );
}

GenItem? _t2Cases(Random r, {required bool sum}) {
  final f = _rq(r);
  final u = rI(r, 0, 2), w = u + rI(r, 1, 2);
  final lo = min(f.v + f.a * u * u, f.v + f.a * w * w), hi = max(f.v + f.a * u * u, f.v + f.a * w * w);
  final found = _pairs(f, lo, hi);
  if (found.length != 2) return null;
  final total = found.fold<int>(0, (x, e) => x + e.$1 + e.$2);
  final maxB = found.map((e) => e.$2).reduce(max);
  final ans = sum ? total : maxB;
  final yDesc = 'f(x)=${f.expr}가 정의역 {x|a≤x≤b}에서 공역 {y|${nS(lo)}≤y≤${nS(hi)}}로 가는 일대일대응이 되도록 하는 a, b (a<b)에 대하여';
  return _num(
    r,
    _t2,
    sum ? 'two_cases_sum' : 'two_cases_max',
    sum ? '함수 $yDesc, 가능한 모든 a+b의 값의 합을 구하시오.' : '함수 $yDesc, b의 최댓값을 구하시오.',
    ans,
    [total, maxB, -ans, ans + 1, ans - 1, found.first.$1 + found.first.$2, found.last.$1 + found.last.$2, 2 * f.h],
    '정의역이 축의 오른쪽인 경우와 왼쪽인 경우를 나누어 풀어.',
    '축 x=${nS(f.h)}의 오른쪽이면 (a, b)=(${nS(found.last.$1)}, ${nS(found.last.$2)}), 왼쪽이면 (${nS(found.first.$1)}, ${nS(found.first.$2)})야. ${sum ? '두 경우의 a+b를 더하면 ${nS(total)}이야.' : 'b의 최댓값은 ${nS(maxB)}이야.'}',
  );
}

GenItem? _t2CasesSum(Random r) => _t2Cases(r, sum: true);
GenItem? _t2CasesMax(Random r) => _t2Cases(r, sum: false);

// ───────── 유형 3. 이차함수 조각과 직선 조각 (실수 전체) ─────────

class _Ql {
  _Ql(this.f, this.t, this.p0, this.q0, this.mir);
  final _Qf f;
  final int t, p0, q0;
  final bool mir; // true이면 이차 조각이 x≤t, 직선이 x>t

  Seg line(int p, int q) => mir ? Seg(p, q, t.toDouble(), false, inf, false) : Seg(p, q, -inf, false, t.toDouble(), false);
  QSeg get quad => f.seg(mir ? (-inf, false, t.toDouble(), true) : (t.toDouble(), true, inf, false));
  bool bij(int p, int q) => mixBijectiveR([line(p, q)], [quad]);
  String lineText(String p) => '${p}x${sS(q0)}';
  String get lineCond => mir ? 'x>${nS(t)}' : 'x<${nS(t)}';
  String get quadCond => mir ? 'x≤${nS(t)}' : 'x≥${nS(t)}';
  String text(String pStr) => mir
      ? 'f(x)=${f.expr} ($quadCond), f(x)=${pStr}x${sS(q0)} ($lineCond)'
      : 'f(x)=${pStr}x${sS(q0)} ($lineCond), f(x)=${f.expr} ($quadCond)';
}

_Ql? _qlCore(Random r) {
  final mir = r.nextInt(4) == 0;
  final f = _rq(r, unit: true);
  final t = mir ? f.h - rI(r, 0, 1) : f.h + rI(r, 0, 1);
  if (t == 0) return null;
  final sign = mir ? -f.a : f.a;
  final p0 = (sign > 0 ? 1 : -1) * rI(r, 1, 3);
  final q0 = f.at(t) - p0 * t;
  if (q0.abs() > 14) return null;
  return _Ql(f, t, p0, q0, mir);
}

GenItem? _t3JoinA(Random r) {
  final k = _qlCore(r);
  if (k == null) return null;
  final found = [for (var a = -25; a <= 25; a++) if (k.bij(a, k.q0)) a];
  _chk.ok(found.length == 1 && found.first == k.p0, true);
  return _num(
    r,
    _t3,
    'join_a',
    '정의역과 공역이 모두 실수 전체인 함수 ${k.text('a')}가 일대일대응일 때, 상수 a의 값은?',
    k.p0,
    [-k.p0, k.f.v, k.p0 + 1, k.p0 - 1, k.p0 + 2, k.q0],
    '이차 조각의 꼭짓점 쪽 y값과 직선 조각의 경계 y값이 같아야 해.',
    '이차 조각의 x=${nS(k.t)}에서의 값은 ${nS(k.f.at(k.t))}이야. ${k.t == 0 ? '' : '${tS(k.t, 'a')}'}${sS(k.q0)}=${nS(k.f.at(k.t))}에서 a=${nS(k.p0)}이야. 기울기의 부호가 이차 조각과 맞아서 일대일대응이야.',
  );
}

GenItem? _t3FValue(Random r) {
  final k = _qlCore(r);
  if (k == null) return null;
  final found = [for (var a = -25; a <= 25; a++) if (k.bij(a, k.q0)) a];
  _chk.ok(found.length == 1 && found.first == k.p0, true);
  final w = k.mir ? k.t + rI(r, 1, 3) : k.t - rI(r, 1, 3);
  final ans = k.p0 * w + k.q0;
  return _num(
    r,
    _t3,
    'f_value',
    '정의역과 공역이 모두 실수 전체인 함수 ${k.text('a')}가 일대일대응일 때, f(${nS(w)})의 값을 구하시오.',
    ans,
    [-ans, k.p0, k.q0, ans + 1, ans - 1, ans + 2],
    '먼저 경계에서 y값이 같도록 a를 구해.',
    '경계 x=${nS(k.t)}에서 ${k.t == 0 ? '' : tS(k.t, 'a')}${sS(k.q0)}=${nS(k.f.at(k.t))}이니까 a=${nS(k.p0)}이야. f(${nS(w)})=${nS(ans)}이야.',
  );
}

({String text, bool ok}) _viewQl(Random r) {
  final mir = r.nextInt(5) == 0;
  final f = _rq(r, unit: true);
  final kind = pk<int>(r, [0, 0, 1, 2, 3]);
  var t = mir ? f.h - rI(r, 0, 1) : f.h + rI(r, 0, 1);
  if (kind == 3) t = mir ? f.h + rI(r, 1, 2) : f.h - rI(r, 1, 2);
  final sign = mir ? -f.a : f.a;
  var p = (sign > 0 ? 1 : -1) * rI(r, 1, 3);
  if (kind == 2) p = -p;
  var q = f.at(t) - p * t;
  if (kind == 1) q += pk<int>(r, [-2, -1, 1, 2]);
  final k = _Ql(f, t, p, q, mir);
  return (text: k.text('${p == 1 ? '' : (p == -1 ? '−' : nS(p))}'), ok: k.bij(p, q));
}

List<({String text, bool ok})>? _viewQlList(Random r, int n) {
  final list = [for (var i = 0; i < n; i++) _viewQl(r)];
  if (!list.any((e) => e.ok)) return null;
  if (n == 3 && list.every((e) => e.ok)) return null;
  return list;
}

GenItem? _t3View(Random r) {
  final list = _viewQlList(r, 3);
  if (list == null) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (list[i].ok) i]);
  return txtI(
    r,
    _t3,
    'view_ql',
    '정의역과 공역이 모두 실수 전체일 때, 〈보기〉에서 일대일대응인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${list[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '이차 조각이 축의 한쪽에 있는지, 경계 y값이 같은지, 방향이 같은지 확인해.',
    '이차 조각은 축의 한쪽이어야 하고 경계의 y값이 같아야 하며 직선과 방향이 같아야 해. 답은 $correct이야.',
  );
}

GenItem? _t3ViewCount(Random r) {
  final list = _viewQlList(r, 4);
  if (list == null) return null;
  final cnt = list.where((e) => e.ok).length;
  return _num(
    r,
    _t3,
    'count_ql',
    '정의역과 공역이 모두 실수 전체일 때, 〈보기〉의 대응 중 일대일대응인 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${_names[i]}. ${list[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '대응마다 이차 조각의 위치, 경계 y값, 방향을 확인해.',
    '조건을 만족하는 대응은 $cnt개야.',
    min: 0,
  );
}

GenItem? _t3Three(Random r) {
  final f = _rq(r, unit: true);
  final t = f.h + rI(r, 0, 1);
  if (t < 1) return null;
  final p0 = (f.a > 0 ? 1 : -1) * rI(r, 1, 3), q0 = rI(r, -6, 6);
  final c0 = p0 * t + q0 - f.a * t * t - f.co[1] * t;
  final found = <int>[];
  for (var c = -80; c <= 80; c++) {
    if (mixBijectiveR([Seg(p0, q0, -inf, false, t.toDouble(), false)], [QSeg(f.a, f.co[1], c, t.toDouble(), true, inf, false)])) found.add(c);
  }
  _chk.ok(found.length == 1 && found.first == c0, true);
  final ans = p0 + q0 + c0;
  const x1 = -1;
  return _num(
    r,
    _t3,
    'three_unknown',
    '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax+b (x<${nS(t)}), f(x)=${f.exprK('c')} (x≥${nS(t)})가 일대일대응이고 f(0)=${nS(q0)}, f(${nS(x1)})=${nS(p0 * x1 + q0)}일 때, a+b+c의 값을 구하시오.',
    ans,
    [p0 + q0, c0, p0 * q0 * c0, ans + 1, ans - 1, -ans, q0 + c0],
    'f(0)과 다른 한 점으로 직선의 식을 구한 다음, 경계에서 y값이 같도록 c를 구해.',
    'b=${nS(q0)}이고 a=${nS(p0)}이야. 경계 x=${nS(t)}에서 왼쪽 값 ${nS(p0 * t + q0)}과 오른쪽 값 ${nS(p0 * t + q0 - c0)}+c가 같아야 하니까 c=${nS(c0)}이야. a+b+c=${nS(ans)}이야.',
  );
}

GenItem? _t3Slope(Random r) {
  final f = _rq(r, unit: true);
  final t = f.h + rI(r, 0, 1);
  final w = f.at(t);
  final n = rI(r, 3, 8);
  final cnt = [
    for (var a = -n; a <= n; a++)
      if (mixBijectiveR([Seg(a, w - a * t, -inf, false, t.toDouble(), false)], [f.seg((t.toDouble(), true, inf, false))])) a,
  ].length;
  _chk.ok(cnt == n, true);
  final lineT = t == 0 ? 'ax${sS(w)}' : 'a(x${sS(-t)})${sS(w)}'.replaceAll(RegExp(r'\+0\)?$'), '');
  return _num(
    r,
    _t3,
    'slope_count',
    '정의역과 공역이 모두 실수 전체인 함수 f(x)=$lineT (x<${nS(t)}), f(x)=${f.expr} (x≥${nS(t)})가 일대일대응이 되도록 하는 정수 a (${nS(-n)}≤a≤$n)의 개수는?',
    cnt,
    [n, 2 * n, 2 * n + 1, n + 1, n - 1, 0],
    '직선 조각은 경계에서 늘 이어져. 이제 기울기의 부호만 이차 조각과 같으면 돼.',
    '이차 조각은 x≥${nS(t)}에서 ${f.a > 0 ? '늘어나' : '줄어들어'}. 직선의 기울기 a가 ${f.a > 0 ? '양수' : '음수'}여야 하니까 정수 a는 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 4. 반직선 정의역에서 공역 맞추기 ─────────

GenItem? _t4PickCod(Random r) {
  final f = _rq(r);
  final ge = r.nextBool();
  final t = ge ? f.h + rI(r, 0, 2) : f.h - rI(r, 0, 2);
  final d = rayOf(ge, t);
  final img = f.seg(d).image!;
  final up = f.a > 0;
  final m = f.at(t);
  final good = up ? '{y|y≥${nS(m)}}' : '{y|y≤${nS(m)}}';
  final bads = <String>{
    up ? '{y|y≤${nS(m)}}' : '{y|y≥${nS(m)}}',
    '실수 전체',
    up ? '{y|y≥${nS(m + 1)}}' : '{y|y≤${nS(m + 1)}}',
    up ? '{y|y≥${nS(f.v)}}' : '{y|y≤${nS(f.v)}}',
    up ? '{y|y≥${nS(m - 2)}}' : '{y|y≤${nS(m - 2)}}',
  }..remove(good);
  _chk.ok(img.$1.isFinite || img.$3.isFinite, true);
  return txtI(
    r,
    _t4,
    'pick_cod',
    '함수 f(x)=${f.expr}의 정의역이 ${_xs(d)}일 때, 일대일대응이 되게 하는 공역은?',
    good,
    bads.toList(),
    '정의역의 끝이 축 위이거나 축의 바깥쪽이면 치역은 그 끝의 함숫값에서 한쪽으로 뻗어.',
    '축이 x=${nS(f.h)}이고 정의역 끝 x=${nS(t)}가 축의 바깥쪽이니까 치역은 f(${nS(t)})=${nS(m)}에서 시작해. 치역은 $good야. 공역이 이것과 같아야 일대일대응이야.',
  );
}

GenItem? _t4PickDom(Random r) {
  final f = _rq(r);
  final up = f.a > 0;
  final cod = rayOf(up, f.v);
  final good = 'x≥${nS(f.h)}';
  final cands = <String, Img>{
    'x≥${nS(f.h)}': rayOf(true, f.h),
    'x≥${nS(f.h + 1)}': rayOf(true, f.h + 1),
    'x≥${nS(f.h - 1)}': rayOf(true, f.h - 1),
    'x≥${nS(f.h + 2)}': rayOf(true, f.h + 2),
    'x≥${nS(f.v)}': rayOf(true, f.v),
  };
  final valid = [for (final e in cands.entries) if (qsegsBijective([f.seg(e.value)], cod.$1, cod.$2, cod.$3, cod.$4)) e.key];
  final bads = [for (final k in cands.keys) if (k != good) k];
  if (!valid.contains(good) || valid.length != 1 || bads.length < 4) return null;
  _chk.ok(valid.length == 1, true);
  return txtI(
    r,
    _t4,
    'pick_dom',
    '함수 f(x)=${f.expr}가 공역 ${ySet(cod)}로 가는 일대일대응이 되도록 하는 정의역을 〈보기〉꼴 {x|x≥k} 중에서 고를 때, 알맞은 것은?',
    '{x|$good}',
    [for (final b in bads.take(4)) '{x|$b}'],
    '반직선의 끝이 축 위에 있어야 치역이 꼭짓점에서 시작해.',
    '축이 x=${nS(f.h)}이니까 x≥${nS(f.h)}일 때만 치역이 ${ySet(cod)}야. 다른 k는 축이 안쪽에 들어가거나 치역의 끝이 달라져.',
  );
}

GenItem? _t4DomK(Random r) {
  final f = _rq(r);
  final ge = r.nextBool();
  final cod = rayOf(f.a > 0, f.v);
  final found = [for (var k = -30; k <= 30; k++) if (qsegsBijective([f.seg(rayOf(ge, k))], cod.$1, cod.$2, cod.$3, cod.$4)) k];
  _chk.ok(found.length == 1 && found.first == f.h, true);
  return _num(
    r,
    _t4,
    'dom_k',
    '함수 f(x)=${f.expr}가 정의역 {x|${ge ? 'x≥k' : 'x≤k'}}에서 공역 ${ySet(cod)}로 가는 일대일대응일 때, 상수 k의 값은?',
    f.h,
    [f.v, -f.h, f.h + 1, f.h - 1, f.h + 2, f.h - 2],
    '치역이 꼭짓점의 y값에서 시작하려면 정의역의 끝이 축이어야 해.',
    '꼭짓점의 y값이 ${nS(f.v)}이니까 정의역의 끝은 축이야. 축은 x=${nS(f.h)}이니까 k=${nS(f.h)}이야.',
  );
}

GenItem? _t4RayInt(Random r) {
  final f = _rq(r);
  final ge = r.nextBool();
  final n = max(f.h.abs(), 3) + rI(r, 1, 3);
  final cnt = [for (var a = -n; a <= n; a++) if (qsegsInjectiveOne(f.seg(rayOf(ge, a)))) a].length;
  final expect = ge ? n - f.h + 1 : f.h + n + 1;
  _chk.ok(cnt == expect, true);
  return _num(
    r,
    _t4,
    'ray_int',
    '함수 f(x)=${f.expr}가 정의역 {x|${ge ? 'x≥a' : 'x≤a'}}에서 일대일함수가 되도록 하는 정수 a (${nS(-n)}≤a≤$n)의 개수는?',
    cnt,
    [cnt + 1, cnt - 1, 2 * n + 1, n, cnt + 2, cnt - 2],
    '반직선이 축의 한쪽에만 있어야 일대일함수야.',
    '축은 x=${nS(f.h)}이야. ${ge ? 'x≥a가 축의 오른쪽에 있으려면 a≥${nS(f.h)}' : 'x≤a가 축의 왼쪽에 있으려면 a≤${nS(f.h)}'}이니까 정수 a는 $cnt개야.',
    min: 1,
  );
}

GenItem? _t4RayM(Random r) {
  final f = _rq(r);
  final ge = r.nextBool();
  final t = ge ? f.h + rI(r, 0, 3) : f.h - rI(r, 0, 3);
  final up = f.a > 0;
  final m0 = f.at(t);
  final found = <int>[];
  for (var m = -80; m <= 80; m++) {
    final cod = rayOf(up, m);
    if (qsegsBijective([f.seg(rayOf(ge, t))], cod.$1, cod.$2, cod.$3, cod.$4)) found.add(m);
  }
  _chk.ok(found.length == 1 && found.first == m0, true);
  return _num(
    r,
    _t4,
    'ray_m',
    '함수 f(x)=${f.expr}가 정의역 ${_xs(rayOf(ge, t))}에서 공역 {y|${up ? 'y≥m' : 'y≤m'}}로 가는 일대일대응일 때, 상수 m의 값은?',
    m0,
    [f.v, f.at(t + 1), f.at(t - 1), -m0, m0 + 1, m0 - 1, t],
    '정의역의 끝이 축의 바깥쪽이면 치역은 그 끝의 함숫값에서 시작해.',
    '정의역이 축 x=${nS(f.h)}의 ${ge ? '오른쪽' : '왼쪽'}에 있으니까 치역은 x=${nS(t)}의 함숫값에서 시작해. m=f(${nS(t)})=${nS(m0)}이야.',
  );
}
// ───────── 유형 5. 위로 볼록·아래로 볼록과 공역 ─────────

GenItem? _t5PickRange(Random r) {
  final f = _rq(r, unit: true);
  final ge = r.nextBool();
  final t = ge ? f.h + zI(r, -2, 2) : f.h + zI(r, -2, 2);
  // 치역은 격자 탐색으로 구한다.
  final xs = [for (var x = -70; x <= 70; x++) if (ge ? x >= t : x <= t) x];
  final vals = [for (final x in xs) f.at(x)];
  final up = f.a > 0;
  final ext = up ? vals.reduce(min) : vals.reduce(max);
  final good = up ? '{y|y≥${nS(ext)}}' : '{y|y≤${nS(ext)}}';
  _chk.ok(ext == (((ge ? t >= f.h : t <= f.h)) ? f.at(t) : f.v), true);
  final bads = <String>{
    up ? '{y|y≤${nS(ext)}}' : '{y|y≥${nS(ext)}}',
    '실수 전체',
    up ? '{y|y≥${nS(ext == f.v ? f.at(t) : f.v)}}' : '{y|y≤${nS(ext == f.v ? f.at(t) : f.v)}}',
    '{${nS(ext)}}',
    up ? '{y|y≥${nS(ext + 1)}}' : '{y|y≤${nS(ext + 1)}}',
  }..remove(good);
  return txtI(
    r,
    _t5,
    'pick_range',
    '정의역 {x|${ge ? 'x≥' : 'x≤'}${nS(t)}}에서 f(x)=${f.expr}의 치역은?',
    good,
    bads.toList(),
    '${up ? '아래로' : '위로'} 볼록하면 ${up ? '최솟값 위쪽' : '최댓값 아래쪽'}이 치역이야. 축이 정의역 안에 있는지 확인해.',
    '축 x=${nS(f.h)}가 정의역 ${(ge ? t < f.h : t > f.h) ? '안쪽에 있어서 꼭짓점의 y값 ${nS(f.v)}이' : '밖에 있어서 x=${nS(t)}의 함숫값 ${nS(f.at(t))}이'} ${up ? '최솟값' : '최댓값'}이야. 치역은 $good야.',
  );
}

({String text, bool ok}) _viewRay(Random r) {
  final f = _rq(r, unit: true);
  final ge = r.nextBool();
  final kind = pk<int>(r, [0, 0, 1, 2, 3]);
  var t = f.h;
  if (kind == 3) t = ge ? f.h - rI(r, 1, 2) : f.h + rI(r, 1, 2);
  var up = f.a > 0;
  if (kind == 1) up = !up;
  var m = (kind == 3 ? f.at(t) : f.v);
  if (kind == 2) m += pk<int>(r, [-2, -1, 1, 2]);
  final d = rayOf(ge, t), cod = rayOf(up, m);
  final ok = qsegsBijective([f.seg(d)], cod.$1, cod.$2, cod.$3, cod.$4);
  return (text: 'f(x)=${f.expr}, X=${_xs(d)}, Y=${ySet(cod)}', ok: ok);
}

List<({String text, bool ok})>? _viewRayList(Random r, int n) {
  final list = [for (var i = 0; i < n; i++) _viewRay(r)];
  if (!list.any((e) => e.ok)) return null;
  if (n == 3 && list.every((e) => e.ok)) return null;
  return list;
}

GenItem? _t5View(Random r) {
  final list = _viewRayList(r, 3);
  if (list == null) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (list[i].ok) i]);
  return txtI(
    r,
    _t5,
    'view_ray',
    '〈보기〉에서 X에서 Y로의 일대일대응인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${list[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '반직선의 끝이 축이어야 하고, 볼록한 방향에 맞게 공역이 열려 있어야 해.',
    '축이 반직선의 끝에 있고 공역이 볼록한 방향과 같아야 일대일대응이야. 답은 $correct이야.',
  );
}

GenItem? _t5ViewCount(Random r) {
  final list = _viewRayList(r, 4);
  if (list == null) return null;
  final cnt = list.where((e) => e.ok).length;
  return _num(
    r,
    _t5,
    'count_ray',
    '〈보기〉의 대응 중 X에서 Y로의 일대일대응인 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${_names[i]}. ${list[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '대응마다 축의 위치와 공역의 방향을 확인해.',
    '조건을 만족하는 대응은 $cnt개야.',
    min: 0,
  );
}

GenItem? _t5Extreme(Random r) {
  final f = _rq(r, unit: true);
  final ge = r.nextBool();
  final t = f.h + zI(r, -3, 3);
  final up = f.a > 0;
  final vals = [for (var x = -80; x <= 80; x++) if (ge ? x >= t : x <= t) f.at(x)];
  final ans = up ? vals.reduce(min) : vals.reduce(max);
  final inside = ge ? t < f.h : t > f.h;
  _chk.ok(ans == (inside ? f.v : f.at(t)), true);
  return _num(
    r,
    _t5,
    'extreme_val',
    '정의역 {x|${ge ? 'x≥' : 'x≤'}${nS(t)}}에서 함수 f(x)=${f.expr}의 ${up ? '최솟값' : '최댓값'}은?',
    ans,
    [f.v, f.at(t), -ans, ans + 1, ans - 1, f.at(f.h + (f.h - t))],
    '축이 정의역 안에 있으면 꼭짓점이, 밖에 있으면 정의역의 끝이 최${up ? '솟' : '댓'}값을 만들어.',
    '축 x=${nS(f.h)}가 정의역 ${inside ? '안쪽에 있어서 꼭짓점의 y값' : '밖에 있어서 x=${nS(t)}의 함숫값'} ${nS(ans)}이 최${up ? '솟' : '댓'}값이야.',
  );
}

GenItem? _t5CountDom(Random r) {
  final f = _rq(r, unit: true);
  final ge = r.nextBool();
  final n = max(f.h.abs(), 3) + rI(r, 1, 3);
  final cnt = [for (var a = -n; a <= n; a++) if (qsegsInjectiveOne(f.seg(rayOf(ge, a)))) a].length;
  _chk.ok(cnt == (ge ? n - f.h + 1 : f.h + n + 1), true);
  return _num(
    r,
    _t5,
    'count_dom',
    '함수 f(x)=${f.expr}가 정의역 {x|${ge ? 'x≥a' : 'x≤a'}}에서 일대일함수일 때, ${f.a > 0 ? '아래로' : '위로'} 볼록한 모양을 생각하여 정수 a (${nS(-n)}≤a≤$n)의 개수를 구하시오.',
    cnt,
    [cnt + 1, cnt - 1, 2 * n + 1, n, cnt + 2, cnt - 2],
    '축을 기준으로 한쪽에서는 증가만, 다른 쪽에서는 감소만 해.',
    '축이 x=${nS(f.h)}라서 ${ge ? 'a≥${nS(f.h)}' : 'a≤${nS(f.h)}'}이어야 해. 정수 a는 $cnt개야.',
    min: 1,
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, '함수 f(x)=x²−4x+a가 정의역 {x|x≥2}에서 공역 {y|y≥3}로 가는 일대일대응일 때, 상수 a의 값은?', '7', ['3', '−1', '1', '4'], '정의역이 축에서 시작하면 치역은 꼭짓점의 y값에서 시작해.', 'f(x)=(x−2)²+a−4이니까 축은 x=2이고 꼭짓점의 y값은 a−4야. 이것이 공역의 시작 3과 같아야 하니까 a=7이야.'),
  _fx(_t1, '함수 f(x)=x²−2x+a가 정의역 {x|1≤x≤4}에서 공역 {y|b≤y≤6}로 가는 일대일대응일 때, a+b의 값은?', '−5', ['5', '−2', '−3', '1'], '축이 정의역의 왼쪽 끝이라서 늘어나는 쪽이야.', 'f(x)=(x−1)²+a−1이고 f(4)=6에서 a=−2야. f(1)=a−1=−3이니까 b=−3이야. a+b=−5야.'),
  _fx(_t1, '함수 f(x)=−x²+2x+a가 정의역 {x|−1≤x≤1}에서 공역 {y|−1≤y≤b}로 가는 일대일대응일 때, a+b의 값은?', '5', ['−5', '2', '3', '1'], '위로 볼록하고 정의역이 축의 왼쪽이라서 늘어나는 쪽이야.', 'f(x)=−(x−1)²+1+a이고 f(−1)=−1에서 −1−2+a=−1이니까 a=2야. b=f(1)=3이야. a+b=5야.'),
  _fx(_t1, '〈보기〉에서 X에서 Y로의 일대일대응인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=x²−2x+3, X={x|1≤x≤3}, Y={y|2≤y≤6}\nㄴ. f(x)=−x²+4x, X={x|0≤x≤3}, Y={y|0≤y≤4}\nㄷ. f(x)=x²+2x, X={x|−3≤x≤−1}, Y={y|−1≤y≤3}', 'ㄱ, ㄷ', ['ㄱ', 'ㄷ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'], '축이 정의역 안쪽에 있으면 일대일이 아니야.', 'ㄱ은 축 x=1이 왼쪽 끝이고 f(1)=2, f(3)=6이라 일대일대응이야. ㄴ은 축 x=2가 정의역 안쪽에 있어서 일대일함수가 아니야. ㄷ은 축 x=−1이 오른쪽 끝이고 f(−3)=3, f(−1)=−1이라 일대일대응이야.'),
  _fx(_t2, '함수 f(x)=x²−2x+2가 정의역 {x|1≤x≤a}에서 공역 {y|1≤y≤5}로 가는 일대일대응일 때, 상수 a의 값은? (단, a>1)', '3', ['5', '2', '4', '−1'], '축이 정의역의 왼쪽 끝이라서 f(a)=5여야 해.', 'f(x)=(x−1)²+1이고 f(a)=5에서 a²−2a−3=0이야. (a−3)(a+1)=0이고 a>1이니까 a=3이야.'),
  _fx(_t2, '함수 f(x)=x²−6x+11이 정의역 {x|a≤x≤b}에서 공역 {y|3≤y≤6}로 가는 일대일대응일 때, a+b의 값은? (단, 3≤a<b)', '9', ['1', '7', '8', '10'], '정의역이 축의 오른쪽이라서 f(a)=3, f(b)=6이야.', 'f(x)=(x−3)²+2야. f(a)=3에서 a=2 또는 4이고 a≥3이니까 a=4야. f(b)=6에서 b=1 또는 5이고 b>a이니까 b=5야. a+b=9야.'),
  _fx(_t2, '함수 f(x)=−x²+4x+k가 정의역 {x|x≤2}에서 공역 {y|y≤5}로 가는 일대일대응일 때, f(−1)의 값을 구하시오.', '−4', ['4', '1', '−1', '−5'], '꼭짓점의 y값이 공역의 끝이야.', 'f(x)=−(x−2)²+4+k이고 꼭짓점의 y값 4+k가 5니까 k=1이야. f(−1)=−1−4+1=−4야.'),
  _fx(_t2, '함수 f(x)=x²−4x+5가 정의역 {x|a≤x≤b}에서 공역 {y|2≤y≤5}로 가는 일대일대응이 되도록 하는 a, b (a<b)에 대하여, 가능한 모든 a+b의 값의 합을 구하시오.', '8', ['7', '1', '4', '6'], '정의역이 축의 오른쪽인 경우와 왼쪽인 경우를 나누어 풀어.', 'f(x)=(x−2)²+1이야. 오른쪽이면 (a, b)=(3, 4)로 a+b=7이야. 왼쪽이면 (a, b)=(0, 1)로 a+b=1이야. 합은 8이야.'),
  _fx(_t3, '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax−5 (x<2), f(x)=x²−4x+1 (x≥2)가 일대일대응일 때, 상수 a의 값은?', '1', ['−1', '−3', '2', '3'], '이차 조각의 꼭짓점이 경계 x=2에 있어.', 'x≥2에서 이차 조각은 늘어나고 f(2)=−3이야. 직선의 경계 y값 2a−5가 −3이니까 a=1이야. 기울기 1이 양수라서 방향도 같아.'),
  _fx(_t3, '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax+6 (x<1), f(x)=−x²+2x+3 (x≥1)이 일대일대응일 때, f(−3)의 값을 구하시오.', '12', ['6', '−6', '4', '0'], '이차 조각이 줄어드니까 a<0이어야 해.', '이차 조각은 x≥1에서 줄어들고 f(1)=4야. a+6=4에서 a=−2이고 a<0이라 맞아. f(−3)=6+6=12야.'),
  _fx(_t3, '정의역과 공역이 모두 실수 전체일 때, 〈보기〉에서 일대일대응인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=x+2 (x<1), f(x)=x²−2x+4 (x≥1)\nㄴ. f(x)=−2x+1 (x<0), f(x)=−x²+1 (x≥0)\nㄷ. f(x)=−x−2 (x<−1), f(x)=x²+2x (x≥−1)', 'ㄱ, ㄴ', ['ㄱ', 'ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'], '경계 y값과 방향을 함께 확인해.', 'ㄱ은 경계 y값이 3으로 같고 둘 다 늘어나. ㄴ은 경계 y값이 1로 같고 둘 다 줄어들어. ㄷ은 이차 조각이 늘어나고 직선은 줄어들어서 방향이 반대야.'),
  _fx(_t3, '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax+b (x<2), f(x)=x²−4x+c (x≥2)가 일대일대응이고 f(0)=1, f(−1)=−2일 때, a+b+c의 값을 구하시오.', '15', ['7', '11', '5', '19'], 'f(0), f(−1)로 직선을 먼저 구해.', 'b=1이고 −a+1=−2에서 a=3이야. 이차 조각의 f(2)=c−4가 직선의 경계 값 7과 같아야 해서 c=11이야. a+b+c=15야.'),
  _fx(_t4, 'f(x)=x², 정의역 {x|x≥2}일 때 일대일대응이 되게 하는 공역은?', '{y|y≥4}', ['{y|y≥0}', '{y|y≥2}', '실수 전체', '{y|y≤4}'], '최솟값 f(2)=4이고 증가하는 쪽이야.', '정의역이 x≥2일 때 f는 증가하고 최솟값이 f(2)=4야. 치역은 y≥4야.'),
  _fx(_t5, '정의역 {x|x≤0}에서 f(x)=−x²의 치역은?', '{y|y≤0}', ['{y|y≥0}', '실수 전체', '{y|y≤1}', '{0}'], '위로 볼록하면 최댓값 아래쪽이 치역이야.', 'x≤0에서 −x²≤0이고 x=0에서 0이야. 치역은 y≤0이야.'),
];

AdvUnit buildUnit252() => AdvUnit(
  levelId: 'H-FN-25-2',
  title: '일대일대응과 이차함수 [심화]',
  groupLabel: '일대일대응과 이차함수 심화',
  tail: '이차함수는 축의 한쪽만 정의역으로 잡아야 일대일이고, 치역은 꼭짓점에서 시작해.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '이차함수의 정의역·공역 상수 구하기', {
      'ray_a': _t1RayA,
      'both_ends': _t1Ends,
      'view_quad': _t1View,
      'count_view': _t1Count,
      'ray_pq': _t1RayAb,
    }),
    AdvTypeDef(_t2, '문자가 들어 있는 정의역과 공역', {
      'end_a': _t2EndA,
      'two_ends': _t2TwoEnds,
      'ray_val': _t2RayVal,
      'two_cases_sum': _t2CasesSum,
      'two_cases_max': _t2CasesMax,
    }),
    AdvTypeDef(_t3, '이차함수 조각과 직선 조각 (실수 전체)', {
      'join_a': _t3JoinA,
      'f_value': _t3FValue,
      'view_ql': _t3View,
      'count_ql': _t3ViewCount,
      'three_unknown': _t3Three,
      'slope_count': _t3Slope,
    }),
    AdvTypeDef(_t4, '반직선 정의역에서 공역 맞추기', {
      'pick_cod': _t4PickCod,
      'pick_dom': _t4PickDom,
      'dom_k': _t4DomK,
      'ray_int': _t4RayInt,
      'ray_m': _t4RayM,
    }),
    AdvTypeDef(_t5, '위로 볼록·아래로 볼록과 공역', {
      'pick_range': _t5PickRange,
      'view_ray': _t5View,
      'count_ray': _t5ViewCount,
      'extreme_val': _t5Extreme,
      'count_dom': _t5CountDom,
    }),
  ],
);