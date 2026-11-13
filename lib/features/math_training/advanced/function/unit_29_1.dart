import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-29-1 역함수 [심화]
const _t1 = 'adv_inv_exists';
const _t2 = 'adv_inv_yx_meet';
const _t3 = 'adv_inv_compose';
const _t4 = 'adv_inv_self';
const _t5 = 'adv_inv_meet_area';

final GenCheck _chk = GenCheck();
const _names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
const _inv = 'f⁻¹';

GenItem? _num(Random r, String t, String m, String stem, int ans, List<int> c, String l, String rt, {int? min}) {
  final w = <int>[];
  for (final x in c) {
    if (x != ans && !w.contains(x) && (min == null || x >= min)) w.add(x);
  }
  if (w.length < 4) return null;
  if (min != null) return numI(r, t, m, stem, ans, w, l, rt, min: min);
  return numI(r, t, m, stem, ans, w, l, rt);
}

/// (x−c)²+v 꼴 글자.
String _vf(int c, int v) => '${c == 0 ? 'x' : '(x${sS(-c)})'}²${v == 0 ? '' : sS(v)}';

String _pt(int x, int y) => '(${nS(x)}, ${nS(y)})';

QSeg _incQuad(int c, int v) => QSeg(1, -2 * c, c * c + v, c.toDouble(), true, inf, false);

// ───────── 유형 1. 역함수가 존재할 조건 ─────────

GenItem? _t1QuadDomMin(Random r) {
  final a0 = pk<int>(r, [1, 1, -1, 2]);
  final h = rI(r, -3, 4), v = rI(r, -5, 6);
  final co = quadHV(a0, h, v);
  final ge = r.nextBool();
  final found = [
    for (var a = h - 12; a <= h + 12; a++)
      if (QSeg(co[0], co[1], co[2], ge ? a.toDouble() : -inf, ge, ge ? inf : a.toDouble(), !ge).selfInjective) a,
  ];
  final ans = ge ? found.first : found.last;
  _chk.ok(ans == h && (ge ? found.last == h + 12 : found.first == h - 12), true);
  return _num(
    r,
    _t1,
    'quad_dom_min',
    'f(x)=${quadS(co[0], co[1], co[2])}의 정의역이 {x|${ge ? 'x≥a' : 'x≤a'}}이고 공역이 치역과 같다. 이 함수의 역함수가 존재하도록 하는 a의 ${ge ? '최솟값' : '최댓값'}은?',
    ans,
    [v, -h, h + 1, h - 1, co[1], co[2], h + 2],
    '역함수가 존재하려면 일대일대응이어야 하니까 정의역이 축의 한쪽에만 있어야 해.',
    '축은 x=${nS(h)}이야. 정의역이 축의 ${ge ? '오른쪽' : '왼쪽'}에만 있으려면 a${ge ? '≥' : '≤'}${nS(h)}이어야 해. ${ge ? '최솟값' : '최댓값'}은 ${nS(h)}이야.',
  );
}

GenItem? _t1PieceA(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = zI(r, -2, 3), p2 = s * rI(r, 1, 3), q2 = rI(r, -5, 5), q1 = rI(r, -5, 5);
  if ((p2 * c + q2 - q1) % c != 0) return null;
  final a0 = (p2 * c + q2 - q1) ~/ c;
  if (a0 * s <= 0 || a0.abs() > 10) return null;
  final found = [
    for (var a = -30; a <= 30; a++)
      if (segsBijectiveR([Seg(a, q1, -inf, false, c.toDouble(), false), Seg(p2, q2, c.toDouble(), true, inf, false)])) a,
  ];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return _num(
    r,
    _t1,
    'piece_a',
    'f(x)=ax${q1 == 0 ? '' : sS(q1)} (x<${nS(c)}), f(x)=${linS(p2, q2)} (x≥${nS(c)})로 정의된 함수 f가 실수 전체의 집합에서 역함수를 가질 때, 상수 a의 값은?',
    a0,
    [-a0, p2, a0 + 1, a0 - 1, q1, a0 + 2],
    '역함수를 가지려면 일대일대응이어야 해. 경계에서 값이 이어지고 두 기울기의 부호가 같아야 해.',
    '경계 x=${nS(c)}에서 ${tS(c, 'a')}${q1 == 0 ? '' : sS(q1)}=${nS(p2 * c + q2)}이니까 a=${nS(a0)}이야. 두 기울기의 부호가 같아서 일대일대응이야.',
  );
}

GenItem? _t1CodC(Random r) {
  final a0 = pk<int>(r, [1, 1, -1, 2]);
  final h = rI(r, -3, 3), v = rI(r, -5, 5);
  final co = quadHV(a0, h, v);
  final right = r.nextBool();
  final p = right ? h : h - rI(r, 2, 3), q = right ? h + rI(r, 2, 3) : h;
  final y1 = a0 * (p - h) * (p - h) + v, y2 = a0 * (q - h) * (q - h) + v;
  final lo = min(y1, y2), hi = max(y1, y2);
  final upper = r.nextBool();
  QSeg seg() => QSeg(co[0], co[1], co[2], p.toDouble(), true, q.toDouble(), true);
  final found = [
    for (var c = -80; c <= 80; c++)
      if (upper
          ? (c > lo && qsegsBijective([seg()], lo.toDouble(), true, c.toDouble(), true))
          : (c < hi && qsegsBijective([seg()], c.toDouble(), true, hi.toDouble(), true)))
        c,
  ];
  final ans = upper ? hi : lo;
  _chk.ok(found.length == 1 && found.first == ans, true);
  return _num(
    r,
    _t1,
    'cod_c',
    '정의역이 {x|${nS(p)}≤x≤${nS(q)}}이고 공역이 ${upper ? '{y|${nS(lo)}≤y≤c}' : '{y|c≤y≤${nS(hi)}}'}인 함수 f에 대하여 f(x)=${quadS(co[0], co[1], co[2])}이고 f가 일대일대응일 때, 상수 c의 값은?',
    ans,
    [upper ? lo : hi, y1, y2, -ans, ans + 1, ans - 1, v],
    '축이 정의역의 끝이면 양 끝의 함숫값이 공역의 양 끝이 돼.',
    'f(${nS(p)})=${nS(y1)}, f(${nS(q)})=${nS(y2)}이고 일대일대응이면 치역이 공역과 같으니까 c=${nS(ans)}이야.',
  );
}

