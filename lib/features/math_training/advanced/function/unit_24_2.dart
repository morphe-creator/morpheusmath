import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-24-2 일대일함수와 이차함수의 관계 [심화]
const _t1 = 'adv_oto_restrict';
const _t2 = 'adv_oto_quad_line';
const _t3 = 'adv_oto_disjoint';
const _t4 = 'adv_oto_half_axis';
const _t5 = 'adv_oto_gap_ok';

final GenCheck _chk = GenCheck();

String _qs(List<int> k) => quadS(k[0], k[1], k[2]);

QSeg _qq(List<int> k, double lo, bool li, double hi, bool hii) =>
    QSeg(k[0], k[1], k[2], lo, li, hi, hii);

// ───────── 유형 1. 정의역을 제한해서 일대일함수 만들기 ─────────

GenItem? _t1IntervalK(Random r) {
  final a = pk(r, [1, 1, -1, 2]);
  final h = rI(r, -3, 4), v = rI(r, -5, 5), len = rI(r, 2, 5);
  final k = quadHV(a, h, v);
  final set = [
    for (var x = -30; x <= 30; x++)
      if (qsegsInjective([_qq(k, x.toDouble(), true, x + len.toDouble(), true)])) x,
  ];
  _chk.ok(set.every((x) => x <= h - len || x >= h) && set.length == 61 - (len - 1), true);
  final good = 'k≤${nS(h - len)} 또는 k≥${nS(h)}';
  return txtI(
    r,
    _t1,
    'interval_k',
    '함수 f(x)=${_qs(k)}의 정의역이 {x|k≤x≤k+$len}일 때, f가 일대일함수가 되도록 하는 k의 범위는?',
    good,
    [
      '${nS(h - len)}<k<${nS(h)}',
      'k<${nS(h - len)} 또는 k>${nS(h)}',
      'k≤${nS(h - len)} 또는 k≥${nS(h + len)}',
      'k≤${nS(h)} 또는 k≥${nS(h + len)}',
    ],
    '이차함수는 축을 기준으로 y값이 대칭이니까 정의역 안에 축이 들어오면 안 돼.',
    '축은 x=${nS(h)}이야. 구간이 축의 왼쪽에 있으려면 k+$len≤${nS(h)}에서 k≤${nS(h - len)}이고 오른쪽에 있으려면 k≥${nS(h)}이야. $good이야.',
  );
}

GenItem? _t1ViewDom(Random r) {
  final items = <(List<int>, double, bool, double, bool)>[];
  for (var i = 0; i < 3; i++) {
    final a = pk(r, [1, 1, -1]);
    final k = quadHV(a, rI(r, -3, 4), rI(r, -5, 5));
    final p = rI(r, -2, 4), q = p + rI(r, 2, 6);
    items.add((k, p.toDouble(), r.nextBool(), q.toDouble(), r.nextBool()));
  }
  final idx = [
    for (var i = 0; i < 3; i++)
      if (qsegsInjective([_qq(items[i].$1, items[i].$2, items[i].$3, items[i].$4, items[i].$5)])) i,
  ];
  if (idx.isEmpty) return null;
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t1,
    'view_dom',
    '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${names[i]}. f(x)=${_qs(items[i].$1)}, 정의역 ${domSet(items[i].$2, items[i].$3, items[i].$4, items[i].$5)}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '축의 위치와 정의역을 비교해. 축이 정의역의 끝에 있어도 일대일이야.',
    '축이 정의역 안쪽에 들어 있지 않은 것만 일대일함수야. 답은 $correct이야.',
  );
}

GenItem? _t1CountK(Random r) {
  final len = rI(r, 3, 6), m = pk(r, [1, 2, -1]);
  final lo = -rI(r, 3, 6), hi = 2 * len + rI(r, 2, 5);
  final good = <int>[];
  for (var a = lo; a <= hi; a++) {
    if (qsegsInjective([QSeg(1, -m * a, 0, (a - len).toDouble(), true, a.toDouble(), true)])) good.add(a);
  }
  if (good.length < 3) return null;
  final mt = m == 1 ? '−ax' : (m == 2 ? '−2ax' : '+ax');
  return numI(
    r,
    _t1,
    'count_k',
    '함수 f(x)=x²$mt의 정의역이 {x|a−$len≤x≤a}일 때, f가 일대일함수가 되도록 하는 정수 a의 개수를 구하시오. (단, ${nS(lo)}≤a≤$hi)',
    good.length,
    [good.length + 1, good.length - 1, hi - lo + 1, good.length + 2, good.length - 2],
    '축이 a에 따라 움직여. 구간이 축의 한쪽에 있도록 하는 a의 범위를 구해.',
    '축 x=${m == 1 ? 'a/2' : (m == 2 ? 'a' : '−a/2')}이고 구간 [a−$len, a]가 축의 한쪽에 놓이는 정수 a는 ${good.length}개야.',
    min: 1,
  );
}

GenItem? _t1RayMin(Random r) {
  final a = pk(r, [1, 1, -1, 2]);
  final h = rI(r, -4, 5), v = rI(r, -6, 6);
  final k = quadHV(a, h, v);
  final right = r.nextBool();
  final set = [
    for (var m = -40; m <= 40; m++)
      if (qsegsInjective([
        right ? _qq(k, m.toDouble(), true, inf, false) : _qq(k, -inf, false, m.toDouble(), true),
      ]))
        m,
  ];
  _chk.ok(right ? set.first == h : set.last == h, true);
  return numI(
    r,
    _t1,
    'ray_min',
    '함수 f(x)=${_qs(k)}의 정의역이 {x|x${right ? '≥' : '≤'}m}일 때, f가 일대일함수가 되도록 하는 m의 ${right ? '최솟값' : '최댓값'}은?',
    h,
    [-h, v, h + 1, h - 1, k[1]],
    '축을 기준으로 한쪽 반직선에서만 일대일이야. 축의 위치를 구해.',
    '축은 x=${nS(h)}이고 정의역이 축의 한쪽에만 있어야 하니까 m ${right ? '≥' : '≤'} ${nS(h)}이야. ${right ? '최솟값' : '최댓값'}은 ${nS(h)}이야.',
  );
}

