import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-24-1 일대일함수와 일차함수의 관계 [심화]
const _t1 = 'adv_oto_boundary';
const _t2 = 'adv_oto_coeff_range';
const _t3 = 'adv_oto_abs_finite';
const _t4 = 'adv_oto_finite_count';
const _t5 = 'adv_oto_eq_break';
const _r = '(정의역은 실수 전체)';

final GenCheck _chk = GenCheck();

// ───────── 유형 1. 일대일함수 판정 ─────────

GenItem? _t1PickSecond(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = rI(r, -3, 4);
  final li = r.nextBool();
  final p1 = s * rI(r, 1, 3), q1 = rI(r, -6, 6);
  final v1 = p1 * c + q1;
  final first = Seg(p1, q1, -inf, false, c.toDouble(), li);
  Seg second(int p, int v) => Seg(p, v - p * c, c.toDouble(), !li, inf, false);
  final good = second(s * rI(r, 1, 3), v1 + s * rI(r, 0, 3));
  final bads = [
    second(-s * rI(r, 1, 3), rI(r, -6, 6)),
    second(-s * rI(r, 1, 3), rI(r, -6, 6)),
    second(0, rI(r, -6, 6)),
    second(s * rI(r, 1, 3), v1 - s * rI(r, 1, 3)),
  ];
  _chk.ok(segsInjective([first, good]) && bads.every((b) => !segsInjective([first, b])), true);
  return txtI(
    r,
    _t1,
    'pick_second',
    'y=${linS(p1, q1)} (${first.cond})에 이어서 정의역이 실수 전체인 일대일함수가 되도록 나머지 구간의 식을 정할 때, 알맞은 것은?',
    good.text(),
    [for (final b in bads) b.text()],
    '기울기의 부호가 같아야 하고, 경계에서 두 조각의 y값이 겹치지 않아야 해.',
    '경계 x=${nS(c)}에서 왼쪽 y값 ${nS(v1)}과 오른쪽 식의 값을 비교해서 치역이 겹치지 않는 것을 골라. 이 식이 일대일함수가 돼.',
  );
}

Pr? _pr(Random r) => Pr.make(r, pk(r, ['oto', 'oto', 'over', 'sign_diff', 'flat', 'notfn']));

GenItem? _t1ViewOto(Random r) {
  final items = [for (var i = 0; i < 3; i++) _pr(r)];
  if (items.any((e) => e == null)) return null;
  final ps = items.cast<Pr>();
  for (final k in ps) {
    _chk.ok(k.oto, k.brute);
  }
  final idx = [for (var i = 0; i < 3; i++) if (ps[i].brute) i];
  if (idx.isEmpty) return null;
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t1,
    'view_oto',
    '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은? $_r\n${[for (var i = 0; i < 3; i++) '${names[i]}. ${ps[i].text}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '먼저 함수인지 보고, 기울기의 부호와 경계의 y값을 비교해.',
    '일대일함수인 것은 $correct이야. 경계에서 y값이 둘이면 함수가 아니고, 기울기 부호가 다르거나 y값이 겹치면 일대일이 아니야.',
  );
}