GenItem? _t1CountA(Random r) {
  final c = rI(r, 1, 3), v = rI(r, -2, 6);
  final w = c - rI(r, 1, 3);
  final big = rI(r, 3, 6);
  final lower = v - big * (c - w) - 1;
  final sums = <int>[];
  for (var a = -30; a <= 30; a++) {
    for (var b = -90; b <= 90; b++) {
      if (mixBijectiveR([Seg(a, b, -inf, false, c.toDouble(), false)], [_incQuad(c, v)]) && a * w + b > lower) sums.add(a);
    }
  }
  _chk.ok(sums.length == big && sums.reduce(min) == 1 && sums.reduce(max) == big, true);
  final ask = r.nextBool();
  final ans = ask ? big * (big + 1) ~/ 2 : big;
  return _num(
    r,
    _t1,
    'count_a',
    '정수 a, b에 대하여 f(x)=ax+b (x<${nS(c)}), f(x)=${_vf(c, v)} (x≥${nS(c)})로 정의된 함수 f가 실수 전체의 집합에서 역함수를 가지고 f(${nS(w)})>${nS(lower)}일 때, 가능한 a의 ${ask ? '값을 모두 더한 값을 구하시오.' : '개수를 구하시오.'}',
    ans,
    [big * (big + 1) ~/ 2, big, ans + 1, ans - 1, big + 1, ans + 2, ans * 2],
    '오른쪽 조각이 증가하니까 a>0이고, 경계에서 값이 이어져야 해. 그 다음 주어진 부등식으로 a의 범위를 구해.',
    '경계 x=${nS(c)}에서 ${tS(c, 'a')}+b=${nS(v)}이니까 b=${v == 0 ? '−' : '${nS(v)}−'}${tS(c, 'a')}이야. f(${nS(w)})=${v == 0 ? '−' : '${nS(v)}−'}${tS(c - w, 'a')}>${nS(lower)}에서 a<${big + 1}이고 a>0이야. 정수 a는 1부터 $big까지야.',
    min: 1,
  );
}

({String text, bool ok}) _viewInv(Random r) {
  final a0 = pk<int>(r, [1, -1, 2]);
  final h = rI(r, -3, 4), v = rI(r, -5, 6);
  final co = quadHV(a0, h, v);
  final kind = r.nextInt(3);
  double lo, hi;
  bool loInc, hiInc;
  if (kind == 0) {
    lo = h.toDouble();
    loInc = true;
    hi = inf;
    hiInc = false;
  } else if (kind == 1) {
    lo = -inf;
    loInc = false;
    hi = (h + rI(r, -2, 2)).toDouble();
    hiInc = true;
  } else {
    lo = (h - rI(r, 1, 3)).toDouble();
    hi = (h + rI(r, 0, 3)).toDouble();
    loInc = true;
    hiInc = true;
  }
  final q = QSeg(co[0], co[1], co[2], lo, loInc, hi, hiInc);
  return (text: 'f(x)=${quadS(co[0], co[1], co[2])}, 정의역 ${domSet(lo, loInc, hi, hiInc)}', ok: q.selfInjective);
}

GenItem? _t1View(Random r) {
  final l = [for (var i = 0; i < 3; i++) _viewInv(r)];
  if (!l.any((e) => e.ok) || l.every((e) => e.ok)) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (l[i].ok) i]);
  return txtI(
    r,
    _t1,
    'view_inv',
    '〈보기〉에서 공역을 치역과 같게 잡았을 때 역함수가 존재하는 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${l[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '축이 정의역 안쪽에 있으면 일대일이 아니라서 역함수가 없어.',
    '정의역이 축의 한쪽에만 있는 것만 일대일이야. 답은 $correct이야.',
  );
}

// ───────── 유형 2. 직선 y=x 대칭과 교점 ─────────

({int p, int q, int t})? _linMeet(Random r) {
  final p = pk<int>(r, [2, 3, 4, 5]);
  final t = zI(r, -5, 5);
  final q = t * (1 - p);
  if (q.abs() > 22) return null;
  return (p: p, q: q, t: t);
}

List<(int, int)> _meetLin(int p, int q) {
  final out = <(int, int)>[];
  for (var x = -80; x <= 80; x++) {
    final y = p * x + q;
    if (p * y + q == x) out.add((x, y));
  }
  return out;
}

GenItem? _t2LinSum(Random r) {
  final k = _linMeet(r);
  if (k == null) return null;
  final pts = _meetLin(k.p, k.q);
  _chk.ok(pts.length == 1 && pts.first == (k.t, k.t), true);
  final ask = r.nextInt(3);
  final what = ['x좌표와 y좌표의 합', 'x좌표', 'x좌표와 y좌표의 곱'][ask];
  final ans = [2 * k.t, k.t, k.t * k.t][ask];
  return _num(
    r,
    _t2,
    'lin_sum',
    'f(x)=${linS(k.p, k.q)}의 그래프와 y=$_inv(x)의 그래프의 교점의 $what은?',
    ans,
    [2 * k.t, k.t, k.t * k.t, k.q, -ans, ans + 1, ans - 1, k.p * k.t],
    '증가하는 함수와 그 역함수의 교점은 직선 y=x 위에 있어. f(x)=x를 풀어.',
    '${linS(k.p, k.q)}=x에서 x=${nS(k.t)}이니까 교점은 ${_pt(k.t, k.t)}야. $what은 ${nS(ans)}이야.',
  );
}

double _fq(int h, int v, double x) => (x - h) * (x - h) + v;

int _gridZeros(double Function(double) fn, double from) {
  var cnt = 0;
  double? prev;
  for (var i = 0; i <= 3200; i++) {
    final x = from + i / 64.0;
    final y = fn(x);
    if (y == 0) {
      cnt++;
      prev = null;
      continue;
    }
    if (prev != null && prev.sign != y.sign) cnt++;
    prev = y;
  }
  return cnt;
}

int _meetCount(int h, int v) {
  // f(x)=x, x≥h: x²−(2h+1)x+h²+v=0
  final b = -(2 * h + 1), c = h * h + v;
  final disc = b * b - 4 * c;
  if (disc < 0) return 0;
  final roots = disc == 0 ? [-b / 2.0] : [(-b - sqrt(disc)) / 2, (-b + sqrt(disc)) / 2];
  return roots.where((x) => x >= h - 1e-9).length;
}