// ───────── 유형 2. 이차함수 조각과 직선 조각을 만나게 잇기 ─────────

class _QL {
  _QL(this.quadRight, this.k, this.c, this.dir, this.m);
  final bool quadRight;
  final List<int> k;
  final int c, dir, m;
  int get qc => k[0] * c * c + k[1] * c + k[2];
  QSeg get quad => quadRight ? _qq(k, c.toDouble(), true, inf, false) : _qq(k, -inf, false, c.toDouble(), true);
  QSeg line(int slope, int icpt) => quadRight
      ? QSeg(0, slope, icpt, -inf, false, c.toDouble(), false)
      : QSeg(0, slope, icpt, c.toDouble(), false, inf, false);
  String show(String lineTxt) => quadRight
      ? 'f(x)=$lineTxt (x<${nS(c)}), f(x)=${_qs(k)} (x≥${nS(c)})'
      : 'f(x)=${_qs(k)} (x≤${nS(c)}), f(x)=$lineTxt (x>${nS(c)})';
}

_QL _ql(Random r, {bool vertexAtC = false}) {
  final c = rI(r, -2, 3);
  final quadRight = r.nextBool();
  final a = pk(r, [1, 1, -1, 2]);
  final off = vertexAtC ? 0 : rI(r, 0, 3);
  final h = quadRight ? c - off : c + off;
  final dir = quadRight ? (a > 0 ? 1 : -1) : (a > 0 ? -1 : 1);
  return _QL(quadRight, quadHV(a, h, rI(r, -5, 5)), c, dir, dir * rI(r, 1, 3));
}

GenItem? _t2MeetK(Random r) {
  final q = _ql(r);
  final k0 = q.qc - q.m * q.c;
  if (k0.abs() > 12) return null;
  final found = [
    for (var kk = -40; kk <= 40; kk++)
      if (q.m * q.c + kk == q.qc && qsegsInjective([q.line(q.m, kk), q.quad])) kk,
  ];
  _chk.ok(found.length == 1 && found.first == k0, true);
  return numI(
    r,
    _t2,
    'meet_k',
    '함수 ${q.show('${tS(q.m, 'x')}+k')}의 그래프가 x=${nS(q.c)}에서 만나고 f가 일대일함수일 때, 상수 k의 값은?',
    k0,
    [-k0, q.qc, k0 + 1, k0 - 1, k0 + 2],
    '만나는 점에서 두 식의 값이 같아야 해. 이차 조각의 방향과 직선의 기울기의 부호도 확인해.',
    'x=${nS(q.c)}에서 이차 조각의 값은 ${nS(q.qc)}이고 직선 조각의 값은 ${nS(q.m * q.c)}+k이야. k=${nS(k0)}이야. 이차 조각이 ${q.dir > 0 ? '늘어나는' : '줄어드는'} 쪽이고 기울기 ${nS(q.m)}도 ${q.dir > 0 ? '양수' : '음수'}라서 방향이 같아.',
  );
}