GenItem? _t1CountOto(Random r) {
  final items = [for (var i = 0; i < 4; i++) _pr(r)];
  if (items.any((e) => e == null)) return null;
  final ps = items.cast<Pr>();
  var cnt = 0;
  for (final k in ps) {
    _chk.ok(k.oto, k.brute);
    if (k.brute) cnt++;
  }
  const names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
  return numI(
    r,
    _t1,
    'count_oto',
    '〈보기〉의 대응 중 일대일함수인 것의 개수는? $_r\n${[for (var i = 0; i < 4; i++) '${names[i]}. ${ps[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '대응마다 함수인지, 기울기의 부호가 같은지, 경계에서 y값이 겹치지 않는지 차례로 확인해.',
    '조건을 모두 만족하는 대응을 세면 $cnt개야.',
    min: 0,
  );
}

Seg? _finSeg(Random r, bool want, List<Seg> out) {
  for (var t = 0; t < 60; t++) {
    final c = rI(r, 0, 3);
    final l = c - rI(r, 1, 3), h = c + rI(r, 1, 3);
    final s = r.nextBool() ? 1 : -1;
    final p1 = s * rI(r, 1, 3), p2 = (want ? s : (r.nextBool() ? -s : s)) * rI(r, 1, 3);
    final q1 = rI(r, -4, 6), q2 = rI(r, -6, 12);
    final a = Seg(p1, q1, l.toDouble(), true, c.toDouble(), true);
    final b = Seg(p2, q2, c.toDouble(), false, h.toDouble(), true);
    if (segsInjective([a, b]) == want) {
      out
        ..clear()
        ..addAll([a, b]);
      return a;
    }
  }
  return null;
}

GenItem? _t1ViewFinite(Random r) {
  final segs = <List<Seg>>[];
  final want = [r.nextBool(), r.nextBool(), r.nextBool()];
  if (!want.any((w) => w)) want[r.nextInt(3)] = true;
  for (var i = 0; i < 3; i++) {
    final out = <Seg>[];
    if (_finSeg(r, want[i], out) == null) return null;
    segs.add(List.of(out));
  }
  final idx = [for (var i = 0; i < 3; i++) if (segsInjective(segs[i])) i];
  _chk.ok(idx.length == want.where((w) => w).length, true);
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t1,
    'view_finite',
    '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${names[i]}. ${segs[i][0].text()}, ${segs[i][1].text()}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '조각마다 y값의 범위를 구해서 서로 겹치는지 봐. 경계의 등호도 확인해.',
    '두 조각의 y값의 범위가 겹치지 않는 것만 일대일함수야. 답은 $correct이야.',
  );
}

// ───────── 유형 2. 계수·상수 범위 구하기 ─────────

({List<int> set, int c, int p1, int p2, int q2, bool inc, bool li})? _rangeCore(Random r) {
  final inc = r.nextBool();
  final s = inc ? 1 : -1;
  final p1 = s * rI(r, 1, 5), p2 = s * rI(r, 1, 5);
  final c = rI(r, -2, 4);
  final q2 = rI(r, -8, 8);
  final li = r.nextBool();
  final set = [
    for (var a = -60; a <= 60; a++)
      if (segsInjective([
        Seg(p1, a, -inf, false, c.toDouble(), li),
        Seg(p2, q2, c.toDouble(), !li, inf, false),
      ]))
        a,
  ];
  final t = q2 + (p2 - p1) * c;
  final ok = inc ? (set.isNotEmpty && set.last == t && set.first == -60) : (set.isNotEmpty && set.first == t && set.last == 60);
  _chk.ok(ok, true);
  if (t.abs() > 40) return null;
  return (set: set, c: c, p1: p1, p2: p2, q2: q2, inc: inc, li: li);
}

String _rangeStem(int p1, int c, int p2, int q2, bool li) =>
    'y=${tS(p1, 'x')}+a (x${li ? '≤' : '<'}${nS(c)}), y=${linS(p2, q2)} (x${li ? '>' : '≥'}${nS(c)})';

GenItem? _t2RangeA(Random r) {
  final k = _rangeCore(r);
  if (k == null) return null;
  final t = k.inc ? k.set.last : k.set.first;
  return numI(
    r,
    _t2,
    'range_a',
    '${_rangeStem(k.p1, k.c, k.p2, k.q2, k.li)}가 일대일함수가 되도록 하는 정수 a의 ${k.inc ? '최댓값' : '최솟값'}은? $_r',
    t,
    [t + 1, t - 1, k.q2, k.p2 * k.c + k.q2, -t],
    '기울기가 ${k.inc ? '양수' : '음수'}라서 ${k.inc ? '늘어나는' : '줄어드는'} 쪽이야. 경계에서 왼쪽 y값과 오른쪽 y값의 크기를 비교해.',
    '경계 x=${nS(k.c)}에서 ${nS(k.p1 * k.c)}+a ${k.inc ? '≤' : '≥'} ${nS(k.p2 * k.c + k.q2)}이야. a${k.inc ? '≤' : '≥'}${nS(t)}이고 ${k.inc ? '최댓값' : '최솟값'}은 ${nS(t)}이야. 한쪽 끝이 열려 있어서 등호가 들어가.',
  );
}

GenItem? _t2RangeText(Random r) {
  final k = _rangeCore(r);
  if (k == null) return null;
  final t = k.inc ? k.set.last : k.set.first;
  final v2 = k.p2 * k.c + k.q2;
  final good = k.inc ? 'a≤${nS(t)}' : 'a≥${nS(t)}';
  final wrongs = k.inc
      ? ['a<${nS(t)}', 'a≥${nS(t)}', 'a≤${nS(v2 == t ? t + 3 : v2)}', 'a≥${nS(-t)}', 'a≤${nS(-t)}']
      : ['a>${nS(t)}', 'a≤${nS(t)}', 'a≥${nS(v2 == t ? t + 3 : v2)}', 'a≤${nS(-t)}', 'a≥${nS(-t)}'];
  return txtI(
    r,
    _t2,
    'range_text',
    '${_rangeStem(k.p1, k.c, k.p2, k.q2, k.li)}가 일대일함수가 되기 위한 a의 범위는? $_r',
    good,
    wrongs,
    '기울기가 같은 방향이니까 경계에서 y값의 순서만 맞으면 돼. 등호가 들어가는지도 봐.',
    '경계에서 ${nS(k.p1 * k.c)}+a ${k.inc ? '≤' : '≥'} ${nS(k.p2 * k.c + k.q2)}이니까 $good이야. 한쪽이 열려 있어서 등호가 들어가.',
  );
}

GenItem? _t2BothA(Random r) {
  final m = rI(r, 2, 9), n = rI(r, 0, 4);
  final q1 = rI(r, 4, 12), q2 = rI(r, 0, 8);
  final c = 1;
  final li = r.nextBool();
  final set = [
    for (var a = -40; a <= 40; a++)
      if (segsInjective([
        Seg(a - m, q1, -inf, false, c.toDouble(), li),
        Seg(-a - n, q2, c.toDouble(), !li, inf, false),
      ]))
        a,
  ];
  if (set.length < 2) return null;
  final ask = r.nextInt(3);
  final sum = set.fold<int>(0, (x, y) => x + y);
  final ans = ask == 0 ? sum : (ask == 1 ? set.length : set.last);
  final what = ask == 0 ? '모든 정수 a의 값의 합' : (ask == 1 ? '정수 a의 개수' : '가장 큰 정수 a의 값');
  return numI(
    r,
    _t2,
    'both_a',
    'y=(a${sS(-m)})x${sS(q1)} (x${li ? '≤' : '<'}1), y=(−a${n == 0 ? '' : sS(-n)})x${q2 == 0 ? '' : sS(q2)} (x${li ? '>' : '≥'}1)가 일대일함수가 되도록 하는 ${eunNeun(what)}? $_r',
    ans,
    [sum, set.length, set.last, set.first, ans + 1, ans - 1],
    '두 기울기의 부호가 같아야 해. 그다음 경계에서 y값의 순서를 따져.',
    '(a${sS(-m)})(−a${sS(-n)})>0에서 ${nS(-n)}<a<$m이야. 경계 조건까지 합치면 정수 a는 ${set.join(', ')}이고 ${eunNeun(what)} ${nS(ans)}이야.',
  );
}

GenItem? _t2TwoParam(Random r) {
  final c = pk(r, [1, 2, 3, -1, -2]);
  final p2 = zI(r, -4, 4), b0 = rI(r, -5, 5), q1 = rI(r, -6, 6);
  final num = p2 * c + b0 - q1;
  if (num % c != 0) return null;
  final a0 = num ~/ c;
  if (a0 == 0 || a0 * p2 < 0 || a0.abs() > 9) return null;
  final found = [
    for (var a = -40; a <= 40; a++)
      if (a * c + q1 == p2 * c + b0 &&
          segsInjective([
            Seg(a, q1, -inf, false, c.toDouble(), true),
            Seg(p2, b0, c.toDouble(), false, inf, false),
          ]))
        a,
  ];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return numI(
    r,
    _t2,
    'two_param',
    'y=ax${q1 == 0 ? '' : sS(q1)} (x≤${nS(c)}), y=${tS(p2, 'x')}+b (x≥${nS(c)})가 일대일함수이고 b=${nS(b0)}일 때, a의 값은?',
    a0,
    [-a0, a0 + 1, a0 - 1, p2, 2 * a0],
    '양쪽에 등호가 모두 있으니까 경계에서 값이 같아야 해. 기울기의 부호도 같아야 해.',
    '${nS(c)}a${q1 == 0 ? '' : sS(q1)}=${nS(p2 * c + b0)}에서 a=${nS(a0)}이야. 기울기 ${nS(a0)}와 ${nS(p2)}의 부호가 같아서 일대일함수가 돼.',
  );
}

GenItem? _t2CountRange(Random r) {
  final k = _rangeCore(r);
  if (k == null) return null;
  final lo = (k.inc ? k.set.last : k.set.first) + (k.inc ? -rI(r, 3, 8) : -rI(r, 2, 6));
  final hi = lo + rI(r, 8, 14);
  final cnt = k.set.where((a) => a >= lo && a <= hi).length;
  if (cnt == 0) return null;
  return numI(
    r,
    _t2,
    'count_range',
    '${_rangeStem(k.p1, k.c, k.p2, k.q2, k.li)}가 일대일함수가 되도록 하는 정수 a의 개수는? (단, ${nS(lo)}≤a≤${nS(hi)}, 정의역은 실수 전체)',
    cnt,
    [cnt + 1, cnt - 1, hi - lo + 1, cnt + 2, cnt - 2],
    '경계 조건으로 a의 범위를 구한 다음 주어진 범위 안의 정수를 세.',
    '경계 조건에서 a의 범위를 구하면 주어진 범위 안의 정수는 $cnt개야.',
    min: 1,
  );
}

// ───────── 유형 3. 절댓값 · 유한 정의역 · 세 구간 ─────────

String _absTxt(int m, int t) {
  final inner = '|x${t == 0 ? '' : sS(-t)}|';
  if (m == 1) return inner;
  if (m == -1) return '−$inner';
  return '${nS(m)}$inner';
}

List<Seg> _absSegs(int m, int t, int k, int b) => [
  Seg(k - m, b + m * t, -inf, false, t.toDouble(), false),
  Seg(k + m, b - m * t, t.toDouble(), true, inf, false),
];

GenItem? _t3AbsRange(Random r) {
  final m = zI(r, -5, 5), t = rI(r, -3, 3), b = rI(r, -3, 4);
  final mm = m.abs();
  final set = [for (var k = -30; k <= 30; k++) if (segsInjective(_absSegs(m, t, k, b))) k];
  _chk.ok(set.every((k) => k.abs() > mm) && set.length == 61 - (2 * mm + 1), true);
  final good = 'k<${nS(-mm)} 또는 k>$mm';
  return txtI(
    r,
    _t3,
    'abs_range',
    'f(x)=${_absTxt(m, t)}+kx${b == 0 ? '' : sS(b)}가 일대일함수가 되도록 하는 k의 범위는? $_r',
    good,
    ['${nS(-mm)}<k<$mm', 'k>$mm', 'k≤${nS(-mm)} 또는 k≥$mm', 'k<${nS(-mm - 1)} 또는 k>${mm + 1}'],
    'x의 범위로 나누어 절댓값을 풀고, 두 조각의 기울기의 부호가 같아야 해.',
    '두 조각의 기울기는 k${sS(m)}와 k${sS(-m)}이야. (k+(${nS(m)}))(k−(${nS(m)}))>0에서 $good이야. 기울기가 0이면 안 돼서 등호는 빠져.',
  );
}

GenItem? _t3AbsCount(Random r) {
  final m = zI(r, -5, 5), t = rI(r, -3, 3), b = rI(r, -3, 4);
  final mm = m.abs();
  final nn = mm + rI(r, 2, 8);
  final cnt = [for (var k = -nn; k <= nn; k++) if (segsInjective(_absSegs(m, t, k, b))) k].length;
  _chk.ok(cnt == 2 * (nn - mm), true);
  return numI(
    r,
    _t3,
    'abs_count',
    'f(x)=${_absTxt(m, t)}+kx${b == 0 ? '' : sS(b)}가 일대일함수가 되도록 하는 정수 k의 개수는? (단, ${nS(-nn)}≤k≤$nn, 정의역은 실수 전체)',
    cnt,
    [cnt + 1, cnt - 1, cnt + 2, 2 * nn + 1, 2 * (nn - mm) + 1],
    '두 조각의 기울기가 같은 부호가 되는 k의 범위를 구해.',
    '|k|>$mm이어야 하니까 k는 ${nS(-nn)}부터 ${nS(-mm - 1)}까지와 ${mm + 1}부터 $nn까지야. 모두 $cnt개야.',
    min: 1,
  );
}

GenItem? _t3ViewAbs(Random r) {
  final items = <(int, int, int, int)>[];
  for (var i = 0; i < 3; i++) {
    items.add((zI(r, -3, 3), rI(r, -2, 2), rI(r, -4, 4), rI(r, -3, 3)));
  }
  final idx = <int>[];
  for (var i = 0; i < 3; i++) {
    final (m, t, k, b) = items[i];
    final inj = segsInjective(_absSegs(m, t, k, b));
    _chk.ok(inj, k.abs() > m.abs());
    if (inj) idx.add(i);
  }
  if (idx.isEmpty) return null;
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t3,
    'view_abs',
    '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은? $_r\n${[for (var i = 0; i < 3; i++) '${names[i]}. f(x)=${_absTxt(items[i].$1, items[i].$2)}${xTerm(items[i].$3)}${items[i].$4 == 0 ? '' : sS(items[i].$4)}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '절댓값 안의 부호로 나누어 두 조각의 기울기를 구해 봐.',
    '두 조각의 기울기의 부호가 같고 0이 아닌 것만 일대일함수야. 답은 $correct이야.',
  );
}