GenItem? _t2QuadXSum(Random r) {
  final h = rI(r, -3, 4);
  final v = h;
  _chk.ok(_meetCount(h, v) == 2 && _gridZeros((x) => _fq(h, v, x) - x, h.toDouble()) == 2, true);
  final ask = r.nextInt(3);
  final what = ['x좌표의 합', 'x좌표의 곱', 'y좌표의 합'][ask];
  final ans = [2 * h + 1, h * (h + 1), 2 * h + 1][ask];
  return _num(
    r,
    _t2,
    'quad_x_sum',
    'f(x)=${quadS(1, -2 * h, h * h + h)} (x≥${nS(h)})의 그래프와 y=$_inv(x)의 그래프가 만나는 두 점의 $what은?',
    ans,
    [2 * h + 1, h * (h + 1), h, h + 1, -ans, ans + 1, ans - 1, 2 * h],
    'f는 x≥${nS(h)}에서 증가해. 교점은 f(x)=x의 해야.',
    'f(x)=x에서 ${quadS(1, -(2 * h + 1), h * h + h)}=0이니까 (x${sS(-h)})(x${sS(-(h + 1))})=0이야. x=${nS(h)}, ${nS(h + 1)}이고 둘 다 x≥${nS(h)}를 만족해. $what은 ${nS(ans)}이야.',
  );
}

GenItem? _t2CountMeet(Random r) {
  final h = rI(r, -3, 4), v = h + rI(r, -3, 3);
  final cnt = _meetCount(h, v);
  _chk.ok(_gridZeros((x) => _fq(h, v, x) - x, h.toDouble()) == cnt, true);
  return _num(
    r,
    _t2,
    'count_meet',
    'f(x)=${quadS(1, -2 * h, h * h + v)} (x≥${nS(h)})의 그래프와 y=$_inv(x)의 그래프가 만나는 점의 개수는?',
    cnt,
    [0, 1, 2, 3, 4],
    'f가 증가하니까 교점은 f(x)=x의 해야. 그 해가 x≥${nS(h)}를 만족하는지도 확인해.',
    'f(x)=x에서 ${quadS(1, -(2 * h + 1), h * h + v)}=0이야. 이 방정식의 근 중 x≥${nS(h)}를 만족하는 것만 세면 $cnt개야.',
    min: 0,
  );
}

GenItem? _t2LinA(Random r) {
  final a0 = pk<int>(r, [2, 3, 4, 5]);
  final t = zI(r, -5, 5);
  final q = t * (1 - a0);
  if (q.abs() > 22) return null;
  final found = [for (var a = -30; a <= 30; a++) if (a > 0 && a != 1 && a * t + q == t) a];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return _num(
    r,
    _t2,
    'lin_a',
    'f(x)=ax${sS(q)} (a>0, a≠1)의 그래프와 y=$_inv(x)의 그래프의 교점의 x좌표가 ${nS(t)}일 때, 상수 a의 값은?',
    a0,
    [-a0, a0 + 1, a0 - 1, q, t, 1, a0 + 2],
    '증가하는 함수의 교점은 y=x 위에 있어. 교점의 좌표를 (t, t)라 하고 f(t)=t를 이용해.',
    'f(${nS(t)})=${nS(t)}이니까 ${tS(t, 'a')}${sS(q)}=${nS(t)}에서 a=${nS(a0)}이야. a>0이고 a≠1을 만족해.',
  );
}

GenItem? _t2QuadAInt(Random r) {
  final h = rI(r, -3, 4);
  final a0 = h * h + h;
  final found = <int>[];
  for (var a = -60; a <= 60; a++) {
    if (_meetCount(h, a - h * h) == 2 && _gridZeros((x) => _fq(h, a - h * h, x) - x, h.toDouble()) == 2) found.add(a);
  }
  _chk.ok(found.length == 1 && found.first == a0, true);
  final t = h + rI(r, 1, 4);
  final ans = t * t - 2 * h * t + a0;
  return _num(
    r,
    _t2,
    'quad_a_int',
    '정수 a에 대하여 f(x)=${quadS(1, -2 * h, 0)}+a (x≥${nS(h)})의 그래프와 y=$_inv(x)의 그래프가 서로 다른 두 점에서 만날 때, f(${nS(t)})의 값을 구하시오.',
    ans,
    [a0, -ans, ans + 1, ans - 1, ans + 2, ans - 2],
    '교점은 f(x)=x의 해야. 이차방정식이 x≥${nS(h)}에서 서로 다른 두 실근을 가져야 해.',
    'f(x)=x에서 ${quadS(1, -(2 * h + 1), 0)}+a=0이야. 판별식이 양수이고 g(${nS(h)})≥0이어야 하니까 a=${nS(a0)}이야. f(${nS(t)})=${nS(ans)}이야.',
  );
}

// ───────── 유형 3. 역함수와 합성 ─────────

GenItem? _t3FiGVal(Random r) {
  final p = pk<int>(r, [2, 3, -2, 4, -3]);
  final q = rI(r, -6, 6);
  final quad = r.nextBool();
  final gp = rI(r, -3, 3), gq = rI(r, -4, 4);
  int g(int x) => quad ? x * x + gp * x + gq : gp * x + gq;
  if (!quad && gp == 0) return null;
  final t = rI(r, -4, 6);
  final s = g(t);
  if ((s - q) % p != 0) return null;
  final u = (s - q) ~/ p;
  final found = [for (var x = -300; x <= 300; x++) if (p * x + q == s) x];
  _chk.ok(found.length == 1 && found.first == u, true);
  return _num(
    r,
    _t3,
    'fi_g_val',
    'f(x)=${linS(p, q)}, g(x)=${quad ? quadS(1, gp, gq) : linS(gp, gq)}일 때, ($_inv∘g)(${nS(t)})의 값은?',
    u,
    [s, s + q, -u, u + 1, u - 1, p * s + q, u + 2],
    '($_inv∘g)(a)=b이면 f(b)=g(a)야. g(${nS(t)})의 값을 먼저 구해.',
    'g(${nS(t)})=${nS(s)}이야. $_inv(${nS(s)})=b이면 f(b)=${nS(s)}이니까 ${linS(p, q).replaceAll('x', 'b')}=${nS(s)}에서 b=${nS(u)}이야.',
  );
}