GenItem? _t2TwoUnknown(Random r) {
  final q = _ql(r);
  final a0 = q.dir * rI(r, 1, 3);
  final b0 = q.qc - a0 * q.c;
  final t = q.quadRight ? q.c - rI(r, 1, 3) : q.c + rI(r, 1, 3);
  final w = a0 * t + b0;
  if (b0.abs() > 12 || w.abs() > 20) return null;
  final found = <(int, int)>[];
  for (var a = -12; a <= 12; a++) {
    if (a == 0) continue;
    for (var b = -40; b <= 40; b++) {
      if (a * q.c + b == q.qc && a * t + b == w && qsegsInjective([q.line(a, b), q.quad])) found.add((a, b));
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(3);
  final what = ['ab', 'a+b', 'b−a'][ask];
  final ans = [a0 * b0, a0 + b0, b0 - a0][ask];
  return numI(
    r,
    _t2,
    'two_unknown',
    '함수 ${q.show('ax+b')}의 그래프가 x=${nS(q.c)}에서 만나고 f가 일대일함수이다. f(${nS(t)})=${nS(w)}일 때, $what의 값은?',
    ans,
    [a0 * b0, a0 + b0, b0 - a0, a0, b0, -ans].where((x) => x != ans).toList(),
    '직선이 지나는 두 점을 찾아서 a, b를 구해. 기울기의 부호는 이차 조각의 방향과 같아야 해.',
    '(${nS(q.c)}, ${nS(q.qc)})와 (${nS(t)}, ${nS(w)})를 지나니까 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t2QuadUnknown(Random r) {
  final c = rI(r, 1, 3), q0 = rI(r, 3, 8), m = rI(r, 2, 3);
  final lo = -rI(r, 2, 4), hi = c + rI(r, 2, 3);
  var sum = 0, cnt = 0;
  final bs = <int>[];
  for (var p = lo; p <= hi; p++) {
    final qc = c * c - 2 * p * c + q0;
    final b = qc - m * c;
    if (qsegsInjective([
      QSeg(0, m, b, -inf, false, c.toDouble(), false),
      QSeg(1, -2 * p, q0, c.toDouble(), true, inf, false),
    ])) {
      sum += b;
      cnt++;
      bs.add(b);
    }
  }
  _chk.ok(cnt == c - lo + 1, true);
  return numI(
    r,
    _t2,
    'quad_unknown',
    '함수 f(x)=${tS(m, 'x')}+b (x<$c), f(x)=x²−2ax+$q0 (x≥$c)의 그래프가 x=$c에서 만나고 f가 일대일함수가 되도록 하는 정수 a (${nS(lo)}≤a≤$hi)에 대하여, b의 값을 모두 더하시오.',
    sum,
    [sum + 1, sum - 1, bs.last, bs.first, sum + m, sum - m],
    '이차 조각의 축 x=a가 정의역 x≥$c의 안쪽에 들어오면 안 돼. 만나는 조건으로 b를 a로 나타내.',
    '축이 $c 이하여야 하니까 a≤$c이고 정수 a는 ${nS(lo)}부터 $c까지야. b=${nS(c * c + q0 - m * c)}${sS(-2 * c)}a이고 모두 더하면 ${nS(sum)}이야.',
  );
}

GenItem? _t2KnownF(Random r) {
  final q = _ql(r, vertexAtC: r.nextBool());
  final p0 = q.dir * rI(r, 1, 3);
  final q0 = q.qc - p0 * q.c;
  final side = q.quadRight ? -1 : 1;
  final t = q.c + side * rI(r, 1, 2), u = t + side * rI(r, 1, 2);
  final w = p0 * t + q0;
  if (q0.abs() > 20 || w.abs() > 30) return null;
  final found = <(int, int)>[];
  for (var p = -15; p <= 15; p++) {
    if (p == 0) continue;
    for (var s = -40; s <= 40; s++) {
      if (p * q.c + s == q.qc && p * t + s == w && qsegsInjective([q.line(p, s), q.quad])) found.add((p, s));
    }
  }
  _chk.ok(found.length == 1 && found.first == (p0, q0), true);
  final fu = p0 * u + q0;
  return numI(
    r,
    _t2,
    'known_f',
    '함수 ${q.show('px+q')}의 그래프가 x=${nS(q.c)}에서 만나고 f가 일대일함수이다. f(${nS(t)})=${nS(w)}일 때, f(${nS(u)})의 값은?',
    fu,
    [fu + 1, fu - 1, w, -fu, q.qc, fu + p0],
    '만나는 점과 f(${nS(t)})의 값으로 직선의 식을 구해. 기울기의 부호는 이차 조각의 방향과 같아야 해.',
    'p=${nS(p0)}, q=${nS(q0)}이야. 방향이 다른 직선은 일대일이 되지 않아서 버려. f(${nS(u)})=${nS(fu)}이야.',
  );
}

GenItem? _t2DirM(Random r) {
  final q = _ql(r);
  final l1 = rI(r, 3, 6), l2 = rI(r, 3, 6);
  var cnt = 0;
  for (var m = -l1; m <= l2; m++) {
    if (m == 0) continue;
    final b = q.qc - m * q.c;
    if (qsegsInjective([q.line(m, b), q.quad])) cnt++;
  }
  _chk.ok(cnt == (q.dir > 0 ? l2 : l1), true);
  return numI(
    r,
    _t2,
    'dir_m',
    '함수 ${q.show('mx+b')}의 그래프가 x=${nS(q.c)}에서 만나고 f가 일대일함수가 되도록 하는 정수 m의 개수는? (단, ${nS(-l1)}≤m≤$l2)',
    cnt,
    [l1, l2, l1 + l2, cnt + 1, cnt - 1],
    '만나는 조건은 b로 맞출 수 있어. 일대일이 되려면 이차 조각과 직선의 방향이 같아야 해.',
    '이차 조각이 ${q.dir > 0 ? '늘어나는' : '줄어드는'} 쪽이니까 m은 ${q.dir > 0 ? '양수' : '음수'}여야 해. 주어진 범위에서 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 3. 이어지지 않는 경우의 범위 구하기 ─────────

({List<int> set, _QL q, int t, bool upper})? _djCore(Random r) {
  final q = _ql(r, vertexAtC: true);
  final set = [
    for (var a = -60; a <= 60; a++)
      if (qsegsInjective([q.line(q.m, a), q.quad])) a,
  ];
  if (set.isEmpty) return null;
  final upper = set.first == -60;
  final t = upper ? set.last : set.first;
  _chk.ok(upper == (q.quadRight == (q.dir > 0)), true);
  if (t.abs() > 40 || (!upper && set.last != 60)) return null;
  return (set: set, q: q, t: t, upper: upper);
}

GenItem? _t3RangeText(Random r) {
  final k = _djCore(r);
  if (k == null) return null;
  final t = k.t, up = k.upper;
  final good = up ? 'a≤${nS(t)}' : 'a≥${nS(t)}';
  final wrongs = up
      ? ['a<${nS(t)}', 'a≥${nS(t)}', 'a≤${nS(t + 2)}', 'a≤${nS(-t == t ? t - 3 : -t)}']
      : ['a>${nS(t)}', 'a≤${nS(t)}', 'a≥${nS(t - 2)}', 'a≥${nS(-t == t ? t + 3 : -t)}'];
  return txtI(
    r,
    _t3,
    'range_text',
    '함수 ${k.q.show('${tS(k.q.m, 'x')}+a')}가 일대일함수가 되기 위한 a의 범위는?',
    good,
    wrongs,
    '꼭짓점에서 시작하는 이차 조각의 y값의 범위와 직선 조각의 y값의 범위가 겹치지 않게 해.',
    '경계 x=${nS(k.q.c)}에서 직선의 값 ${nS(k.q.m * k.q.c)}+a와 꼭짓점의 y값 ${nS(k.q.qc)}를 비교하면 $good이야. 직선 쪽이 열려 있거나 한쪽이 포함되지 않아서 등호가 들어가.',
  );
}

GenItem? _t3MaxInt(Random r) {
  final k = _djCore(r);
  if (k == null) return null;
  return numI(
    r,
    _t3,
    'max_int',
    '함수 ${k.q.show('${tS(k.q.m, 'x')}+a')}가 일대일함수가 되도록 하는 정수 a의 ${k.upper ? '최댓값' : '최솟값'}을 구하시오.',
    k.t,
    [k.t + 1, k.t - 1, -k.t, k.q.qc, k.q.k[2]],
    '이차 조각의 꼭짓점의 y값과 직선 조각의 경계 y값을 비교해.',
    'a ${k.upper ? '≤' : '≥'} ${nS(k.t)}이야. 열려 있는 쪽 때문에 등호가 들어가서 ${k.upper ? '최댓값' : '최솟값'}은 ${nS(k.t)}이야.',
  );
}

(String, bool)? _mixPair(Random r, bool want) {
  for (var t = 0; t < 60; t++) {
    final c = rI(r, -2, 3);
    final quadRight = r.nextBool();
    final a = pk(r, [1, 1, -1]);
    final h = c + rI(r, -1, 1);
    final k = quadHV(a, h, rI(r, -5, 5));
    final m = zI(r, -3, 3), q = rI(r, -8, 8);
    final li = r.nextBool();
    final QSeg left, right;
    if (quadRight) {
      left = QSeg(0, m, q, -inf, false, c.toDouble(), li);
      right = _qq(k, c.toDouble(), !li, inf, false);
    } else {
      left = _qq(k, -inf, false, c.toDouble(), li);
      right = QSeg(0, m, q, c.toDouble(), !li, inf, false);
    }
    if (qsegsInjective([left, right]) == want) return ('${left.text()}, ${right.text()}', want);
  }
  return null;
}

GenItem? _t3ViewPairs(Random r) {
  final want = [r.nextBool(), r.nextBool(), r.nextBool()];
  if (!want.any((w) => w)) want[r.nextInt(3)] = true;
  final items = [for (final w in want) _mixPair(r, w)];
  if (items.any((e) => e == null)) return null;
  final idx = [for (var i = 0; i < 3; i++) if (want[i]) i];
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t3,
    'view_pairs',
    '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은? (정의역은 실수 전체)\n${[for (var i = 0; i < 3; i++) '${names[i]}. ${items[i]!.$1}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '조각마다 방향을 보고, 경계에서 y값의 범위가 겹치는지 따져.',
    '방향이 같고 y값의 범위가 겹치지 않는 것만 일대일함수야. 답은 $correct이야.',
  );
}

GenItem? _t3SlopeSum(Random r) {
  final q = _ql(r, vertexAtC: true);
  if (q.c <= 0 && q.quadRight) return null;
  if (q.c >= 0 && !q.quadRight) return null;
  final m0 = rI(r, 1, 5), icpt = rI(r, -9, 6);
  final set = [
    for (var a = -40; a <= 40; a++)
      if (qsegsInjective([q.line(a - m0, icpt), q.quad])) a,
  ];
  if (set.length < 2 || set.length > 8 || set.first <= -40 || set.last >= 40) return null;
  final sum = set.fold<int>(0, (x, y) => x + y);
  return numI(
    r,
    _t3,
    'slope_sum',
    '함수 ${q.show('(a${sS(-m0)})x${icpt == 0 ? '' : sS(icpt)}')}가 일대일함수가 되도록 하는 모든 정수 a의 값의 합을 구하시오.',
    sum,
    [sum + 1, sum - 1, set.last, set.length, sum + set.first],
    '직선의 기울기가 이차 조각의 방향과 같아야 하고, 경계에서 y값도 겹치지 않아야 해.',
    '기울기 조건과 경계 조건을 합치면 정수 a는 ${set.join(', ')}이야. 합은 ${nS(sum)}이야.',
  );
}

GenItem? _t3CountRange(Random r) {
  final k = _djCore(r);
  if (k == null) return null;
  final lo = (k.upper ? k.t : k.t) + (k.upper ? -rI(r, 3, 8) : -rI(r, 2, 6));
  final hi = lo + rI(r, 8, 14);
  final cnt = k.set.where((a) => a >= lo && a <= hi).length;
  if (cnt == 0) return null;
  return numI(
    r,
    _t3,
    'count_range',
    '함수 ${k.q.show('${tS(k.q.m, 'x')}+a')}가 일대일함수가 되도록 하는 정수 a의 개수는? (단, ${nS(lo)}≤a≤${nS(hi)})',
    cnt,
    [cnt + 1, cnt - 1, hi - lo + 1, cnt + 2, cnt - 2],
    '경계 조건으로 a의 범위를 먼저 구한 다음 주어진 범위 안의 정수를 세.',
    'a의 범위와 주어진 범위가 겹치는 정수는 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 4. 축의 한쪽만 남겨 일대일 만들기 ─────────

GenItem? _t4PickDom(Random r) {
  final a = pk(r, [1, 1, -1, 2]);
  final h = rI(r, -3, 4), v = rI(r, -5, 5);
  final k = quadHV(a, h, v);
  final right = r.nextBool();
  String dom(double lo, bool li, double hi, bool hi_) => domSet(lo, li, hi, hi_);
  final cand = right
      ? [
          (dom(h.toDouble(), true, inf, false), _qq(k, h.toDouble(), true, inf, false)),
          ('실수 전체', _qq(k, -inf, false, inf, false)),
          (dom(h - 1.0, true, h + 1.0, true), _qq(k, h - 1.0, true, h + 1.0, true)),
          (dom(-inf, false, h + 1.0, true), _qq(k, -inf, false, h + 1.0, true)),
          (dom(h - 1.0, true, inf, false), _qq(k, h - 1.0, true, inf, false)),
        ]
      : [
          (dom(-inf, false, h.toDouble(), true), _qq(k, -inf, false, h.toDouble(), true)),
          ('실수 전체', _qq(k, -inf, false, inf, false)),
          (dom(h - 2.0, true, h + 2.0, true), _qq(k, h - 2.0, true, h + 2.0, true)),
          (dom(h - 1.0, true, inf, false), _qq(k, h - 1.0, true, inf, false)),
          (dom(-inf, false, h + 1.0, true), _qq(k, -inf, false, h + 1.0, true)),
        ];
  final ok = [for (final c in cand) qsegsInjective([c.$2])];
  _chk.ok(ok.where((x) => x).length == 1 && ok.first, true);
  return txtI(
    r,
    _t4,
    'pick_dom',
    '함수 f(x)=${_qs(k)}의 정의역을 제한하여 일대일함수로 만들려고 한다. 정의역으로 알맞은 것은?',
    cand.first.$1,
    [for (final c in cand.skip(1)) c.$1],
    '축을 기준으로 한쪽 반직선만 남기면 일대일이야.',
    '축은 x=${nS(h)}이야. 축의 ${right ? '오른쪽' : '왼쪽'}만 잡은 ${cand.first.$1}에서 일대일이야.',
  );
}

GenItem? _t4RayRange(Random r) {
  final a = pk(r, [1, 2, -1]);
  final h = rI(r, -3, 4), v = rI(r, -5, 5), t = rI(r, 0, 3);
  final right = r.nextBool();
  final k = quadHV(a, h, v);
  final w = a * t * t + v;
  final m0 = right ? h + t : h - t;
  final found = [
    for (var m = -40; m <= 40; m++)
      if (qsegsInjective([right ? _qq(k, m.toDouble(), true, inf, false) : _qq(k, -inf, false, m.toDouble(), true)]) &&
          k[0] * m * m + k[1] * m + k[2] == w)
        m,
  ];
  _chk.ok(found.length == 1 && found.first == m0, true);
  return numI(
    r,
    _t4,
    'ray_range',
    '함수 f(x)=${_qs(k)}의 정의역이 {x|x${right ? '≥' : '≤'}m}이고 f가 일대일함수이며 치역이 {y|y${a > 0 ? '≥' : '≤'}${nS(w)}}일 때, m의 값은?',
    m0,
    [-m0, h, 2 * h - m0, m0 + 1, m0 - 1],
    '일대일이 되려면 축의 한쪽이야. 반직선의 끝점에서 y값이 치역의 끝값이 돼.',
    'f(m)=${nS(w)}이고 m은 축 x=${nS(h)}의 ${right ? '오른쪽' : '왼쪽'}에 있어야 하니까 m=${nS(m0)}이야.',
  );
}

GenItem? _t4ImageVal(Random r) {
  final a = pk(r, [1, 2, -1, -2]);
  final h = rI(r, -3, 3), v = rI(r, -5, 5);
  final p = h + rI(r, 0, 2), q = p + rI(r, 1, 3);
  final k = quadHV(a, h, v);
  final seg = _qq(k, p.toDouble(), true, q.toDouble(), true);
  final im = seg.image;
  if (im == null) return null;
  final lo = im.$1.round(), hi = im.$3.round();
  final ask = r.nextInt(3);
  final what = ['치역의 최댓값', '치역의 최솟값', '치역의 모든 정수의 개수'][ask];
  final ans = [hi, lo, hi - lo + 1][ask];
  return numI(
    r,
    _t4,
    'image_val',
    '함수 f(x)=${_qs(k)}의 정의역이 {x|${nS(p)}≤x≤${nS(q)}}일 때, 일대일함수이다. $what은?',
    ans,
    [hi, lo, hi - lo + 1, ans + 1, ans - 1, -ans].where((x) => x != ans).toList(),
    '구간이 축의 한쪽에 있으니까 한쪽 끝에서 최솟값, 다른 끝에서 최댓값이야.',
    'f(${nS(p)})=${nS(a * p * p + k[1] * p + k[2])}, f(${nS(q)})=${nS(a * q * q + k[1] * q + k[2])}이야. $what은 ${nS(ans)}이야.',
    min: ask == 2 ? 1 : null,
  );
}

GenItem? _t4RayInt(Random r) {
  final a = pk(r, [1, 1, -1]);
  final b = pk(r, [-5, -3, -1, 1, 3, 5, -7, 7]) * a;
  final k = [a, b, rI(r, -4, 4)];
  final right = r.nextBool();
  final set = [
    for (var m = -40; m <= 40; m++)
      if (qsegsInjective([right ? _qq(k, m.toDouble(), true, inf, false) : _qq(k, -inf, false, m.toDouble(), true)])) m,
  ];
  final ans = right ? set.first : set.last;
  final h = -b / (2.0 * a);
  _chk.ok(right ? ans == h.ceil() : ans == h.floor(), true);
  return numI(
    r,
    _t4,
    'ray_int',
    '함수 f(x)=${_qs(k)}의 정의역이 {x|x${right ? '≥' : '≤'}m}일 때, f가 일대일함수가 되도록 하는 정수 m의 ${right ? '최솟값' : '최댓값'}은?',
    ans,
    [ans + 1, ans - 1, -ans, h.round(), (h + (right ? -1 : 1)).round()],
    '축이 정수가 아니라서 축의 한쪽에 들어가는 가장 가까운 정수를 찾아야 해.',
    '축은 x=${(h == h.roundToDouble()) ? nS(h.round()) : '${nS((-b))}/${2 * a}'}이야. 정수 m의 ${right ? '최솟값' : '최댓값'}은 ${nS(ans)}이야.',
  );
}

// ───────── 유형 5. 조각이 만나지 않아도 일대일인 경우 ─────────

({List<QSeg> segs, String text, bool oto})? _gapPair(Random r, bool? want) {
  for (var t = 0; t < 80; t++) {
    final c1 = rI(r, -3, 2), c2 = c1 + rI(r, 1, 3);
    final a1 = pk(r, [0, 0, 1, -1]), a2 = pk(r, [0, 0, 1, -1]);
    final k1 = a1 == 0 ? [0, zI(r, -3, 3), rI(r, -6, 6)] : quadHV(a1, c1 + rI(r, 0, 2), rI(r, -5, 5));
    final k2 = a2 == 0 ? [0, zI(r, -3, 3), rI(r, -6, 6)] : quadHV(a2, c2 - rI(r, 0, 2), rI(r, -5, 5));
    final s1 = _qq(k1, -inf, false, c1.toDouble(), true), s2 = _qq(k2, c2.toDouble(), true, inf, false);
    final oto = qsegsInjective([s1, s2]);
    if (want != null && oto != want) continue;
    return (segs: [s1, s2], text: 'f(x)=${_qs(k1)} (x≤${nS(c1)}), f(x)=${_qs(k2)} (x≥${nS(c2)})', oto: oto);
  }
  return null;
}

GenItem? _t5Judge(Random r) {
  final g = _gapPair(r, null);
  if (g == null) return null;
  const ok = '일대일함수이다. 치역이 겹치지 않는다';
  const bad = '일대일함수가 아니다. 치역이 겹친다';
  _chk.ok(g.oto, qsegsInjective(g.segs));
  return txtI(
    r,
    _t5,
    'judge_gap',
    '정의역이 두 구간으로 나뉜 대응 ${g.text}에 대한 설명으로 옳은 것은?',
    g.oto ? ok : bad,
    [
      g.oto ? bad : ok,
      '일대일함수가 아니다. 정의역이 이어져 있지 않다',
      '함수가 아니다. 정의역에 구멍이 있다',
      '항상 일대일대응이다',
    ],
    '그래프가 이어지지 않아도 y값이 겹치지 않으면 일대일일 수 있어. 두 조각의 y값의 범위를 비교해.',
    g.oto ? '두 조각의 y값의 범위가 겹치지 않아서 일대일함수야.' : '두 조각의 y값의 범위가 겹쳐서 서로 다른 x가 같은 y로 가니까 일대일함수가 아니야.',
  );
}

GenItem? _t5ViewGap(Random r) {
  final want = [r.nextBool(), r.nextBool(), r.nextBool()];
  if (!want.any((w) => w)) want[r.nextInt(3)] = true;
  final items = [for (final w in want) _gapPair(r, w)];
  if (items.any((e) => e == null)) return null;
  final idx = [for (var i = 0; i < 3; i++) if (want[i]) i];
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t5,
    'view_gap',
    '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${names[i]}. ${items[i]!.text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '정의역이 떨어져 있어도 괜찮아. 조각마다 방향과 y값의 범위를 확인해.',
    '두 조각이 모두 일대일이고 y값의 범위가 겹치지 않는 것만 일대일함수야. 답은 $correct이야.',
  );
}

({List<int> set, String stem, int t, bool upper, String lead})? _gapA(Random r) {
  final c1 = rI(r, -3, 2), c2 = c1 + rI(r, 1, 3);
  final s = r.nextBool() ? 1 : -1;
  final m1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3), q2 = rI(r, -8, 8);
  final set = [
    for (var a = -60; a <= 60; a++)
      if (qsegsInjective([
        QSeg(0, m1, a, -inf, false, c1.toDouble(), true),
        QSeg(0, p2, q2, c2.toDouble(), true, inf, false),
      ]))
        a,
  ];
  if (set.isEmpty) return null;
  final upper = set.first == -60;
  final t = upper ? set.last : set.first;
  if (t.abs() > 40) return null;
  _chk.ok(upper == (s > 0), true);
  return (
    set: set,
    stem: 'f(x)=${tS(m1, 'x')}+a (x≤${nS(c1)}), f(x)=${linS(p2, q2)} (x≥${nS(c2)})',
    t: t,
    upper: upper,
    lead: '${nS(m1 * c1)}+a ${upper ? '<' : '>'} ${nS(p2 * c2 + q2)}',
  );
}

GenItem? _t5GapA(Random r) {
  final g = _gapA(r);
  if (g == null) return null;
  return numI(
    r,
    _t5,
    'gap_a',
    '함수 ${g.stem}가 일대일함수가 되도록 하는 정수 a의 ${g.upper ? '최댓값' : '최솟값'}은?',
    g.t,
    [g.t + 1, g.t - 1, -g.t, g.t + 2, g.t - 2],
    '두 구간이 떨어져 있어도 y값의 범위가 겹치지 않아야 해. 양쪽 끝이 모두 포함되니까 등호는 안 들어가.',
    '${g.lead}에서 a ${g.upper ? '<' : '>'} ... 이고 정수 a의 ${g.upper ? '최댓값' : '최솟값'}은 ${nS(g.t)}이야.',
  );
}

GenItem? _t5GapCount(Random r) {
  final g = _gapA(r);
  if (g == null) return null;
  final lo = g.t - rI(r, 3, 8), hi = lo + rI(r, 8, 14);
  final cnt = g.set.where((a) => a >= lo && a <= hi).length;
  if (cnt == 0) return null;
  return numI(
    r,
    _t5,
    'gap_count',
    '함수 ${g.stem}가 일대일함수가 되도록 하는 정수 a의 개수는? (단, ${nS(lo)}≤a≤${nS(hi)})',
    cnt,
    [cnt + 1, cnt - 1, hi - lo + 1, cnt + 2, cnt - 2],
    '두 조각의 y값의 범위가 겹치지 않는 a의 범위를 구한 다음 정수를 세.',
    '${g.lead}에서 구한 범위와 주어진 범위가 겹치는 정수는 $cnt개야.',
    min: 1,
  );
}

GenItem? _t5GapQuad(Random r) {
  final c1 = rI(r, -3, 2), c2 = c1 + rI(r, 1, 3);
  final a = pk(r, [1, 1, 2, -1]);
  final h = c2 - rI(r, 0, 2), v = rI(r, -5, 5);
  final k = quadHV(a, h, v);
  final inc = a > 0;
  final m1 = (inc ? 1 : -1) * rI(r, 1, 3);
  final set = [
    for (var x = -60; x <= 60; x++)
      if (qsegsInjective([QSeg(0, m1, x, -inf, false, c1.toDouble(), true), _qq(k, c2.toDouble(), true, inf, false)])) x,
  ];
  if (set.isEmpty) return null;
  final upper = set.first == -60;
  final t = upper ? set.last : set.first;
  if (t.abs() > 40) return null;
  _chk.ok(upper == inc, true);
  return numI(
    r,
    _t5,
    'gap_quad',
    '함수 f(x)=${tS(m1, 'x')}+a (x≤${nS(c1)}), f(x)=${_qs(k)} (x≥${nS(c2)})가 일대일함수가 되도록 하는 정수 a의 ${upper ? '최댓값' : '최솟값'}은?',
    t,
    [t + 1, t - 1, -t, v, t + 2],
    '이차 조각이 축의 한쪽에 있는지 확인하고, 직선 조각의 y값의 범위와 겹치지 않게 해.',
    '이차 조각의 y값의 범위와 직선 조각의 y값의 범위가 겹치지 않을 a를 구하면 ${upper ? '최댓값' : '최솟값'}은 ${nS(t)}이야.',
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, '함수 f(x)=x²−6x의 정의역이 {x|x≥a}일 때, f가 일대일함수가 되도록 하는 a의 최솟값은?', '3', ['6', '−3', '0', '9'], '축을 기준으로 한쪽 반직선에서만 일대일이야.', 'f(x)=(x−3)²−9라서 축은 x=3이야. 정의역이 x≥a이니까 a≥3이어야 해. 최솟값은 3이야.'),
  _fx(_t1, '함수 f(x)=x²−4x+1의 정의역이 {x|k≤x≤k+3}일 때, f가 일대일함수가 되도록 하는 k의 범위는?', 'k≤−1 또는 k≥2', ['−1<k<2', 'k<−1 또는 k>2', 'k≤2 또는 k≥5', 'k≤−1 또는 k≥5'], '정의역 안에 축이 들어오면 안 돼.', '축은 x=2야. 구간이 왼쪽에 있으려면 k+3≤2에서 k≤−1이고 오른쪽에 있으려면 k≥2야.'),
  _fx(_t1, '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=x²−4x+1, 정의역 {x|2≤x≤6}\nㄴ. g(x)=−x²+2x, 정의역 {x|0≤x≤3}\nㄷ. h(x)=x²−6x+4, 정의역 {x|3<x<8}', 'ㄱ, ㄷ', ['ㄱ', 'ㄴ, ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ'], '축의 위치와 정의역을 비교해.', 'ㄱ은 축 x=2가 정의역의 왼쪽 끝이라 일대일이야. ㄴ은 축 x=1이 안쪽이라서 g(0)=g(2)=0이야. ㄷ은 축 x=3이 정의역의 왼쪽이라 일대일이야.'),
  _fx(_t1, '함수 f(x)=x²−ax의 정의역이 {x|a−4≤x≤a}일 때, f가 일대일함수가 되도록 하는 정수 a의 개수를 구하시오. (단, −5≤a≤12)', '11', ['6', '5', '10', '12'], '축이 a/2야. 구간이 축의 한쪽에 놓여야 해.', 'a−4≥a/2에서 a≥8이고, a≤a/2에서 a≤0이야. 정수는 −5~0의 6개와 8~12의 5개라서 11개야.'),
  _fx(_t2, '함수 f(x)=x+k (x<2), f(x)=x²−4x+3 (x≥2)의 그래프가 x=2에서 만나고 f가 일대일함수일 때, 상수 k의 값은?', '−3', ['3', '−1', '1', '5'], '만나는 점에서 두 식의 값이 같아야 해.', 'x=2에서 이차 조각의 값은 4−8+3=−1이야. 직선 조각의 값은 2+k이야. 2+k=−1에서 k=−3이야. 이차 조각이 늘어나는 쪽이고 기울기 1도 양수라서 방향이 같아.'),
  _fx(_t2, '함수 f(x)=ax+b (x<1), f(x)=x²−2x (x≥1)의 그래프가 x=1에서 만나고 f가 일대일함수이다. f(−1)=−5일 때, ab의 값은?', '−6', ['6', '−3', '2', '−2'], '직선이 지나는 두 점으로 a, b를 구해.', 'x=1에서 이차 조각의 값은 −1이라서 a+b=−1이야. f(−1)=−a+b=−5와 연립하면 a=2, b=−3이야. 이차 조각이 늘어나는 쪽이고 a=2가 양수라서 방향이 같아. ab=−6이야.'),
  _fx(_t2, '함수 f(x)=−x²+4x (x≤2), f(x)=px+q (x>2)의 그래프가 x=2에서 만나고 f가 일대일함수이다. f(3)=6일 때, f(5)의 값은?', '10', ['−26', '6', '4', '14'], '만나는 점과 f(3)으로 직선을 구하고 방향을 확인해.', 'x=2에서 이차 조각의 값은 4라서 2p+q=4야. f(3)=3p+q=6에서 p=2, q=0이야. 왼쪽이 늘어나는 쪽이라서 p>0이 맞아. f(5)=10이야.'),
  _fx(_t2, '함수 f(x)=3x+b (x<2), f(x)=x²−2ax+6 (x≥2)의 그래프가 x=2에서 만나고 f가 일대일함수가 되도록 하는 정수 a (−3≤a≤5)에 대하여, b의 값을 모두 더하시오.', '36', ['16', '12', '32', '40'], '축 x=a가 정의역 x≥2 안쪽에 들어오면 안 돼.', '축이 2 이하여야 하니까 a≤2야. 만나는 조건은 6+b=10−4a이니까 b=4−4a야. a=−3~2에서 b=16, 12, 8, 4, 0, −4이고 합은 36이야.'),
  _fx(_t3, '함수 f(x)=x+a (x<2), f(x)=x²−4x (x≥2)가 일대일함수가 되기 위한 a의 범위는?', 'a≤−6', ['a<−6', 'a≥−6', 'a≤−2', 'a≤−4'], '이차 조각의 꼭짓점 y값과 직선 조각의 경계 y값을 비교해.', '이차 조각은 축 x=2이고 꼭짓점의 y값은 −4야. 직선은 x=2에서 2+a야. 2+a≤−4에서 a≤−6이야. 직선 조각이 x=2를 포함하지 않아서 등호가 들어가.'),
  _fx(_t3, '함수 f(x)=x²−6x+4 (x≤3), f(x)=−2x+a (x>3)가 일대일함수가 되도록 하는 정수 a의 최댓값을 구하시오.', '1', ['0', '2', '−1', '−5'], '줄어드는 쪽이니까 왼쪽 경계 y값이 오른쪽 경계 y값보다 크거나 같아야 해.', '꼭짓점의 y값은 f(3)=−5야. 직선은 x=3에서 −6+a야. −5≥−6+a에서 a≤1이야. 최댓값은 1이야.'),
  _fx(_t3, '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=3x−6 (x<1), f(x)=x²−2x (x≥1)\nㄴ. f(x)=x²−4x (x≤2), f(x)=−x (x>2)\nㄷ. f(x)=−x²+4x (x≤2), f(x)=x+2 (x>2)', 'ㄱ, ㄷ', ['ㄱ', 'ㄴ, ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ'], '조각마다 방향을 보고 경계에서 y값의 범위를 비교해.', 'ㄱ은 직선이 x=1에서 −3, 이차 조각이 꼭짓점 y값 −1에서 시작해서 겹치지 않아. ㄴ은 −4≤y<−2에서 겹쳐. ㄷ은 y≤4와 y>4라서 겹치지 않아.'),
  _fx(_t3, '함수 f(x)=(a−3)x−6 (x<1), f(x)=x²−2x (x≥1)이 일대일함수가 되도록 하는 모든 정수 a의 값의 합을 구하시오.', '30', ['25', '26', '35', '10'], '이차 조각이 늘어나는 쪽이니까 직선의 기울기도 양수여야 해.', 'a−3>0에서 a>3이야. 꼭짓점의 y값 −1과 직선의 경계 값 a−9를 비교하면 a−9≤−1에서 a≤8이야. 정수 4~8의 합은 30이야.'),
  _fx(_t4, '함수 f(x)=(x−1)²+2의 정의역을 제한하여 일대일함수로 만들려고 한다. 정의역으로 알맞은 것은?', '{x|x≥1}', ['실수 전체', '{x|0≤x≤2}', '{x|x≤2}', '공집합'], '축을 기준으로 한쪽 반직선만 남기면 일대일이야.', '축 x=1의 오른쪽(또는 왼쪽)만 잡으면 일대일이야.'),
  _fx(_t5, 'x≤0에서 f(x)=x−1, x≥2에서 f(x)=x+1인 함수는 일대일함수가 될 수 있다. 옳은 것을 고르시오.', '옳다. 치역이 겹치지 않으면 된다', ['그르다. 반드시 이어져야 한다', '그르다. 정의역에 구멍이 있으면 함수가 아니다', '옳다. 항상 일대일대응이다', '그르다. 이차가 없어서'], '그래프가 이어져 있는지가 아니라 y값이 겹치는지를 봐.', '왼쪽 조각의 y값은 −1 이하이고 오른쪽은 3 이상이라서 겹치지 않아.'),
];

AdvUnit buildUnit242() => AdvUnit(
  levelId: 'H-FN-24-2',
  title: '일대일함수와 이차함수의 관계 [심화]',
  groupLabel: '일대일함수와 이차함수 심화',
  tail: '이차 조각은 축의 한쪽에서만 일대일이고, 조각끼리는 y값의 범위가 겹치지 않아야 해.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '정의역을 제한해서 일대일함수 만들기', {
      'interval_k': _t1IntervalK,
      'view_dom': _t1ViewDom,
      'count_k': _t1CountK,
      'ray_min': _t1RayMin,
    }),
    AdvTypeDef(_t2, '이차함수와 직선이 만나는 일대일함수의 상수 구하기', {
      'meet_k': _t2MeetK,
      'two_unknown': _t2TwoUnknown,
      'quad_unknown': _t2QuadUnknown,
      'known_f': _t2KnownF,
      'dir_m': _t2DirM,
    }),
    AdvTypeDef(_t3, '이어지지 않는 경우의 범위 구하기', {
      'range_text': _t3RangeText,
      'max_int': _t3MaxInt,
      'view_pairs': _t3ViewPairs,
      'slope_sum': _t3SlopeSum,
      'count_range': _t3CountRange,
    }),
    AdvTypeDef(_t4, '축의 한쪽만 남겨 일대일 만들기', {
      'pick_dom': _t4PickDom,
      'ray_range': _t4RayRange,
      'image_val': _t4ImageVal,
      'ray_int': _t4RayInt,
    }),
    AdvTypeDef(_t5, '조각이 만나지 않아도 일대일인 경우', {
      'judge_gap': _t5Judge,
      'view_gap': _t5ViewGap,
      'gap_a': _t5GapA,
      'gap_count': _t5GapCount,
      'gap_quad': _t5GapQuad,
    }),
  ],
);