GenItem? _t3FiniteA(Random r) {
  final c = rI(r, 2, 4), d = c + rI(r, 2, 3);
  final p2 = zI(r, -3, 3), q2 = rI(r, -4, 30), q1 = rI(r, -2, 4);
  final set = [
    for (var a = 1; a <= 60; a++)
      if (segsInjective([
        Seg(a, q1, 0, true, c.toDouble(), true),
        Seg(p2, q2, c.toDouble(), false, d.toDouble(), true),
      ]))
        a,
  ];
  if (set.isEmpty || set.last >= 60) return null;
  final ask = r.nextInt(3);
  final sum = set.fold<int>(0, (x, y) => x + y);
  final ans = ask == 0 ? set.last : (ask == 1 ? set.length : sum);
  final what = ask == 0 ? '최댓값' : (ask == 1 ? '개수' : '합');
  return numI(
    r,
    _t3,
    'finite_a',
    'y=ax${q1 == 0 ? '' : sS(q1)} (0≤x≤$c), y=${linS(p2, q2)} ($c<x≤$d)가 일대일함수가 되도록 하는 양의 정수 a의 $what${ask == 2 ? '은' : '은'}?'
        .replaceAll('개수은', '개수는'),
    ans,
    [set.last, set.length, sum, ans + 1, ans - 1],
    '두 조각의 y값의 범위를 각각 구해서 겹치지 않을 조건을 찾아.',
    '둘째 조각의 y값의 범위와 첫째 조각의 범위 [${nS(q1)}, ${nS(c)}a${sS(q1)}]가 겹치지 않을 a를 구하면 ${set.join(', ')}이야. ${eunNeun(what)} ${nS(ans)}이야.',
  );
}