GenItem? _t3EqSum(Random r) {
  final p = pk<int>(r, [2, 3, -2, 4]);
  final q = rI(r, -5, 5);
  final gb = rI(r, -5, 5), gc = rI(r, -6, 4);
  final k = rI(r, 1, 6);
  final m = p * k + q; // g(a)=f(k)
  final disc = gb * gb - 4 * (gc - m);
  if (disc <= 0) return null;
  final s = sqrt(disc);
  final roots = [(-gb - s) / 2, (-gb + s) / 2];
  for (final a in roots) {
    _chk.ok((a * a + gb * a + gc - m).abs() < 1e-6, true);
  }
  _chk.ok(((roots[0] + roots[1]) - (-gb)).abs() < 1e-9, true);
  final ans = -gb;
  return _num(
    r,
    _t3,
    'eq_sum',
    'f(x)=${linS(p, q)}, g(x)=${quadS(1, gb, gc)}에 대하여 ($_inv∘g)(a)=${nS(k)}인 모든 실수 a의 값의 합은?',
    ans,
    [-ans, gc, m, ans + 1, ans - 1, k, ans + 2],
    '($_inv∘g)(a)=k는 g(a)=f(k)와 같아.',
    'g(a)=f(${nS(k)})=${nS(m)}이야. ${quadS(1, gb, gc - m).replaceAll('x', 'a')}=0의 두 실근의 합은 근과 계수의 관계로 ${nS(ans)}이야.',
  );
}