GenItem? _t3ThreePiece(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c1 = rI(r, -2, 1), c2 = c1 + rI(r, 2, 3);
  final p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3), p3 = s * rI(r, 1, 3);
  final q2 = rI(r, -4, 4);
  final v2e = p2 * c2 + q2;
  final q3 = v2e + s * rI(r, 0, 3) - p3 * c2;
  final set = [
    for (var a = -60; a <= 60; a++)
      if (segsInjective([
        Seg(p1, a, -inf, false, c1.toDouble(), false),
        Seg(p2, q2, c1.toDouble(), true, c2.toDouble(), false),
        Seg(p3, q3, c2.toDouble(), true, inf, false),
      ]))
        a,
  ];
  if (set.isEmpty) return null;
  final t = s > 0 ? set.last : set.first;
  final t2 = p2 * c1 + q2 - p1 * c1;
  _chk.ok(t == t2, true);
  if (t.abs() > 40) return null;
  return numI(
    r,
    _t3,
    'three_piece',
    'y=${tS(p1, 'x')}+a (x<${nS(c1)}), y=${linS(p2, q2)} (${nS(c1)}≤x<${nS(c2)}), y=${linS(p3, q3)} (x≥${nS(c2)})가 일대일함수가 되도록 하는 정수 a의 ${s > 0 ? '최댓값' : '최솟값'}은? $_r',
    t,
    [t + 1, t - 1, q2, -t, t2 + 2],
    '조각이 셋이면 경계가 둘이야. 경계마다 조건을 따져서 합쳐.',
    'x=${nS(c1)}에서 ${nS(p1 * c1)}+a ${s > 0 ? '≤' : '≥'} ${nS(p2 * c1 + q2)}이야. 다른 경계는 a와 상관없이 성립해서 ${s > 0 ? '최댓값' : '최솟값'}은 ${nS(t)}이야.',
  );
}

GenItem? _t3ThreeSlope(Random r) {
  final kk = rI(r, 5, 10), m = rI(r, 1, 4);
  final c1 = rI(r, -1, 2), c2 = c1 + rI(r, 2, 3);
  final q1 = rI(r, -2, 6), q2 = rI(r, -2, 6), q3 = rI(r, -10, 6);
  final set = [
    for (var a = -40; a <= 40; a++)
      if (segsInjective([
        Seg(a, q1, -inf, false, c1.toDouble(), false),
        Seg(m, q2, c1.toDouble(), true, c2.toDouble(), false),
        Seg(kk - a, q3, c2.toDouble(), true, inf, false),
      ]))
        a,
  ];
  if (set.length < 2) return null;
  final sum = set.fold<int>(0, (x, y) => x + y);
  return numI(
    r,
    _t3,
    'three_slope',
    'y=ax${q1 == 0 ? '' : sS(q1)} (x<${nS(c1)}), y=${linS(m, q2)} (${nS(c1)}≤x<${nS(c2)}), y=(${kk}−a)x${q3 == 0 ? '' : sS(q3)} (x≥${nS(c2)})가 일대일함수가 되도록 하는 모든 정수 a의 값의 합은? $_r',
    sum,
    [sum + 1, sum - 1, set.last, set.length, sum + set.first],
    '가운데 기울기가 양수니까 늘어나는 쪽이야. 기울기 조건과 경계 조건을 모두 따져.',
    '0<a<$kk와 두 경계 조건을 합치면 정수 a는 ${set.join(', ')}이야. 합은 ${nS(sum)}이야.',
  );
}

// ───────── 유형 4. 유한 정의역에서 일대일 개수 ─────────

int _countInj(int n, int m, bool Function(List<int> f) pred) {
  var c = 0;
  final f = List<int>.filled(n + 1, 1);
  final total = [for (var i = 0; i < n; i++) m].fold<int>(1, (a, b) => a * b);
  for (var code = 0; code < total; code++) {
    var v = code;
    for (var i = 1; i <= n; i++) {
      f[i] = v % m + 1;
      v ~/= m;
    }
    final seen = <int>{for (var i = 1; i <= n; i++) f[i]};
    if (seen.length == n && pred(f)) c++;
  }
  return c;
}

int _perm(int m, int n) {
  var v = 1;
  for (var i = 0; i < n; i++) {
    v *= m - i;
  }
  return v;
}

String _sets(int n, int m) =>
    'X={${[for (var i = 1; i <= n; i++) i].join(',')}}에서 Y={${[for (var i = 1; i <= m; i++) i].join(',')}}로의 일대일함수 f';

GenItem? _t4Plain(Random r) {
  final n = rI(r, 2, 5), m = n + rI(r, 0, 3);
  final x = GenKit.labels(r, n), y = GenKit.labels(r, m);
  final ans = _perm(m, n);
  _chk.ok(_countInj(n, m, (f) => true) == ans, true);
  if (ans > 2000) return null;
  return numI(
    r,
    _t4,
    'plain',
    'X=${GenKit.setLabels(x)}, Y=${GenKit.setLabels(y)}일 때, X에서 Y로의 일대일함수의 개수는?',
    ans,
    [m * n, pow(m, n).toInt(), _perm(m, n - 1), ans + m, ans - n, ans * 2],
    '서로 다른 원소는 서로 다른 값에 대응해야 하니까 순서대로 고를 수 있는 값의 개수를 곱해.',
    '${[for (var i = 0; i < n; i++) m - i].join('×')}=$ans이야.',
  );
}

GenItem? _t4FixedOne(Random r) {
  final n = rI(r, 3, 4), m = n + rI(r, 0, 2);
  final i = rI(r, 1, n), v = rI(r, 1, m);
  final ans = _countInj(n, m, (f) => f[i] == v);
  _chk.ok(ans == _perm(m - 1, n - 1), true);
  return numI(
    r,
    _t4,
    'fixed_one',
    '${_sets(n, m)} 중 f($i)=$v인 것의 개수는?',
    ans,
    [_perm(m, n), _perm(m, n - 1), ans + 1, ans - 1, ans * 2],
    '값이 정해진 원소를 빼고 나머지 원소를 남은 값에 대응시켜.',
    '${[for (var j = 0; j < n - 1; j++) m - 1 - j].join('×')}=$ans이야.',
  );
}

GenItem? _t4Order(Random r) {
  final n = rI(r, 3, 4), m = n + rI(r, 0, 3);
  final strict = r.nextBool();
  final ans = _countInj(n, m, (f) {
    for (var i = 1; i < n; i++) {
      if (!(strict ? f[i] < f[i + 1] : f[i] > f[i + 1])) return false;
    }
    return true;
  });
  final comb = _perm(m, n) ~/ _perm(n, n);
  _chk.ok(ans == comb, true);
  final chain = [for (var i = 1; i <= n; i++) 'f($i)'].join(strict ? '<' : '>');
  return numI(
    r,
    _t4,
    'order',
    '${_sets(n, m)} 중 $chain인 것의 개수는?',
    ans,
    [_perm(m, n), comb * 2, ans + 1, ans - 1, comb * n],
    '값만 정하면 크기 순서로 놓는 방법은 한 가지뿐이야.',
    'Y에서 원소 $n개를 고르는 방법의 수와 같아서 $ans이야.',
  );
}

GenItem? _t4Forbid(Random r) {
  final n = rI(r, 3, 4), m = n + rI(r, 0, 2);
  final i = rI(r, 1, n);
  var j = rI(r, 1, n);
  if (j == i) j = i % n + 1;
  final a = rI(r, 1, m), b = rI(r, 1, m);
  final ans = _countInj(n, m, (f) => f[i] != a && f[j] != b);
  if (ans < 2) return null;
  final lo = min(i, j), hi = max(i, j);
  final ca = lo == i ? a : b, cb = lo == i ? b : a;
  return numI(
    r,
    _t4,
    'forbid',
    '${_sets(n, m)} 중 f($lo)≠$ca이고 f($hi)≠$cb인 것의 개수는?',
    ans,
    [_perm(m, n), ans + 1, ans - 1, _perm(m, n) - _perm(m - 1, n - 1), ans + n],
    '전체에서 조건을 어기는 경우를 빼. 두 조건을 모두 어기는 경우를 한 번 더 더해야 할 수도 있어.',
    '여사건과 포함·배제로 세면 $ans이야.',
  );
}

GenItem? _t4NotOto(Random r) {
  final n = rI(r, 2, 4), m = n + rI(r, 0, 2);
  final total = pow(m, n).toInt();
  final inj = _perm(m, n);
  final ans = total - inj;
  _chk.ok(ans == _countFns(n, m), true);
  if (ans < 2) return null;
  return numI(
    r,
    _t4,
    'not_oto',
    'X={${[for (var i = 1; i <= n; i++) i].join(',')}}에서 Y={${[for (var i = 1; i <= m; i++) i].join(',')}}로의 함수 중 일대일함수가 아닌 것의 개수는?',
    ans,
    [inj, total, ans + 1, ans - 1, total + inj],
    '전체 함수의 개수에서 일대일함수의 개수를 빼.',
    '전체 함수는 $total개이고 일대일함수는 $inj개야. $total−$inj=$ans이야.',
  );
}

int _countFns(int n, int m) {
  var c = 0;
  final total = [for (var i = 0; i < n; i++) m].fold<int>(1, (a, b) => a * b);
  for (var code = 0; code < total; code++) {
    var v = code;
    final seen = <int>{};
    var dup = false;
    for (var i = 0; i < n; i++) {
      if (!seen.add(v % m)) dup = true;
      v ~/= m;
    }
    if (dup) c++;
  }
  return c;
}