GenItem? _t3FindG(Random r) {
  final p = pk<int>(r, [2, 3, 4, -2]);
  final q = rI(r, -5, 5);
  final u = zI(r, -3, 3), v = rI(r, -4, 4);
  final a0 = p * u, b0 = p * v + q;
  final found = <(int, int)>[];
  for (var a = -40; a <= 40; a++) {
    for (var b = -90; b <= 90; b++) {
      var ok = true;
      for (var x = -4; x <= 4; x++) {
        if (p * (u * x + v) + q != a * x + b) ok = false;
      }
      if (ok) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final t = rI(r, -3, 5);
  final ans = a0 * t + b0;
  return _num(
    r,
    _t3,
    'find_g',
    'f(x)=${linS(p, q)}, g(x)=ax+b에 대하여 ($_inv∘g)(x)=${linS(u, v)}일 때, g(${nS(t)})의 값은?',
    ans,
    [a0 + b0, -ans, u * t + v, ans + 1, ans - 1, a0 * b0, ans + p],
    '($_inv∘g)(x)=h(x)의 양변에 f를 합성하면 g(x)=f(h(x))야.',
    'g(x)=f(${linS(u, v)})=${linS(a0, b0)}이야. g(${nS(t)})=${nS(ans)}이야.',
  );
}

GenItem? _t3TwoPos(Random r) {
  final p = pk<int>(r, [2, 3, 4]);
  final q = rI(r, -5, 5);
  final k = rI(r, 0, 3);
  final s = rI(r, 2, 4);
  final m = p * k + q;
  final okList = <int>[];
  for (var a = -80; a <= 80; a++) {
    final c = a - m;
    final disc = 4 * s * s - 4 * c;
    if (disc > 0 && c > 0) {
      final sq = sqrt(disc);
      final r1 = (2 * s - sq) / 2, r2 = (2 * s + sq) / 2;
      if (r1 > 1e-9 && r2 > 1e-9) okList.add(a);
    }
  }
  if (okList.length < 2) return null;
  final ask = r.nextBool();
  final sumA = okList.fold<int>(0, (x, y) => x + y);
  final ans = ask ? sumA : okList.length;
  return _num(
    r,
    _t3,
    'two_pos_roots',
    'f(x)=${linS(p, q)}, g(x)=${quadS(1, -2 * s, 0)}+a에 대하여 방정식 ($_inv∘g)(x)=${nS(k)}의 근이 서로 다른 두 양의 실수가 되도록 하는 정수 a의 ${ask ? '값을 모두 더한 값을 구하시오.' : '개수를 구하시오.'}',
    ans,
    [sumA, okList.length, ans + 1, ans - 1, okList.last, okList.first, ans + 2],
    '($_inv∘g)(x)=k는 g(x)=f(k)야. 판별식, 두 근의 합과 곱의 부호로 조건을 세워.',
    'g(x)=f(${nS(k)})=${nS(m)}에서 x²${sS(-2 * s)}x+a${sS(-m)}=0이야. 판별식이 양수이고 곱 a${sS(-m)}>0이야(합 ${2 * s}은 양수). 조건을 만족하는 정수 a를 모으면 ${ask ? '합이 ${nS(sumA)}' : '개수가 ${okList.length}'}이야.',
    min: 1,
  );
}

GenItem? _t3InvOfComp(Random r) {
  final p = pk<int>(r, [2, 3, -2, 4]), q = rI(r, -5, 5);
  final u = pk<int>(r, [2, 3, -1, -2]), v = rI(r, -5, 5);
  final x0 = rI(r, -4, 6);
  final order = r.nextBool(); // true: (g∘f)⁻¹, false: (f∘g)⁻¹
  final w = order ? u * (p * x0 + q) + v : p * (u * x0 + v) + q;
  final found = [for (var x = -300; x <= 300; x++) if ((order ? u * (p * x + q) + v : p * (u * x + v) + q) == w) x];
  _chk.ok(found.length == 1 && found.first == x0, true);
  final nm = order ? '(g∘f)' : '(f∘g)';
  return _num(
    r,
    _t3,
    'inv_of_comp',
    'f(x)=${linS(p, q)}, g(x)=${linS(u, v)}일 때, $nm⁻¹(${nS(w)})의 값은?',
    x0,
    [-x0, w, x0 + 1, x0 - 1, p * w + q, u * w + v, x0 + 2],
    '$nm⁻¹(w)=x는 $nm(x)=w와 같아.',
    '${order ? '(g∘f)(x)=g(f(x))' : '(f∘g)(x)=f(g(x))'}=${nS(w)}를 풀어. 안쪽부터 풀면 x=${nS(x0)}이야.',
  );
}

// ───────── 유형 4. 자신과 역함수가 같은 함수 ─────────

/// (ax+b)/(cx+d)가 정수 격자에서 f(f(x))=x인가(정의되는 점만).
bool _selfInv(int a, int b, int c, int d) {
  if (a * d - b * c == 0) return false;
  var seen = 0;
  for (var x = -9; x <= 9; x++) {
    final den = c * x + d;
    if (den == 0) continue;
    final nu = a * x + b;
    final n2 = a * nu + b * den, d2 = c * nu + d * den;
    if (d2 == 0) continue;
    seen++;
    if (n2 != x * d2) return false;
  }
  return seen > 5;
}

GenItem? _t4PickSelf(Random r) {
  final kind = r.nextInt(4);
  late String text;
  late bool same;
  if (kind == 0) {
    final c = rI(r, -6, 9);
    text = '${nS(c)}−x';
    same = _selfInv(-1, c, 0, 1);
  } else if (kind == 1) {
    final q = zI(r, -6, 6);
    text = 'x${sS(q)}';
    same = _selfInv(1, q, 0, 1);
  } else if (kind == 2) {
    final p = pk<int>(r, [2, 3, -2, -3, 4]);
    final q = rI(r, -5, 5);
    text = linS(p, q);
    same = _selfInv(p, q, 0, 1);
  } else {
    final c = pk<int>(r, [-4, -3, -2, 2, 3, 4]);
    final a = pk<int>(r, [-c, -c, -c + 1, -c - 1]);
    final b = rI(r, -5, 5);
    if (a * c - b == 0) return null;
    text = '(${tS(a, 'x')}${b == 0 ? '' : sS(b)})/(x${sS(c)})';
    same = _selfInv(a, b, 1, c);
  }
  final good = same ? '같다' : '같지 않다';
  final bads = same
      ? ['같지 않다', '상수함수이다', '일대일이 아니다', '정의역을 잘라야 한다']
      : ['같다', '상수함수이다', '일대일이 아니다', '정의역을 잘라야 한다'];
  return txtI(
    r,
    _t4,
    'pick_self',
    'f(x)=$text일 때 f=$_inv인지 고르시오.',
    good,
    bads,
    'f=$_inv이면 f(f(x))=x야. 직접 합성해서 확인해.',
    same ? 'f(f(x))를 계산하면 x가 돼서 역함수가 f와 같아.' : 'f(f(x))를 계산하면 x가 되지 않아서 역함수가 f와 달라.',
  );
}

GenItem? _t4CoeffB(Random r) {
  final b0 = rI(r, -7, 8);
  final p = rI(r, -3, 4);
  final w = -p + b0;
  final found = <(int, int)>[];
  for (var a = -6; a <= 6; a++) {
    if (a == 1) continue;
    for (var b = -40; b <= 40; b++) {
      if (_selfInv(a, b, 0, 1) && a * p + b == w) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (-1, b0), true);
  final ask = r.nextInt(3);
  final t = rI(r, -4, 6);
  final what = ['a+b', 'f(${nS(t)})', 'ab'][ask];
  final ans = [-1 + b0, -t + b0, -b0][ask];
  return _num(
    r,
    _t4,
    'coeff_b',
    'f(x)=ax+b (a≠1)의 역함수가 f와 같고 f(${nS(p)})=${nS(w)}일 때, $what의 값은?',
    ans,
    [-1 + b0, -t + b0, -b0, b0, w, ans + 1, ans - 1],
    'f=$_inv이면 f(f(x))=a²x+ab+b=x야. 조건 a≠1에서 a를 정해.',
    'a²=1이고 ab+b=0이야. a≠1이니까 a=−1이고 b는 마음대로야. f(${nS(p)})=${nS(w)}에서 b=${nS(b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t4FracSelf(Random r) {
  final c = pk<int>(r, [-5, -4, -3, -2, 2, 3, 4, 5]);
  final a0 = -c;
  final b = rI(r, -6, 6);
  if (b + c * c == 0) return null; // 상수함수 방지
  final found = [for (var a = -14; a <= 14; a++) if (_selfInv(a, b, 1, c)) a];
  _chk.ok(found.length == 1 && found.first == a0, true);
  final t = rI(r, -3, 5);
  final askVal = r.nextBool();
  final den = t + c;
  if (askVal && (den == 0 || (a0 * t + b) % den != 0)) return null;
  final ans = askVal ? (a0 * t + b) ~/ den : a0;
  return _num(
    r,
    _t4,
    askVal ? 'frac_self_val' : 'frac_self',
    'f(x)=(ax${b == 0 ? '' : sS(b)})/(x${sS(c)})의 역함수가 f와 같을 때, ${askVal ? '상수 a를 구한 뒤 f(${nS(t)})의 값은?' : '상수 a의 값은?'}',
    ans,
    [a0, -a0, c, b, ans + 1, ans - 1, ans + 2, -ans],
    'f(f(x))=x가 되어야 해. 분모의 상수항과 분자의 x의 계수는 부호가 반대여야 해.',
    '분수함수 (ax+b)/(x+c)가 자기 자신의 역함수이면 a=−c야. 그러니까 a=${nS(a0)}이야.${askVal ? ' 그때 f(${nS(t)})=${nS(ans)}이야.' : ''}',
  );
}

GenItem? _t4CountPairs(Random r) {
  final n = rI(r, 2, 6);
  var cnt = 0;
  for (var a = -n; a <= n; a++) {
    for (var b = -n; b <= n; b++) {
      if (_selfInv(a, b, 0, 1)) cnt++;
    }
  }
  _chk.ok(cnt == 2 * n + 2, true);
  return _num(
    r,
    _t4,
    'count_pairs',
    '정수 a, b (${nS(-n)}≤a≤$n, ${nS(-n)}≤b≤$n)에 대하여 f(x)=ax+b의 역함수가 f와 같도록 하는 순서쌍 (a, b)의 개수는?',
    cnt,
    [cnt + 1, cnt - 1, 2 * n + 1, n, 2 * n, cnt + 2, (2 * n + 1) * (2 * n + 1)],
    'f(f(x))=a²x+ab+b=x를 풀어서 a와 b의 조건을 구해.',
    'a²=1이고 ab+b=0이야. a=−1이면 b는 아무 정수나 되고, a=1이면 b=0이야. 순서쌍은 모두 $cnt개야.',
    min: 1,
  );
}

GenItem? _t4SymPoint(Random r) {
  final n = rI(r, 4, 5);
  final f = [for (var i = 0; i < n; i++) i];
  final idx = [for (var i = 0; i < n; i++) i]..shuffle(r);
  for (var i = 0; i + 1 < n; i += 2) {
    if (r.nextBool()) {
      f[idx[i]] = idx[i + 1];
      f[idx[i + 1]] = idx[i];
    }
  }
  final a = r.nextInt(n);
  var c = r.nextInt(n);
  if (c == a || c == f[a]) c = (c + 1) % n;
  if (c == a || c == f[a]) return null;
  if (f[a] == a || f[c] == c) return null;
  final b = f[a], d = f[c];
  final vals = <int>{};
  final g = List<int>.filled(n, 0);
  void rec(int i) {
    if (i == n) {
      var inv = true;
      for (var x = 0; x < n; x++) {
        if (g[g[x]] != x) inv = false;
      }
      if (inv && g[a] == b && g[c] == d) vals.add(g[b] + g[d]);
      return;
    }
    for (var v = 0; v < n; v++) {
      g[i] = v;
      rec(i + 1);
    }
  }

  rec(0);
  final ans = a + c + 2;
  _chk.ok(vals.length == 1 && vals.first == a + c, true);
  return _num(
    r,
    _t4,
    'sym_point',
    'X={1, 2, 3, 4${n == 5 ? ', 5' : ''}}에서 X로의 일대일대응 f가 f=$_inv이고 f(${a + 1})=${b + 1}, f(${c + 1})=${d + 1}일 때, f(${b + 1})+f(${d + 1})의 값은?',
    ans,
    [ans + 1, ans - 1, b + d + 2, ans + 2, ans - 2, a + c + 1],
    'f=$_inv이면 f(a)=b일 때 f(b)=a야.',
    'f=$_inv이니까 f(${a + 1})=${b + 1}이면 f(${b + 1})=${a + 1}이야. 마찬가지로 f(${d + 1})=${c + 1}이야. 합은 $ans이야.',
  );
}

GenItem? _t4View(Random r) {
  final its = <({String text, bool ok})>[];
  for (var i = 0; i < 3; i++) {
    final kind = r.nextInt(4);
    if (kind == 0) {
      final c = rI(r, -6, 9);
      its.add((text: 'f(x)=${nS(c)}−x', ok: _selfInv(-1, c, 0, 1)));
    } else if (kind == 1) {
      final q = zI(r, -6, 6);
      its.add((text: 'f(x)=x${sS(q)}', ok: _selfInv(1, q, 0, 1)));
    } else if (kind == 2) {
      final p = pk<int>(r, [2, 3, -2, -3]);
      final q = rI(r, -5, 5);
      its.add((text: 'f(x)=${linS(p, q)}', ok: _selfInv(p, q, 0, 1)));
    } else {
      final c = pk<int>(r, [-4, -3, -2, 2, 3, 4]);
      final a = r.nextBool() ? -c : -c + pk<int>(r, [-1, 1]);
      final b = rI(r, -5, 5);
      if (a * c - b == 0) return null;
      its.add((text: 'f(x)=(${tS(a, 'x')}${b == 0 ? '' : sS(b)})/(x${sS(c)})', ok: _selfInv(a, b, 1, c)));
    }
  }
  if (!its.any((e) => e.ok) || its.every((e) => e.ok)) return null;
  final correct = GenKit.combo([for (var i = 0; i < 3; i++) if (its[i].ok) i]);
  return txtI(
    r,
    _t4,
    'view_self',
    '〈보기〉에서 역함수가 자기 자신과 같은 함수만을 있는 대로 고른 것은? (단, 정의되는 x에서만 생각한다.)\n${[for (var i = 0; i < 3; i++) '${_names[i]}. ${its[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    'f(f(x))=x가 되는지 확인해. 일차함수는 기울기가 −1이거나 항등함수일 때야.',
    '${[for (var i = 0; i < 3; i++) '${_names[i]}은 ${its[i].ok ? '맞아' : '아니야'}'].join(', ')}. 답은 $correct이야.',
  );
}

// ───────── 유형 5. 함수와 역함수의 교점·좌표 ─────────

GenItem? _t5MeetPt(Random r) {
  final k = _linMeet(r);
  if (k == null) return null;
  final pts = _meetLin(k.p, k.q);
  _chk.ok(pts.length == 1 && pts.first == (k.t, k.t), true);
  final good = _pt(k.t, k.t);
  final bads = <String>{_pt(k.t + 1, k.t + 1), _pt(0, k.q), _pt(k.q, k.q), _pt(k.t, k.p * k.t), _pt(k.q, k.t), _pt(-k.t, -k.t)}..remove(good);
  if (bads.length < 4) return null;
  return txtI(
    r,
    _t5,
    'meet_pt',
    'f(x)=${linS(k.p, k.q)}일 때 y=f(x)와 y=x의 교점의 좌표는?',
    good,
    bads.take(4).toList(),
    '일차식끼리 연립해서 풀어. 교점은 f(x)=x의 해야.',
    '${linS(k.p, k.q)}=x에서 x=${nS(k.t)}이고 y=x이니까 교점은 $good이야.',
  );
}

GenItem? _t5MeetTri(Random r) {
  final k = _linMeet(r);
  if (k == null || k.q == 0) return null;
  const ax = 0, bx = 0 + 0;
  final ay = k.q, by = 0, bx2 = k.q;
  final cross = ((ax - k.t) * (by - k.t) - (ay - k.t) * (bx2 - k.t)).abs();
  if (cross == 0 || cross % 2 != 0 || bx != 0) return null;
  final area = cross ~/ 2;
  return _num(
    r,
    _t5,
    'meet_tri',
    'f(x)=${linS(k.p, k.q)}의 그래프와 y=$_inv(x)의 그래프의 교점을 P, y=f(x)의 그래프가 y축과 만나는 점을 A, y=$_inv(x)의 그래프가 x축과 만나는 점을 B라 할 때, 삼각형 PAB의 넓이는?',
    area,
    [cross, area + 1, area - 1, k.q.abs(), area * 2 + 1, area + 2, (k.q * k.q).abs() ~/ 2],
    '교점 P는 y=x 위에 있어. A는 (0, f(0)), B는 (f(0), 0)이야. 좌표로 넓이를 구해.',
    'P=${_pt(k.t, k.t)}, A=${_pt(0, ay)}, B=${_pt(bx2, 0)}이야. 좌표로 넓이를 구하면 $area이야.',
    min: 1,
  );
}

GenItem? _t5LinParam(Random r) {
  final a0 = pk<int>(r, [2, 3, 4, 5]);
  final t = zI(r, -4, 5);
  final b0 = t * (1 - a0);
  if (b0.abs() > 20) return null;
  final x1 = t + zI(r, -3, 3);
  final y1 = a0 * x1 + b0;
  final found = <(int, int)>[];
  for (var a = -20; a <= 20; a++) {
    for (var b = -60; b <= 60; b++) {
      if (a > 0 && a != 1 && a * t + b == t && a * x1 + b == y1) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [a0 + b0, a0 - b0, a0 * b0][ask];
  return _num(
    r,
    _t5,
    'lin_param',
    'f(x)=ax+b (a>0, a≠1)의 그래프가 점 ${_pt(x1, y1)}을 지나고, y=f(x)의 그래프와 y=$_inv(x)의 그래프의 교점의 x좌표가 ${nS(t)}일 때, $what의 값은?',
    ans,
    [a0 + b0, a0 - b0, a0 * b0, a0, b0, -ans, ans + 1],
    '교점은 y=x 위에 있으니까 f(${nS(t)})=${nS(t)}이야. 지나는 점으로 식을 하나 더 세워.',
    'f(${nS(t)})=${nS(t)}와 f(${nS(x1)})=${nS(y1)}을 연립하면 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t5InvPt(Random r) {
  final a0 = pk<int>(r, [2, 3, 4]);
  final t = zI(r, -4, 5);
  final b0 = t * (1 - a0);
  if (b0.abs() > 20) return null;
  final q = t + zI(r, -3, 3);
  final p = a0 * q + b0;
  final found = <(int, int)>[];
  for (var a = -20; a <= 20; a++) {
    for (var b = -60; b <= 60; b++) {
      if (a > 0 && a != 1 && a * t + b == t && a * q + b == p) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(2);
  final what = ['a+b', 'ab'][ask];
  final ans = [a0 + b0, a0 * b0][ask];
  return _num(
    r,
    _t5,
    'inv_pt_param',
    'f(x)=ax+b (a>0, a≠1)에 대하여 $_inv(${nS(p)})=${nS(q)}이고 y=f(x)의 그래프와 y=$_inv(x)의 그래프의 교점의 x좌표가 ${nS(t)}일 때, $what의 값은?',
    ans,
    [a0 + b0, a0 * b0, a0, b0, -ans, ans + 1, ans - 1],
    '$_inv(p)=q이면 f(q)=p야. 교점의 조건 f(t)=t와 함께 연립해.',
    '$_inv(${nS(p)})=${nS(q)}이니까 f(${nS(q)})=${nS(p)}이고, f(${nS(t)})=${nS(t)}이야. 연립하면 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t5SymDist(Random r) {
  final p = rI(r, -5, 6), w = rI(r, -5, 8);
  if (p == w) return null;
  final d2 = (p - w) * (p - w) + (w - p) * (w - p);
  final ask = r.nextInt(3);
  final what = ['선분 AB의 길이의 제곱', 'B의 x좌표와 y좌표의 곱', 'B의 x좌표와 y좌표의 합'][ask];
  final ans = [d2, w * p, w + p][ask];
  return _num(
    r,
    _t5,
    'sym_dist',
    '함수 f의 그래프 위의 점 A${_pt(p, w)}을 직선 y=x에 대하여 대칭이동한 점을 B라 하면 B는 y=$_inv(x)의 그래프 위에 있다. $what은?',
    ans,
    [d2, w * p, w + p, d2 ~/ 2, -ans, ans + 1, ans - 1, p - w],
    '직선 y=x에 대한 대칭이동은 x좌표와 y좌표를 맞바꾸는 거야.',
    'B=${_pt(w, p)}이야. ${ask == 0 ? 'AB의 제곱은 (${nS(p - w)})²+(${nS(w - p)})²=${nS(d2)}이야.' : '$what은 ${nS(ans)}이야.'}',
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, 'f(x)=x²−4x+5의 정의역이 {x|x≥a}이고 공역이 치역과 같다. 이 함수의 역함수가 존재하도록 하는 a의 최솟값은?', '2', ['−2', '0', '1', '4'], '정의역이 축의 한쪽에만 있어야 일대일대응이야.', 'f(x)=(x−2)²+1이고 축은 x=2야. 정의역이 축의 한쪽이어야 하니까 a≥2이고 최솟값은 2야.'),
  _fx(_t1, 'f(x)=ax−1 (x<2), f(x)=x+3 (x≥2)로 정의된 함수 f가 실수 전체의 집합에서 역함수를 가질 때, 상수 a의 값은?', '3', ['−3', '2', '4', '6'], '경계에서 값이 이어지고 기울기의 부호가 같아야 해.', '오른쪽 조각은 증가하고 x=2에서 5부터 시작해. 왼쪽 조각도 증가해야 하니까 a>0이고, 이어지려면 2a−1=5에서 a=3이야.'),
  _fx(_t1, '정의역이 {x|1≤x≤3}이고 공역이 {y|2≤y≤c}인 함수 f(x)=x²−2x+3이 일대일대응일 때, 상수 c의 값은?', '6', ['2', '3', '5', '9'], '축이 정의역의 왼쪽 끝이야.', '축 x=1이 정의역의 왼쪽 끝이라서 증가해. f(1)=2, f(3)=6이니까 치역은 2≤y≤6이고 c=6이야.'),
  _fx(_t1, '정수 a, b에 대하여 f(x)=ax+b (x<2), f(x)=(x−2)²+3 (x≥2)로 정의된 함수 f가 실수 전체의 집합에서 역함수를 가지고 f(−3)>−20일 때, 가능한 a의 값을 모두 더한 값을 구하시오.', '10', ['6', '9', '15', '20'], '오른쪽 조각이 증가하니까 a>0이고 경계에서 값이 이어져야 해.', '오른쪽 조각은 f(2)=3부터 시작해서 증가하니까 왼쪽도 증가해야 해서 a>0이야. 2a+b=3에서 b=3−2a야. f(−3)=−3a+b=3−5a>−20에서 a<23/5야. 정수 a는 1, 2, 3, 4이고 합은 10이야.'),
  _fx(_t2, 'f(x)=3x−4의 그래프와 y=f⁻¹(x)의 그래프의 교점의 x좌표와 y좌표의 합은?', '4', ['−4', '2', '3', '6'], '증가하는 함수와 역함수의 교점은 y=x 위에 있어.', '증가하는 함수라서 교점은 f(x)=x의 해야. 3x−4=x에서 x=2이니까 교점은 (2, 2)이고 좌표의 합은 4야.'),
  _fx(_t2, 'f(x)=x²−2x+2 (x≥1)의 그래프와 y=f⁻¹(x)의 그래프가 만나는 두 점의 x좌표의 합은?', '3', ['1', '2', '4', '5'], 'f가 증가하니까 f(x)=x를 풀어.', 'f는 x≥1에서 증가하니까 교점은 f(x)=x의 해야. x²−3x+2=0에서 x=1 또는 2이고 둘 다 x≥1이야. 합은 3이야.'),
  _fx(_t2, 'f(x)=ax+3 (a>0, a≠1)의 그래프와 y=f⁻¹(x)의 그래프의 교점의 x좌표가 −3일 때, 상수 a의 값은?', '2', ['−2', '1', '3', '6'], '교점은 y=x 위에 있으니까 f(−3)=−3이야.', 'f(−3)=−3이니까 −3a+3=−3에서 a=2야. a>0이고 a≠1을 만족해.'),
  _fx(_t2, '정수 a에 대하여 f(x)=x²−2x+a (x≥1)의 그래프와 y=f⁻¹(x)의 그래프가 서로 다른 두 점에서 만날 때, f(5)의 값을 구하시오.', '17', ['15', '12', '21', '10'], '교점은 f(x)=x의 해야. x≥1에서 서로 다른 두 실근이 있어야 해.', 'x²−3x+a=0이 x≥1에서 서로 다른 두 실근을 가져야 해. 판별식 9−4a>0에서 a<9/4이고 g(1)=a−2≥0에서 a≥2야. 정수 a=2이고 f(5)=25−10+2=17이야.'),
  _fx(_t3, 'f(x)=2x+3, g(x)=x+4일 때, (f⁻¹∘g)(5)의 값은?', '3', ['−3', '4', '6', '9'], '(f⁻¹∘g)(5)=b이면 f(b)=g(5)야.', 'g(5)=9야. f⁻¹(9)=b이면 f(b)=9이니까 2b+3=9에서 b=3이야.'),
  _fx(_t3, 'f(x)=2x−3, g(x)=x²−x−1에 대하여 (f⁻¹∘g)(a)=4를 만족하는 모든 실수 a의 값의 합은?', '1', ['−1', '0', '5', '6'], '(f⁻¹∘g)(a)=4는 g(a)=f(4)와 같아.', 'f(4)=5이니까 a²−a−1=5에서 a²−a−6=0이야. a=3 또는 −2이고 합은 1이야.'),
  _fx(_t3, 'f(x)=2x+1, g(x)=ax+b에 대하여 (f⁻¹∘g)(x)=3x−2일 때, g(2)의 값은?', '9', ['5', '7', '11', '13'], '양변에 f를 합성하면 g(x)=f(3x−2)야.', 'g(x)=f(3x−2)=2(3x−2)+1=6x−3이야. g(2)=9야.'),
  _fx(_t3, 'f(x)=2x+1, g(x)=x²−4x+a에 대하여 방정식 (f⁻¹∘g)(x)=1이 서로 다른 두 양의 실근을 가지도록 하는 정수 a의 값을 모두 더한 값을 구하시오.', '15', ['9', '12', '18', '6'], '(f⁻¹∘g)(x)=1은 g(x)=f(1)과 같아.', 'g(x)=f(1)=3에서 x²−4x+a−3=0이야. 판별식 16−4(a−3)>0에서 a<7이고 두 근의 곱 a−3>0에서 a>3이야. 합 4는 양수야. 정수 a=4, 5, 6이고 합은 15야.'),
  _fx(_t4, 'f(x)=4−x일 때 f=f⁻¹인지 고르시오.', '같다', ['같지 않다', '상수함수이다', '일대일이 아니다', '정의역을 잘라야 한다'], 'f(f(x))=x인지 확인해.', 'y=4−x에서 x=4−y이니까 역함수도 4−x야. 그래서 f=f⁻¹이야.'),
  _fx(_t5, 'f(x)=3x−2일 때 y=f(x)와 y=x의 교점의 좌표는?', '(1, 1)', ['(2, 2)', '(0, −2)', '(2, 4)', '(1, 3)'], '교점은 f(x)=x의 해야.', '3x−2=x에서 x=1이니까 교점은 (1, 1)이야.'),
];

AdvUnit buildUnit291() => AdvUnit(
  levelId: 'H-FN-29-1',
  title: '역함수 [심화]',
  groupLabel: '역함수 심화',
  tail: '역함수는 일대일대응일 때만 있고, 증가하는 함수와 역함수의 교점은 y=x 위에 있어.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '역함수가 존재할 조건', {
      'quad_dom_min': _t1QuadDomMin,
      'piece_a': _t1PieceA,
      'cod_c': _t1CodC,
      'count_a': _t1CountA,
      'view_inv': _t1View,
    }),
    AdvTypeDef(_t2, '직선 y=x 대칭과 교점', {
      'lin_sum': _t2LinSum,
      'quad_x_sum': _t2QuadXSum,
      'count_meet': _t2CountMeet,
      'lin_a': _t2LinA,
      'quad_a_int': _t2QuadAInt,
    }),
    AdvTypeDef(_t3, '역함수와 합성', {
      'fi_g_val': _t3FiGVal,
      'eq_sum': _t3EqSum,
      'find_g': _t3FindG,
      'two_pos_roots': _t3TwoPos,
      'inv_of_comp': _t3InvOfComp,
    }),
    AdvTypeDef(_t4, '자신과 역함수가 같은 함수', {
      'pick_self': _t4PickSelf,
      'coeff_b': _t4CoeffB,
      'frac_self': _t4FracSelf,
      'frac_self_val': _t4FracSelf,
      'count_pairs': _t4CountPairs,
      'sym_point': _t4SymPoint,
      'view_self': _t4View,
    }),
    AdvTypeDef(_t5, '함수와 역함수의 교점·좌표', {
      'meet_pt': _t5MeetPt,
      'meet_tri': _t5MeetTri,
      'lin_param': _t5LinParam,
      'inv_pt_param': _t5InvPt,
      'sym_dist': _t5SymDist,
    }),
  ],
);