GenItem? _t4CondSum(Random r) {
  final n = 3, m = rI(r, 4, 6);
  final i = 1, j = rI(r, 2, 3);
  final k = rI(r, 4, m + 3);
  final ans = _countInj(n, m, (f) => f[i] + f[j] == k);
  if (ans < 2) return null;
  return numI(
    r,
    _t4,
    'cond_sum',
    '${_sets(n, m)} 중 f($i)+f($j)=$k인 것의 개수는?',
    ans,
    [_perm(m, n), ans + 1, ans - 1, ans + m, ans * 2],
    'f($i)+f($j)=$k인 값의 쌍을 먼저 찾고, 남은 원소를 대응시켜.',
    '조건을 만족하는 값의 쌍마다 남은 원소의 대응 방법을 곱해서 더하면 $ans이야.',
  );
}

// ───────── 유형 5. 등호 때문에 일대일이 깨지는 경우 ─────────

int _ev(Pr k, int x) => (x < k.c || (x == k.c && k.leftIncl)) ? k.a.p * x + k.a.q : k.b.p * x + k.b.q;

(int, int)? _witness(Pr k) {
  for (var d = 1; d <= 40; d++) {
    for (var p = -30; p <= 30; p++) {
      final q = p + d;
      if (q > 30) break;
      if (_ev(k, p) == _ev(k, q)) return (p, q);
    }
  }
  return null;
}

GenItem? _t5Judge(Random r) {
  final k = Pr.make(r, pk(r, ['oto', 'over', 'sign_diff', 'flat']));
  if (k == null) return null;
  _chk.ok(k.oto, k.brute);
  final w = _witness(k);
  _chk.ok(k.oto, k.brute);
  if (!k.oto && w == null) return null;
  const fake = '일대일함수가 아니다. 경계에서 y값이 겹친다';
  const notFn = '함수가 아니다. 경계에서 y값이 둘이다';
  final String good;
  final List<String> bad;
  if (k.oto) {
    good = '일대일함수이다';
    bad = [fake, notFn, '상수함수이다', '항등함수이다'];
  } else {
    final (p, q) = w!;
    good = '일대일함수가 아니다. f(${nS(p)})=f(${nS(q)})=${nS(_ev(k, p))}이다';
    bad = ['일대일함수이다', notFn, '상수함수이다', '항등함수이다'];
  }
  return txtI(
    r,
    _t5,
    'judge_break',
    '정의역이 실수 전체인 대응 ${k.text}에 대한 설명으로 옳은 것은?',
    good,
    bad,
    '경계에서 두 조각의 y값이 어떻게 놓이는지, 서로 다른 x가 같은 y를 갖는지 확인해.',
    k.oto ? '기울기의 부호가 같고 치역이 겹치지 않아서 일대일함수야.' : '서로 다른 두 x에 같은 y값이 있어서 일대일함수가 아니야.',
  );
}

GenItem? _t5Witness(Random r) {
  final k = Pr.make(r, pk(r, ['over', 'sign_diff', 'flat']));
  if (k == null) return null;
  final w = _witness(k);
  if (w == null) return null;
  final wrongs = <(int, int)>[];
  for (var t = 0; t < 200 && wrongs.length < 4; t++) {
    final p = rI(r, -6, 5), q = p + rI(r, 1, 6);
    if (_ev(k, p) != _ev(k, q) && !wrongs.contains((p, q))) wrongs.add((p, q));
  }
  if (wrongs.length < 4) return null;
  String f((int, int) x) => '(${nS(x.$1)}, ${nS(x.$2)})';
  return txtI(
    r,
    _t5,
    'witness',
    '정의역이 실수 전체인 대응 ${k.text}에서 f(p)=f(q)를 만족하는 서로 다른 두 정수의 순서쌍 (p, q) (p<q)로 옳은 것은?',
    f(w),
    [for (final x in wrongs) f(x)],
    '두 조각에서 같은 y값이 나오는 x를 찾아 봐.',
    'f(${nS(w.$1)})=f(${nS(w.$2)})=${nS(_ev(k, w.$1))}이야. 그래서 일대일함수가 아니야.',
  );
}

GenItem? _t5BreakA(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final p1 = s * rI(r, 1, 4), p2 = s * rI(r, 1, 4);
  final c = rI(r, -2, 4), q2 = rI(r, -8, 8), li = r.nextBool();
  final t = q2 + (p2 - p1) * c;
  final lo = t - rI(r, 3, 6), hi = t + rI(r, 3, 6);
  final bad = [
    for (var a = lo; a <= hi; a++)
      if (!segsInjective([
        Seg(p1, a, -inf, false, c.toDouble(), li),
        Seg(p2, q2, c.toDouble(), !li, inf, false),
      ]))
        a,
  ];
  if (bad.length < 2) return null;
  final ask = r.nextBool();
  final ans = ask ? bad.length : bad.fold<int>(0, (x, y) => x + y);
  return numI(
    r,
    _t5,
    'break_a',
    '${_rangeStem(p1, c, p2, q2, li)}가 일대일함수가 되지 않게 하는 정수 a의 ${ask ? '개수는' : '값의 합은'}? (단, ${nS(lo)}≤a≤${nS(hi)}, 정의역은 실수 전체)',
    ans,
    [bad.length, hi - lo + 1, ans + 1, ans - 1, bad.last],
    '일대일함수가 되는 a의 범위를 먼저 구하고 나머지를 세. 등호가 어느 쪽에 들어가는지 조심해.',
    '경계에서 y값이 겹치는 a는 ${bad.join(', ')}이야. ${ask ? '개수는' : '합은'} ${nS(ans)}이야.',
    min: ask ? 1 : null,
  );
}

GenItem? _t5WhichBreak(Random r) {
  final k = Pr.make(r, pk(r, ['over', 'sign_diff', 'flat']));
  if (k == null) return null;
  final rs = [
    '두 조각의 기울기의 부호가 서로 달라서 치역이 겹친다',
    '경계에서 두 조각의 y값의 크기 순서가 기울기의 방향과 맞지 않아 치역이 겹친다',
    '기울기가 0인 조각이 있어서 서로 다른 x에 같은 y가 대응한다',
    '정의역이 실수 전체라서 항상 일대일함수이다',
    '그래프가 경계에서 끊어져 있어서 일대일함수가 아니다',
  ];
  final idx = k.kind == 'sign_diff' ? 0 : (k.kind == 'over' ? 1 : 2);
  _chk.ok(k.oto, k.brute);
  return txtI(
    r,
    _t5,
    'which_break',
    '정의역이 실수 전체인 대응 ${k.text}가 일대일함수가 아닌 이유로 옳은 것은?',
    rs[idx],
    [for (var i = 0; i < 5; i++) if (i != idx) rs[i]],
    '기울기의 부호, 0인 기울기, 경계의 y값 순서를 차례로 확인해.',
    '${rs[idx]}.',
  );
}

GenItem? _t5CountBreak(Random r) {
  final items = [for (var i = 0; i < 4; i++) _pr(r)];
  if (items.any((e) => e == null)) return null;
  final ps = items.cast<Pr>();
  var cnt = 0;
  for (final k in ps) {
    if (k.isFn && !k.brute) cnt++;
  }
  const names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
  return numI(
    r,
    _t5,
    'count_break',
    '〈보기〉의 대응 중 함수이지만 일대일함수가 아닌 것의 개수는? (정의역은 실수 전체)\n${[for (var i = 0; i < 4; i++) '${names[i]}. ${ps[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '먼저 경계에서 y값이 하나인지 보고, 그다음 일대일인지 확인해.',
    '함수이면서 일대일이 아닌 대응을 세면 $cnt개야.',
    min: 0,
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, '다음 중 일대일함수인 것은? (정의역은 실수 전체)\n(가) y=−x+2 (x≤1), y=−3x+4 (x>1)\n(나) y=2x (x≤1), y=−x+3 (x>1)\n(다) y=x+1 (x≤0), y=3 (x>0)', '(가)만', ['(나)만', '(다)만', '(가), (나)', '(나), (다)'], '기울기의 부호와 경계의 y값을 확인해.', '(가)는 기울기가 모두 음수이고 x=1에서 값이 1로 같아 이어져. 왼쪽은 y≥1, 오른쪽은 y<1이라서 일대일이야. (나)는 부호가 달라. (다)는 상수인 조각이 있어.'),
  _fx(_t1, '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은? (정의역은 실수 전체)\nㄱ. y=x+2 (x≤1), y=2x (x≥1)\nㄴ. y=2x (x<1), y=x+1 (x≥1)\nㄷ. y=−x+4 (x≤2), y=−2x+6 (x>2)', 'ㄴ, ㄷ', ['ㄴ', 'ㄱ, ㄴ', 'ㄱ, ㄷ', 'ㄱ, ㄴ, ㄷ'], '먼저 함수인지 보고, 그다음 일대일인지 봐.', 'ㄱ은 x=1에서 값이 3과 2로 달라 함수가 아니야. ㄴ은 왼쪽이 y<2, 오른쪽이 y≥2라서 겹치지 않아. ㄷ은 왼쪽이 y≥2, 오른쪽이 y<2라서 겹치지 않아.'),
  _fx(_t1, '〈보기〉에서 일대일함수인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=|x+1|+3x (정의역은 실수 전체)\nㄴ. g(x)=|x|−x (정의역은 실수 전체)\nㄷ. y=2x (0≤x≤1), y=−x+6 (1<x≤3)', 'ㄱ, ㄷ', ['ㄱ', 'ㄴ, ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ'], '절댓값은 구간을 나누어 풀고, 유한 구간은 y값의 범위를 비교해.', 'ㄱ은 x≥−1에서 4x+3이 아니라 4x+1, x<−1에서 2x−1이고 이어져 있어서 일대일이야. ㄴ은 x≥0에서 0이라 평평해. ㄷ은 y의 범위가 [0, 2]와 [3, 5)라서 겹치지 않아.'),
  _fx(_t1, 'y=x+a (−2≤x≤1), y=−x+4 (1<x≤3)이 일대일함수가 되도록 하는 정수 a의 개수를 구하시오. (단, −4≤a≤8)', '8', ['4', '6', '9', '12'], '두 조각의 y값의 범위가 겹치지 않아야 해.', '첫째 조각의 y의 범위는 [a−2, a+1]이고 둘째 조각은 [1, 3)이야. a+1<1이거나 a−2≥3이야. 정수는 −4~−1의 4개와 5~8의 4개라서 모두 8개야.'),
  _fx(_t2, 'y=3x+a (x≤2), y=5x−1 (x>2)이 일대일함수가 되기 위한 a의 범위는? (정의역은 실수 전체)', 'a≤3', ['a<3', 'a≥3', 'a≤9', 'a≤15'], '기울기가 둘 다 양수라서 늘어나는 쪽이야. 경계 y값의 크기를 비교해.', 'x=2에서 왼쪽 식의 값은 6+a이고 오른쪽 식의 값은 9야. 6+a≤9에서 a≤3이야. 오른쪽이 x=2를 포함하지 않아서 등호가 들어가.'),
  _fx(_t2, 'y=−2x+a (x<1), y=−3x+5 (x≥1)이 일대일함수가 되도록 하는 정수 a의 최솟값을 구하시오. (정의역은 실수 전체)', '4', ['2', '3', '5', '6'], '기울기가 둘 다 음수라서 줄어드는 쪽이야.', 'x=1에서 왼쪽 식의 값은 a−2이고 오른쪽 식의 값은 2야. a−2≥2에서 a≥4야. 최솟값은 4야.'),
  _fx(_t2, 'y=ax+5 (x≤1), y=−2x+b (x≥1)이 일대일함수이고 b=1일 때, a의 값은?', '−6', ['6', '−4', '−8', '−2'], '양쪽에 등호가 모두 있으니까 경계에서 값이 같아야 해.', 'a+5=−2+b에 b=1을 넣으면 a=−6이야. 기울기 −6과 −2가 모두 음수라서 일대일함수야.'),
  _fx(_t2, 'y=(a−7)x+10 (x≤1), y=(−a−1)x+4 (x>1)이 일대일함수가 되도록 하는 모든 정수 a의 값의 합을 구하시오. (정의역은 실수 전체)', '21', ['15', '18', '28', '24'], '기울기의 부호가 같아야 하고 경계의 y값 순서도 맞아야 해.', '(a−7)(−a−1)>0에서 −1<a<7이고 두 기울기는 모두 음수야. x=1에서 a+3≥3−a이니까 a≥0이야. 0≤a<7의 정수 0~6의 합은 21이야.'),
  _fx(_t3, '함수 f(x)=2|x+1|+kx가 일대일함수가 되도록 하는 k의 범위는? (정의역은 실수 전체)', 'k<−2 또는 k>2', ['−2<k<2', 'k>2', 'k≤−2 또는 k≥2', 'k<−1 또는 k>1'], '절댓값을 풀어서 두 조각의 기울기를 구해.', 'x≥−1에서 (k+2)x+2이고 x<−1에서 (k−2)x−2야. 두 식은 x=−1에서 값이 같아. (k+2)(k−2)>0에서 k<−2 또는 k>2야. k=±2이면 기울기가 0이라서 안 돼.'),
  _fx(_t3, 'y=ax+1 (0≤x≤3), y=−x+25 (3<x≤6)이 일대일함수가 되도록 하는 양의 정수 a의 최댓값을 구하시오.', '5', ['3', '4', '6', '7'], '두 조각의 y값의 범위를 구해 겹치지 않게 해.', '둘째 조각의 y의 범위는 [19, 22)이고 첫째 조각은 [1, 3a+1]이야. 3a+1<19에서 a<6이야. a=6이면 y=19가 겹쳐서 안 돼. 최댓값은 5야.'),
  _fx(_t3, 'y=x+a (x<0), y=2x (0≤x<2), y=3x−2 (x≥2)가 일대일함수가 되기 위한 a의 범위는? (정의역은 실수 전체)', 'a≤0', ['a<0', 'a≥0', 'a≤4', 'a≤2'], '기울기가 모두 양수니까 늘어나는 쪽이야. 경계마다 따져.', 'x=0에서 첫째 조각은 y<a이고 둘째 조각은 y≥0이니까 a≤0이야. x=2에서는 둘째가 y<4이고 셋째가 y≥4라서 항상 성립해.'),
  _fx(_t3, 'y=ax (x<1), y=2x+3 (1≤x<3), y=(8−a)x−6 (x≥3)이 일대일함수가 되도록 하는 모든 정수 a의 값의 합을 구하시오.', '6', ['3', '5', '10', '15'], '가운데 기울기가 양수니까 늘어나는 쪽이야.', '0<a<8이야. x=1에서 a≤5이고 x=3에서 9≤18−3a이니까 a≤3이야. 0<a≤3의 정수 1, 2, 3의 합은 6이야.'),
  _fx(_t4, 'X={1,2,3}, Y={a,b,c,d}에서 X에서 Y로의 일대일함수의 개수는?', '24', ['12', '36', '64', '4'], '서로 다른 원소는 서로 다른 값에 대응해야 해.', '4×3×2=24야.'),
  _fx(_t5, 'x<0일 때 f(x)=x+2, x≥0일 때 f(x)=−x+2로 정의한 대응에 대한 설명으로 옳은 것은?', '일대일함수가 아니다. f(−1)=f(1)=1이다', ['일대일함수이다', '상수함수이다', '항등함수이다', '일대일대응이다'], '경계에서 두 조각의 y값이 겹치는지 확인해.', 'f(−1)=1이고 f(1)=1로 같은 값이야. 서로 다른 x가 같은 y로 가니까 일대일함수가 아니야.'),
];

AdvUnit buildUnit241() => AdvUnit(
  levelId: 'H-FN-24-1',
  title: '일대일함수와 일차함수의 관계 [심화]',
  groupLabel: '일대일함수와 일차함수 심화',
  tail: '조각마다 y값의 범위를 구해서 서로 겹치지 않는지 확인하는 게 핵심이야.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '일대일함수 판정 (경계·등호·방향·유한 정의역)', {
      'pick_second': _t1PickSecond,
      'view_oto': _t1ViewOto,
      'count_oto': _t1CountOto,
      'view_finite': _t1ViewFinite,
    }),
    AdvTypeDef(_t2, '계수·상수 범위 구하기', {
      'range_a': _t2RangeA,
      'range_text': _t2RangeText,
      'both_a': _t2BothA,
      'two_param': _t2TwoParam,
      'count_range': _t2CountRange,
    }),
    AdvTypeDef(_t3, '절댓값·유한 정의역·세 구간', {
      'abs_range': _t3AbsRange,
      'abs_count': _t3AbsCount,
      'view_abs': _t3ViewAbs,
      'finite_a': _t3FiniteA,
      'three_piece': _t3ThreePiece,
      'three_slope': _t3ThreeSlope,
    }),
    AdvTypeDef(_t4, '유한 정의역에서 일대일 개수', {
      'plain': _t4Plain,
      'fixed_one': _t4FixedOne,
      'order': _t4Order,
      'forbid': _t4Forbid,
      'not_oto': _t4NotOto,
      'cond_sum': _t4CondSum,
    }),
    AdvTypeDef(_t5, '등호 때문에 일대일이 깨지는 경우', {
      'judge_break': _t5Judge,
      'witness': _t5Witness,
      'break_a': _t5BreakA,
      'which_break': _t5WhichBreak,
      'count_break': _t5CountBreak,
    }),
  ],
);