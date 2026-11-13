import 'dart:math';

import 'package:morpheusmath/features/math_training/advanced/function/adv_common.dart';
import 'package:morpheusmath/features/math_training/data/practice_core.dart';

// H-FN-25-1 일대일대응과 일차함수의 관계 [심화]
const _t1 = 'adv_bij_judge';
const _t2 = 'adv_bij_const_R';
const _t3 = 'adv_bij_interval';
const _t4 = 'adv_bij_boundary_owner';
const _t5 = 'adv_bij_two_piece_const';
const _r = '정의역과 공역이 모두 실수 전체일 때,';
const _rf = '정의역과 공역이 모두 실수 전체인';

final GenCheck _chk = GenCheck();

String _f(Seg s) => s.text(name: 'f(x)');

// ───────── 유형 1. 일대일대응인지 판정하기 ─────────

Pr? _bijPair(Random r, bool want) {
  for (var t = 0; t < 80; t++) {
    final k = Pr.make(r, pk(r, ['oto', 'oto', 'over', 'sign_diff', 'flat']));
    if (k != null && !_dull(k) && k.bij == want) return k;
  }
  return null;
}

bool _dull(Pr k) => k.a.p == k.b.p && k.a.q == k.b.q;

String _prText(Pr k) => '${_f(k.a)}, ${_f(k.b)}';

GenItem? _t1PickSecond(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = rI(r, -3, 4);
  final li = r.nextBool();
  final p1 = s * rI(r, 1, 3), q1 = rI(r, -6, 6);
  final v1 = p1 * c + q1;
  final first = Seg(p1, q1, -inf, false, c.toDouble(), li);
  Seg second(int p, int v) => Seg(p, v - p * c, c.toDouble(), !li, inf, false);
  final good = second(s * rI(r, 1, 3), v1);
  final bads = [
    second(s * rI(r, 1, 3), v1 + s * rI(r, 1, 3)),
    second(s * rI(r, 1, 3), v1 - s * rI(r, 1, 3)),
    second(-s * rI(r, 1, 3), v1),
    second(0, v1),
  ];
  _chk.ok(segsBijectiveR([first, good]) && bads.every((b) => !segsBijectiveR([first, b])), true);
  return txtI(
    r,
    _t1,
    'pick_second',
    '$_r ${_f(first)}에 이어서 일대일대응이 되도록 나머지 구간의 식을 정할 때, 알맞은 것은?',
    _f(good),
    [for (final b in bads) _f(b)],
    '기울기의 부호가 같아야 하고, 경계에서 두 조각의 y값이 같아서 빈틈도 겹침도 없어야 해.',
    '경계 x=${nS(c)}에서 왼쪽 y값이 ${nS(v1)}이니까 오른쪽 식의 값도 ${nS(v1)}이어야 하고 기울기의 부호도 같아야 해. 이 식이 일대일대응이야.',
  );
}

GenItem? _t1ViewBij(Random r) {
  final want = [r.nextBool(), r.nextBool(), r.nextBool()];
  if (!want.any((w) => w)) want[r.nextInt(3)] = true;
  final items = [for (final w in want) _bijPair(r, w)];
  if (items.any((e) => e == null)) return null;
  final ps = items.cast<Pr>();
  final idx = [for (var i = 0; i < 3; i++) if (want[i]) i];
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t1,
    'view_bij',
    '$_r 〈보기〉에서 일대일대응인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${names[i]}. ${_prText(ps[i])}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '기울기의 부호가 같고 경계에서 y값이 같으면 일대일대응이야.',
    '일대일대응인 것은 $correct이야. 경계의 y값이 다르면 빈틈이나 겹침이 생겨.',
  );
}

GenItem? _t1CountOtoOnly(Random r) {
  final ps = <Pr>[];
  for (var i = 0; i < 4; i++) {
    final k = Pr.make(r, pk(r, ['oto', 'oto', 'oto', 'over', 'sign_diff']));
    if (k == null || _dull(k)) return null;
    ps.add(k);
  }
  var cnt = 0;
  for (final k in ps) {
    _chk.ok(k.oto, k.brute);
    if (k.brute && !k.bij) cnt++;
  }
  const names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
  return numI(
    r,
    _t1,
    'count_oto_only',
    '$_r 〈보기〉의 대응 중 일대일함수이지만 일대일대응이 아닌 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${names[i]}. ${_prText(ps[i])}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '일대일인지 먼저 보고, 경계의 y값이 같아서 빈틈이 없는지 확인해.',
    '일대일이지만 경계에서 빈틈이 생기는 대응을 세면 $cnt개야.',
    min: 0,
  );
}

GenItem? _t1CountBij(Random r) {
  final ps = <Pr>[];
  for (var i = 0; i < 4; i++) {
    final k = _bijPair(r, r.nextBool());
    if (k == null) return null;
    ps.add(k);
  }
  final cnt = ps.where((k) => k.bij).length;
  const names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
  return numI(
    r,
    _t1,
    'count_bij',
    '$_r 〈보기〉의 대응 중 일대일대응인 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${names[i]}. ${_prText(ps[i])}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '대응마다 기울기의 부호와 경계의 y값을 확인해.',
    '조건을 모두 만족하는 대응을 세면 $cnt개야.',
    min: 0,
  );
}

GenItem? _t1IntervalView(Random r) {
  final res = <bool>[];
  final lines = <String>[];
  for (var i = 0; i < 3; i++) {
    final x1 = rI(r, -2, 1), x2 = x1 + rI(r, 2, 4);
    final two = r.nextBool();
    final s = r.nextBool() ? 1 : -1;
    final want = r.nextBool();
    String? text;
    bool? ok;
    for (var t = 0; t < 40 && text == null; t++) {
      if (!two) {
        final p = s * rI(r, 1, 3), q = rI(r, -4, 4);
        final f1 = p * x1 + q, f2 = p * x2 + q;
        final lo = min(f1, f2), hi = max(f1, f2);
        final int yl = want ? lo : lo + pk<int>(r, [-1, 1]);
        final int yh = want ? hi : hi + pk<int>(r, [-1, 0, 1]);
        if (yl >= yh) continue;
        final b = segsBijective([Seg(p, q, x1.toDouble(), true, x2.toDouble(), true)], yl.toDouble(), true, yh.toDouble(), true);
        if (b != want) continue;
        ok = b;
        text = 'f(x)=${linS(p, q)}, X={x|${nS(x1)}≤x≤${nS(x2)}}, Y={y|${nS(yl)}≤y≤${nS(yh)}}';
      } else {
        final c = x1 + rI(r, 1, x2 - x1 - 1);
        final p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3), q1 = rI(r, -4, 4);
        final v = p1 * c + q1 + (want ? 0 : s * rI(r, 1, 2));
        final q2 = v - p2 * c;
        final a = Seg(p1, q1, x1.toDouble(), true, c.toDouble(), true), b = Seg(p2, q2, c.toDouble(), false, x2.toDouble(), true);
        final ia = a.image!, ib = b.image!;
        final lo = min(ia.$1, ib.$1).round(), hi = max(ia.$3, ib.$3).round();
        final yh = want ? hi : hi + 1;
        final bj = segsBijective([a, b], lo.toDouble(), true, yh.toDouble(), true);
        if (bj != want) continue;
        ok = bj;
        text = 'f(x)=${linS(p1, q1)} (${nS(x1)}≤x≤${nS(c)}), f(x)=${linS(p2, q2)} (${nS(c)}<x≤${nS(x2)}), X={x|${nS(x1)}≤x≤${nS(x2)}}, Y={y|${nS(lo)}≤y≤${nS(yh)}}';
      }
    }
    if (text == null) return null;
    lines.add(text);
    res.add(ok!);
  }
  final idx = [for (var i = 0; i < 3; i++) if (res[i]) i];
  if (idx.isEmpty) return null;
  const names = ['ㄱ', 'ㄴ', 'ㄷ'];
  final correct = GenKit.combo(idx);
  return txtI(
    r,
    _t1,
    'interval_view',
    '〈보기〉에서 X에서 Y로의 일대일대응인 것만을 있는 대로 고른 것은?\n${[for (var i = 0; i < 3; i++) '${names[i]}. ${lines[i]}'].join('\n')}',
    correct,
    comboWrongs(correct),
    '정의역의 양 끝이 공역의 양 끝과 대응하는지, 조각 사이에 빈틈이 없는지 확인해.',
    '치역이 공역을 빈틈없이 채우고 일대일인 것만 일대일대응이야. 답은 $correct이야.',
  );
}

// ───────── 유형 2. 일대일대응이 되도록 하는 상수 구하기 (실수 전체) ─────────

GenItem? _t2JoinA(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = rI(r, -2, 3), p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3), q2 = rI(r, -6, 6);
  final a0 = p2 * c + q2 - p1 * c;
  if (a0.abs() > 12) return null;
  final li = r.nextBool();
  final found = [
    for (var a = -40; a <= 40; a++)
      if (segsBijectiveR([
        Seg(p1, a, -inf, false, c.toDouble(), li),
        Seg(p2, q2, c.toDouble(), !li, inf, false),
      ]))
        a,
  ];
  _chk.ok(found.length == 1 && found.first == a0, true);
  return numI(
    r,
    _t2,
    'join_a',
    '$_rf 함수 f(x)=${tS(p1, 'x')}+a (x${li ? '≤' : '<'}${nS(c)}), f(x)=${linS(p2, q2)} (x${li ? '>' : '≥'}${nS(c)})가 일대일대응일 때, 상수 a의 값은?',
    a0,
    [-a0, p2 * c + q2, a0 + 1, a0 - 1, a0 + 2],
    '경계에서 두 식의 값이 같아야 하고 두 기울기의 부호도 같아야 해.',
    '경계 x=${nS(c)}에서 ${nS(p1 * c)}+a=${nS(p2 * c + q2)}이니까 a=${nS(a0)}이야. 두 기울기의 부호가 같아서 일대일대응이야.',
  );
}

GenItem? _t2TwoUnknown(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = rI(r, -1, 2), q1 = rI(r, -6, 6), p2 = s * rI(r, 1, 3), b0 = rI(r, -8, 8);
  final t = c + rI(r, 1, 3);
  final w = p2 * t + b0;
  final a0 = p2 * c + b0 - q1;
  if (c == 0 || a0 % c != 0) return null;
  final aa = a0 ~/ c;
  if (aa == 0 || aa * s < 0 || aa.abs() > 9) return null;
  final found = <(int, int)>[];
  for (var a = -12; a <= 12; a++) {
    if (a == 0) continue;
    for (var b = -30; b <= 30; b++) {
      if (p2 * t + b == w && segsBijectiveR([Seg(a, q1, -inf, false, c.toDouble(), true), Seg(p2, b, c.toDouble(), false, inf, false)])) {
        found.add((a, b));
      }
    }
  }
  _chk.ok(found.length == 1 && found.first == (aa, b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [aa + b0, aa - b0, aa * b0][ask];
  return numI(
    r,
    _t2,
    'two_unknown',
    '$_rf 함수 f(x)=ax${q1 == 0 ? '' : sS(q1)} (x≤${nS(c)}), f(x)=${tS(p2, 'x')}+b (x>${nS(c)})가 일대일대응이고 f(${nS(t)})=${nS(w)}일 때, $what의 값은?',
    ans,
    [aa + b0, aa - b0, aa * b0, aa, b0, -ans].where((x) => x != ans).toList(),
    'f(${nS(t)})로 b를 구하고, 경계에서 값이 같도록 a를 구해.',
    'b=${nS(b0)}이고 경계에서 ${tS(c, 'a')}${q1 == 0 ? '' : sS(q1)}=${nS(p2 * c + b0)}이니까 a=${nS(aa)}이야. 기울기의 부호가 같아서 맞아. $what=${nS(ans)}이야.',
  );
}

({int c, int m, int q1, int q2, int lo, int hi, List<int> set})? _slopeCore(Random r) {
  final c = rI(r, 1, 3), m = rI(r, 1, 5), q1 = rI(r, -4, 4);
  final q2 = q1 + m * c;
  final lo = -rI(r, 3, 7), hi = m + rI(r, 3, 7);
  final set = [
    for (var a = lo; a <= hi; a++)
      if (segsBijectiveR([
        Seg(a, q1, -inf, false, c.toDouble(), true),
        Seg(a - m, q2, c.toDouble(), false, inf, false),
      ]))
        a,
  ];
  final expect = [for (var a = lo; a <= hi; a++) if (a * (a - m) > 0) a];
  _chk.ok(set.length == expect.length, true);
  return (c: c, m: m, q1: q1, q2: q2, lo: lo, hi: hi, set: set);
}

String _slopeStem(int c, int m, int q1, int q2) =>
    'f(x)=ax${q1 == 0 ? '' : sS(q1)} (x≤${nS(c)}), f(x)=(a${sS(-m)})x${q2 == 0 ? '' : sS(q2)} (x>${nS(c)})';

GenItem? _t2CountA(Random r) {
  final k = _slopeCore(r);
  if (k == null || k.set.length < 2) return null;
  return numI(
    r,
    _t2,
    'count_a',
    '$_rf 함수 ${_slopeStem(k.c, k.m, k.q1, k.q2)}가 일대일대응이 되도록 하는 정수 a (${nS(k.lo)}≤a≤${nS(k.hi)})의 개수를 구하시오.',
    k.set.length,
    [k.set.length + 1, k.set.length - 1, k.hi - k.lo + 1, k.set.length + 2, k.set.length - 2],
    '경계의 y값은 a에 상관없이 같아. 두 기울기 a와 a−${k.m}의 부호가 같고 0이 아니면 돼.',
    'a(a−${k.m})>0에서 a<0 또는 a>${k.m}이야. 주어진 범위에서 정수는 ${k.set.length}개야.',
    min: 1,
  );
}

GenItem? _t2RangeText(Random r) {
  final k = _slopeCore(r);
  if (k == null) return null;
  final m = k.m;
  final good = 'a<0 또는 a>$m';
  return txtI(
    r,
    _t2,
    'range_text',
    '$_rf 함수 ${_slopeStem(k.c, m, k.q1, k.q2)}가 일대일대응이 되도록 하는 a의 범위는?',
    good,
    ['0<a<$m', 'a<0', 'a>$m', 'a≤0 또는 a≥$m'],
    '경계의 y값이 같은지 먼저 확인하고, 두 기울기의 부호가 같을 조건을 구해.',
    '경계의 y값은 a에 상관없이 같아. a(a−$m)>0에서 $good이야. 기울기가 0이 되는 a=0, a=$m은 빠져.',
  );
}

GenItem? _t2SumA(Random r) {
  final c = rI(r, 1, 3), d = rI(r, 1, 4), q1 = rI(r, -4, 4);
  final q2 = q1 - d * c;
  final n = rI(r, 4, 8);
  final set = [
    for (var a = -n; a <= n; a++)
      if (segsBijectiveR([
        Seg(a, q1, -inf, false, c.toDouble(), true),
        Seg(a + d, q2, c.toDouble(), false, inf, false),
      ]))
        a,
  ];
  _chk.ok(set.length == [for (var a = -n; a <= n; a++) if (a * (a + d) > 0) a].length, true);
  final sum = set.fold<int>(0, (x, y) => x + y);
  return numI(
    r,
    _t2,
    'sum_a',
    '$_rf 함수 f(x)=ax${q1 == 0 ? '' : sS(q1)} (x≤${nS(c)}), f(x)=bx${q2 == 0 ? '' : sS(q2)} (x>${nS(c)})가 일대일대응이고 b=a+$d일 때, 조건을 만족하는 정수 a (${nS(-n)}≤a≤$n)의 값을 모두 더하시오.',
    sum,
    [sum + 1, sum - 1, set.length, set.last, sum + d],
    '경계에서 값이 같은 조건은 b=a+$d에서 늘 성립해. 기울기 a와 a+$d의 부호가 같으면 돼.',
    'a(a+$d)>0에서 a<${nS(-d)} 또는 a>0이야. 주어진 범위의 정수를 모두 더하면 ${nS(sum)}이야.',
  );
}

// ───────── 유형 3. 정의역과 공역이 구간인 일대일대응 ─────────

GenItem? _t3Ab(Random r, String mode, int sign) {
  final x1 = rI(r, -3, 1), x2 = x1 + rI(r, 2, 4);
  final a0 = (sign == 0 ? 1 : sign) * rI(r, 1, 4), b0 = rI(r, -5, 5);
  final y1 = a0 * x1 + b0, y2 = a0 * x2 + b0;
  final lo = min(y1, y2), hi = max(y1, y2);
  final found = <(int, int)>[];
  for (var a = -12; a <= 12; a++) {
    if (a == 0 || (sign != 0 && a * sign < 0)) continue;
    for (var b = -30; b <= 30; b++) {
      if (segsBijective([Seg(a, b, x1.toDouble(), true, x2.toDouble(), true)], lo.toDouble(), true, hi.toDouble(), true)) {
        found.add((a, b));
      }
    }
  }
  if (sign != 0) {
    _chk.ok(found.length == 1 && found.first == (a0, b0), true);
    final ask = r.nextInt(3);
    final what = ['a+b', 'ab', 'a−b'][ask];
    final ans = [a0 + b0, a0 * b0, a0 - b0][ask];
    return numI(
      r,
      _t3,
      mode,
      'f(x)=ax+b (a${sign > 0 ? '>' : '<'}0)가 정의역 {x|${nS(x1)}≤x≤${nS(x2)}}에서 공역 {y|${nS(lo)}≤y≤${nS(hi)}}로 가는 일대일대응일 때, $what의 값은?',
      ans,
      [a0 + b0, a0 * b0, a0 - b0, a0, b0, -ans].where((x) => x != ans).toList(),
      'a${sign > 0 ? '>' : '<'}0이면 ${sign > 0 ? '시작은 시작으로, 끝은 끝으로' : '정의역의 시작이 공역의 끝으로, 끝이 시작으로'} 가.',
      sign > 0
          ? 'f(${nS(x1)})=${nS(lo)}, f(${nS(x2)})=${nS(hi)}를 풀면 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야.'
          : 'f(${nS(x1)})=${nS(hi)}, f(${nS(x2)})=${nS(lo)}를 풀면 a=${nS(a0)}, b=${nS(b0)}이야. $what=${nS(ans)}이야.',
    );
  }
  if (found.length != 2) return null;
  _chk.ok(found.length == 2, true);
  final sums = found.fold<int>(0, (x, y) => x + y.$1 * y.$2);
  return numI(
    r,
    _t3,
    mode,
    'f(x)=ax+b (a≠0)가 정의역 {x|${nS(x1)}≤x≤${nS(x2)}}에서 공역 {y|${nS(lo)}≤y≤${nS(hi)}}로 가는 일대일대응일 때, 가능한 모든 ab의 값의 합은?',
    sums,
    [found[0].$1 * found[0].$2, found[1].$1 * found[1].$2, sums + 1, sums - 1, found[0].$1 * found[0].$2 * found[1].$1 * found[1].$2, -sums],
    'a>0인 경우와 a<0인 경우를 따로 풀어서 더해.',
    'a>0이면 ab=${nS(found.firstWhere((e) => e.$1 > 0).$1 * found.firstWhere((e) => e.$1 > 0).$2)}이고 a<0이면 ab=${nS(found.firstWhere((e) => e.$1 < 0).$1 * found.firstWhere((e) => e.$1 < 0).$2)}야. 합은 ${nS(sums)}이야.',
  );
}

GenItem? _t3AbPos(Random r) => _t3Ab(r, 'ab_pos', 1);
GenItem? _t3AbNeg(Random r) => _t3Ab(r, 'ab_neg', -1);
GenItem? _t3AbBoth(Random r) => _t3Ab(r, 'ab_both', 0);

GenItem? _t3TwoPiece(Random r) {
  final x0 = 0, x1 = rI(r, 4, 7);
  final p1 = rI(r, 1, 2), p2 = p1 + rI(r, 1, 2);
  final ylo = rI(r, -2, 3);
  final q1 = ylo - p1 * x0;
  final t0 = rI(r, 1, x1 - 1), yhi = p1 * t0 + q1 + p2 * (x1 - t0);
  final b0 = yhi - p2 * x1;
  if (b0.abs() > 20) return null;
  final found = <(int, int)>[];
  for (var t = x0 + 1; t < x1; t++) {
    for (var b = -40; b <= 40; b++) {
      if (segsBijective([
        Seg(p1, q1, x0.toDouble(), true, t.toDouble(), true),
        Seg(p2, b, t.toDouble(), false, x1.toDouble(), true),
      ], ylo.toDouble(), true, yhi.toDouble(), true)) {
        found.add((t, b));
      }
    }
  }
  _chk.ok(found.length == 1 && found.first == (t0, b0), true);
  final ask = r.nextBool();
  final ans = ask ? t0 * b0 : t0 + b0;
  return numI(
    r,
    _t3,
    'two_piece',
    'f(x)=${linS(p1, q1)} (${nS(x0)}≤x≤a), f(x)=${p2}x+b (a<x≤$x1)이 정의역 {x|${nS(x0)}≤x≤$x1}에서 공역 {y|${nS(ylo)}≤y≤${nS(yhi)}}로 가는 일대일대응일 때, ${ask ? 'ab' : 'a+b'}의 값을 구하시오. (단, ${nS(x0)}<a<$x1)',
    ans,
    [t0 * b0, t0 + b0, t0, b0, -ans].where((x) => x != ans).toList(),
    '둘째 조각의 끝점이 공역의 끝으로 가고, 경계에서 두 식의 값이 같아야 해.',
    'f($x1)=${nS(yhi)}에서 b=${nS(b0)}이야. 경계에서 ${linS(p1, q1).replaceAll('x', 'a')}=${p2}a${sS(b0)}이니까 a=$t0이야. ${ask ? 'ab' : 'a+b'}=${nS(ans)}이야.',
  );
}

GenItem? _t3FindEnd(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final a0 = s * rI(r, 1, 4), b0 = rI(r, -5, 5), x1 = rI(r, -3, 1);
  final k0 = x1 + rI(r, 2, 5);
  final y1 = a0 * x1 + b0, y2 = a0 * k0 + b0;
  final lo = min(y1, y2), hi = max(y1, y2);
  final found = [
    for (var k = x1 + 1; k <= x1 + 12; k++)
      if (segsBijective([Seg(a0, b0, x1.toDouble(), true, k.toDouble(), true)], lo.toDouble(), true, hi.toDouble(), true)) k,
  ];
  _chk.ok(found.length == 1 && found.first == k0, true);
  return numI(
    r,
    _t3,
    'find_end',
    '함수 f(x)=${linS(a0, b0)}가 정의역 {x|${nS(x1)}≤x≤k}에서 공역 {y|${nS(lo)}≤y≤${nS(hi)}}로 가는 일대일대응일 때, k의 값은?',
    k0,
    [k0 + 1, k0 - 1, -k0, hi, k0 + 2],
    '일대일대응이면 정의역의 끝이 공역의 한쪽 끝으로 가.',
    'f(${nS(x1)})=${nS(y1)}이니까 f(k)=${nS(y2)}이어야 해. ${linS(a0, b0).replaceAll('x', 'k')}=${nS(y2)}에서 k=${nS(k0)}이야.',
  );
}

// ───────── 유형 4. 경계를 어느 조각이 갖는지 ─────────

class _Own {
  _Own(this.c, this.li, this.ri, this.p1, this.q1, this.p2, this.q2);
  final int c;
  final bool li, ri;
  final int p1, q1, p2, q2;
  int get v1 => p1 * c + q1;
  int get v2 => p2 * c + q2;
  bool get fn => (li || ri) && !(li && ri && v1 != v2);
  Seg get left => Seg(p1, q1, -inf, false, c.toDouble(), li);
  Seg get right => Seg(p2, q2, c.toDouble(), ri && !(li && ri), inf, false);
  String get label {
    if (!li && !ri) return 'none';
    if (li && ri && v1 != v2) return 'two';
    if (segsBijectiveR([left, right])) return 'bij';
    if (segsInjective([left, right])) return 'oto_only';
    return 'fn_only';
  }

  String get text =>
      'f(x)=${linS(p1, q1)} (x${li ? '≤' : '<'}${nS(c)}), f(x)=${linS(p2, q2)} (x${ri ? '≥' : '>'}${nS(c)})';
}

_Own? _own(Random r, String want) {
  for (var t = 0; t < 120; t++) {
    final c = rI(r, -3, 4);
    final s = r.nextBool() ? 1 : -1;
    final p1 = s * rI(r, 1, 3);
    final p2 = (r.nextInt(5) == 0 ? -s : s) * rI(r, 1, 3);
    final q1 = rI(r, -6, 6);
    final v1 = p1 * c + q1;
    final eq = r.nextBool();
    final v2 = eq ? v1 : v1 + zI(r, -3, 3);
    final q2 = v2 - p2 * c;
    if (q2.abs() > 12) continue;
    final o = _Own(c, r.nextBool(), r.nextBool(), p1, q1, p2, q2);
    if (p1 == p2 && q1 == q2) continue;
    if (o.label == want) return o;
  }
  return null;
}

String _labelText(String label, int c) => switch (label) {
  'none' => '함수가 아니다. x=${nS(c)}에 대응하는 y값이 없다',
  'two' => '함수가 아니다. x=${nS(c)}에 대응하는 y값이 둘이다',
  'bij' => '일대일대응이다',
  'fn_only' => '함수이지만 일대일함수가 아니다',
  _ => '일대일함수이지만 일대일대응이 아니다',
};

GenItem? _t4OwnerClass(Random r) {
  const labels = ['none', 'two', 'bij', 'fn_only', 'oto_only'];
  final want = pk(r, labels);
  final o = _own(r, want);
  if (o == null) return null;
  return txtI(
    r,
    _t4,
    'owner_class',
    '$_r 대응 ${o.text}에 대한 설명으로 옳은 것은?',
    _labelText(want, o.c),
    [for (final l in labels) if (l != want) _labelText(l, o.c)],
    '경계 x=${nS(o.c)}가 어느 조각에 들어 있는지, 들어 있다면 값이 같은지 먼저 확인해.',
    '${switch (want) {
      'none' => '두 조각이 모두 x=${nS(o.c)}를 포함하지 않아서 y값이 없어.',
      'two' => '두 조각이 모두 x=${nS(o.c)}를 포함하는데 값이 ${nS(o.v1)}과 ${nS(o.v2)}로 달라서 y값이 둘이야.',
      'bij' => '함수이고 기울기의 부호가 같으며 경계의 y값이 같아서 일대일대응이야.',
      'fn_only' => '함수이지만 기울기의 부호가 다르거나 y값이 겹쳐서 일대일이 아니야.',
      _ => '일대일이지만 경계에서 빈틈이 생겨서 치역이 공역을 다 채우지 못해.',
    }}',
  );
}

GenItem? _t4OwnerCount(Random r) {
  final os = <_Own>[];
  for (var i = 0; i < 4; i++) {
    final o = _own(r, pk(r, ['none', 'two', 'bij', 'bij', 'fn_only', 'oto_only']));
    if (o == null) return null;
    os.add(o);
  }
  final cnt = os.where((o) => o.label == 'bij').length;
  const names = ['ㄱ', 'ㄴ', 'ㄷ', 'ㄹ'];
  return numI(
    r,
    _t4,
    'owner_count',
    '$_r 〈보기〉의 대응 중 일대일대응인 것의 개수는?\n${[for (var i = 0; i < 4; i++) '${names[i]}. ${os[i].text}'].join('\n')}',
    cnt,
    [0, 1, 2, 3, 4],
    '먼저 경계가 어느 조각에 들어 있는지 보고 함수인지 확인한 다음, 일대일대응인지 따져.',
    '함수이면서 일대일대응인 대응은 $cnt개야.',
    min: 0,
  );
}

GenItem? _t4OwnerParam(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = rI(r, -2, 3), p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3), q2 = rI(r, -6, 6);
  final k0 = p2 * c + q2 - p1 * c;
  if (k0.abs() > 12) return null;
  final found = <int>[];
  for (var k = -40; k <= 40; k++) {
    final o = _Own(c, true, true, p1, k, p2, q2);
    if (o.fn && o.label == 'bij') found.add(k);
  }
  _chk.ok(found.length == 1 && found.first == k0, true);
  final u = c + rI(r, 1, 3);
  final fu = p2 * u + q2;
  final askF = r.nextBool();
  return numI(
    r,
    _t4,
    'owner_param',
    '$_rf 함수 f(x)=${tS(p1, 'x')}+k (x≤${nS(c)}), f(x)=${linS(p2, q2)} (x≥${nS(c)})가 일대일대응일 때, ${askF ? 'f(${nS(u)})' : '상수 k'}의 값은?',
    askF ? fu : k0,
    [k0, fu, -k0, k0 + 1, k0 - 1, fu + 1, fu - 1].where((x) => x != (askF ? fu : k0)).toList(),
    '양쪽 조각이 모두 x=${nS(c)}를 포함하니까 그 점에서 값이 같아야 함수가 돼.',
    '${nS(p1 * c)}+k=${nS(p2 * c + q2)}에서 k=${nS(k0)}이야. ${askF ? 'f(${nS(u)})=${nS(fu)}이야.' : '두 기울기의 부호가 같아서 일대일대응이야.'}',
  );
}

GenItem? _t4OwnerPick(Random r) {
  final c = rI(r, -3, 4);
  final left = r.nextBool();
  final s = r.nextBool() ? 1 : -1;
  final p1 = s * rI(r, 1, 3), q1 = rI(r, -6, 6), p2 = s * rI(r, 1, 3);
  if (p1 == p2) return null;
  final v = p1 * c + q1;
  final q2 = v - p2 * c;
  if (q2.abs() > 12) return null;
  final good = left ? 'x≥${nS(c)}' : 'x≤${nS(c)}';
  final bads = left
      ? ['x>${nS(c)}', 'x≤${nS(c)}', 'x<${nS(c)}', 'x≥${nS(c + 1)}']
      : ['x<${nS(c)}', 'x≥${nS(c)}', 'x>${nS(c)}', 'x≤${nS(c - 1)}'];
  bool ok(String cond) {
    final m = RegExp(r'x([<>≤≥])(−?\d+)').firstMatch(cond)!;
    final k = int.parse(m[2]!.replaceAll('−', '-'));
    final op = m[1]!;
    final lo = (op == '>' || op == '≥') ? k.toDouble() : -inf;
    final hi = (op == '<' || op == '≤') ? k.toDouble() : inf;
    final inc = op == '≥' || op == '≤';
    final second = Seg(p2, q2, lo, lo.isFinite && inc, hi, hi.isFinite && inc);
    final firstSeg = left
        ? Seg(p1, q1, -inf, false, c.toDouble(), false)
        : Seg(p1, q1, c.toDouble(), false, inf, false);
    final covered = left ? (lo <= c && hi == inf) : (hi >= c && lo == -inf);
    if (!covered) return false;
    final overlap = left ? lo < c : hi > c;
    if (overlap) return false;
    return segsBijectiveR([firstSeg, second]);
  }
  _chk.ok(ok(good) && !bads.any(ok), true);
  return txtI(
    r,
    _t4,
    'owner_pick',
    '$_rf 함수 f(x)=${linS(p1, q1)} (x${left ? '<' : '>'}${nS(c)}), f(x)=${linS(p2, q2)} (□)가 일대일대응이 되도록 하는 □로 알맞은 것은?',
    good,
    bads,
    '왼쪽 조각이 경계를 포함하지 않으니까 나머지 조각이 경계를 가져야 해. 겹치거나 비면 안 돼.',
    '경계 x=${nS(c)}는 ${linS(p1, q1)}에 들어 있지 않으니까 나머지 식이 가져야 해서 □는 $good이야. 경계에서 값이 같아서 일대일대응이야.',
  );
}

// ───────── 유형 5. 실수 전체 두 조각의 상수 결정 ─────────

GenItem? _t5AbRel(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c = rI(r, 1, 3);
  final a0 = s * rI(r, 1, 5), b0 = s * rI(r, 1, 5);
  final q1 = rI(r, -5, 5);
  final q2 = a0 * c + q1 - b0 * c;
  if (q2.abs() > 12) return null;
  if (a0 == b0) return null;
  final rel = a0 + b0;
  final found = <(int, int)>[];
  for (var a = -12; a <= 12; a++) {
    for (var b = -12; b <= 12; b++) {
      if (a != 0 && b != 0 && a + b == rel &&
          segsBijectiveR([Seg(a, q1, -inf, false, c.toDouble(), true), Seg(b, q2, c.toDouble(), false, inf, false)])) {
        found.add((a, b));
      }
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ans = a0 * b0;
  return numI(
    r,
    _t5,
    'ab_rel',
    '$_rf 함수 f(x)=ax${q1 == 0 ? '' : sS(q1)} (x≤$c), f(x)=bx${q2 == 0 ? '' : sS(q2)} (x>$c)가 일대일대응이고 a+b=${nS(rel)}일 때, ab의 값은?',
    ans,
    [-ans, a0 + b0, a0 - b0, ans + 1, ans - 1, a0, b0],
    '경계에서 두 식의 값이 같다는 식과 a+b의 값으로 a, b를 구해.',
    '경계에서 ${nS(c * a0)}${sS(q1)}=${nS(c * b0)}${sS(q2)}이니까 a−b=${nS(a0 - b0)}이야. a+b=${nS(rel)}과 연립하면 a=${nS(a0)}, b=${nS(b0)}이고 ab=${nS(ans)}이야.',
  );
}

GenItem? _t5ThreeConst(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final c1 = rI(r, -2, 0), c2 = c1 + rI(r, 2, 3);
  final p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3), p3 = s * rI(r, 1, 3);
  final q2 = rI(r, -4, 4);
  final a0 = p2 * c1 + q2 - p1 * c1;
  final b0 = p2 * c2 + q2 - p3 * c2;
  if (a0.abs() > 12 || b0.abs() > 12) return null;
  final found = <(int, int)>[];
  for (var a = -20; a <= 20; a++) {
    for (var b = -20; b <= 20; b++) {
      if (segsBijectiveR([
        Seg(p1, a, -inf, false, c1.toDouble(), false),
        Seg(p2, q2, c1.toDouble(), true, c2.toDouble(), false),
        Seg(p3, b, c2.toDouble(), true, inf, false),
      ])) {
        found.add((a, b));
      }
    }
  }
  _chk.ok(found.length == 1 && found.first == (a0, b0), true);
  final ask = r.nextInt(3);
  final what = ['a+b', 'a−b', 'ab'][ask];
  final ans = [a0 + b0, a0 - b0, a0 * b0][ask];
  return numI(
    r,
    _t5,
    'three_const',
    '$_rf 함수 f(x)=${tS(p1, 'x')}+a (x<${nS(c1)}), f(x)=${linS(p2, q2)} (${nS(c1)}≤x<${nS(c2)}), f(x)=${tS(p3, 'x')}+b (x≥${nS(c2)})가 일대일대응일 때, $what의 값은?',
    ans,
    [a0 + b0, a0 - b0, a0 * b0, a0, b0, -ans].where((x) => x != ans).toList(),
    '조각이 셋이면 경계가 둘이야. 경계마다 값이 같아야 해.',
    'x=${nS(c1)}에서 a=${nS(a0)}이고 x=${nS(c2)}에서 b=${nS(b0)}이야. $what=${nS(ans)}이야.',
  );
}

GenItem? _t5FreeCount(Random r) {
  final s = r.nextBool() ? 1 : -1;
  final same = r.nextInt(3) != 0;
  final p1 = s * rI(r, 1, 3), p2 = (same ? s : -s) * rI(r, 1, 3);
  if (p1 == p2) return null;
  final n = rI(r, 3, 8);
  final set = [
    for (var a = -n; a <= n; a++)
      if (segsBijectiveR([Seg(p1, a, -inf, false, 0, false), Seg(p2, a, 0, true, inf, false)])) a,
  ];
  _chk.ok(set.length == (same ? 2 * n + 1 : 0), true);
  return numI(
    r,
    _t5,
    'free_a_count',
    '$_rf 함수 f(x)=${tS(p1, 'x')}+a (x<0), f(x)=${tS(p2, 'x')}+a (x≥0)가 일대일대응이 되도록 하는 정수 a (${nS(-n)}≤a≤$n)의 개수는?',
    set.length,
    [0, 2 * n + 1, n, 2 * n, 2 * n + 2],
    'x=0에서 두 식의 값이 모두 a라서 늘 이어져. 남은 조건은 기울기의 부호야.',
    same ? '기울기의 부호가 같아서 a에 제한이 없어. 정수 a는 ${set.length}개야.' : '기울기의 부호가 달라서 어떤 a도 안 돼. 개수는 0이야.',
    min: 0,
  );
}

GenItem? _t5AbsK(Random r) {
  final m = pk<int>(r, [-4, -3, -2, -1, 1, 2, 3, 4]), t = rI(r, -3, 3), b = rI(r, -3, 4);
  final mm = m.abs();
  final n = mm + rI(r, 2, 6);
  final set = [
    for (var k = -n; k <= n; k++)
      if (segsBijectiveR([
        Seg(k - m, b + m * t, -inf, false, t.toDouble(), false),
        Seg(k + m, b - m * t, t.toDouble(), true, inf, false),
      ]))
        k,
  ];
  _chk.ok(set.length == 2 * (n - mm), true);
  final absTxt = '${m == 1 ? '' : (m == -1 ? '−' : nS(m))}|x${t == 0 ? '' : sS(-t)}|';
  return numI(
    r,
    _t5,
    'abs_k',
    '$_rf 함수 f(x)=$absTxt+kx${b == 0 ? '' : sS(b)}가 일대일대응이 되도록 하는 정수 k (${nS(-n)}≤k≤$n)의 개수는?',
    set.length,
    [set.length + 1, set.length - 1, 2 * n + 1, 2 * (n - mm) + 1, set.length + 2],
    '절댓값을 풀어 두 조각으로 나누면 경계에서 늘 이어져. 두 기울기의 부호가 같으면 돼.',
    '두 기울기 k${sS(m)}, k${sS(-m)}의 부호가 같아야 해서 |k|>$mm이야. 주어진 범위의 정수는 ${set.length}개야.',
    min: 1,
  );
}

GenItem? _t5WhichA(Random r) {
  final pinned = r.nextBool();
  final s = r.nextBool() ? 1 : -1;
  final p1 = s * rI(r, 1, 3), p2 = s * rI(r, 1, 3);
  if (p1 == p2) return null;
  const free = 'a는 임의의 실수이다';
  if (!pinned) {
    final set = [
      for (var a = -30; a <= 30; a++)
        if (segsBijectiveR([Seg(p1, a, -inf, false, 0, false), Seg(p2, a, 0, true, inf, false)])) a,
    ];
    _chk.ok(set.length == 61, true);
    return txtI(
      r,
      _t5,
      'which_a',
      '$_r x<0에서 f(x)=${tS(p1, 'x')}+a, x≥0에서 f(x)=${tS(p2, 'x')}+a가 일대일대응이 되려면 a에 대한 추가 제한이 있는가?',
      free,
      ['a>0', 'a<0', 'a=0일 때만 가능하다', 'a≠0'],
      '경계 x=0에서 두 식의 값이 모두 a인지 확인해.',
      '두 조각이 x=0에서 값 a로 이어지고 기울기의 부호가 같아서 a에 제한이 없어.',
    );
  }
  final c = zI(r, -3, 3), q2 = rI(r, -6, 6);
  final a0 = p2 * c + q2 - p1 * c;
  if (a0 == 0 || a0.abs() > 12) return null;
  final set = [
    for (var a = -40; a <= 40; a++)
      if (segsBijectiveR([Seg(p1, a, -inf, false, c.toDouble(), false), Seg(p2, q2, c.toDouble(), true, inf, false)])) a,
  ];
  _chk.ok(set.length == 1 && set.first == a0, true);
  return txtI(
    r,
    _t5,
    'which_a',
    '$_r x<${nS(c)}에서 f(x)=${tS(p1, 'x')}+a, x≥${nS(c)}에서 f(x)=${linS(p2, q2)}가 일대일대응이 되려면 a에 대한 제한은?',
    'a=${nS(a0)}일 때만 가능하다',
    [free, 'a>${nS(a0)}', 'a<${nS(a0)}', 'a≠${nS(a0)}'],
    '경계 x=${nS(c)}에서 두 식의 값이 같아야 해.',
    '경계에서 ${nS(p1 * c)}+a=${nS(p2 * c + q2)}이니까 a=${nS(a0)}뿐이야.',
  );
}

PracticeItem _fx(String t, String stem, String c, List<String> w, String l, String rt) => advFixed(t, stem, c, w, l, rt);

List<PracticeItem> _fixed() => [
  _fx(_t1, '정의역과 공역이 모두 실수 전체일 때, 일대일대응인 함수는?', 'f(x)=2x (x≤1), f(x)=x+1 (x>1)', ['f(x)=x+1 (x≤1), f(x)=3x (x>1)', 'f(x)=x (x≤2), f(x)=2x−4 (x>2)', 'f(x)=2x+1 (x<1), f(x)=−x+3 (x≥1)', 'f(x)=x−1 (x≤0), f(x)=3 (x>0)'], '기울기의 부호와 경계의 y값을 확인해.', 'f(x)=2x (x≤1), f(x)=x+1 (x>1)은 두 조각이 모두 늘어나고 경계 x=1에서 y값이 2로 같아서 일대일대응이야. 나머지는 빈틈이 생기거나 겹치거나 방향이 반대거나 상수 조각이 있어.'),
  _fx(_t1, '정의역과 공역이 모두 실수 전체일 때, 〈보기〉에서 일대일대응인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=x+3 (x≤1), f(x)=2x+1 (x>1)\nㄴ. f(x)=−x+2 (x<1), f(x)=−2x+3 (x≥1)\nㄷ. f(x)=x−1 (x≤0), f(x)=2x−1 (x>0)', 'ㄴ, ㄷ', ['ㄴ', 'ㄷ', 'ㄱ, ㄴ', 'ㄱ, ㄴ, ㄷ'], '경계의 y값이 같은지 확인해.', 'ㄱ은 경계 y값이 4와 3으로 달라서 3<y≤4가 두 번 나와. ㄴ은 둘 다 줄어들고 경계 y값이 1로 같아. ㄷ은 둘 다 늘어나고 경계 y값이 −1로 같아.'),
  _fx(_t1, '정의역과 공역이 모두 실수 전체일 때, 일대일함수이지만 일대일대응이 아닌 함수는?', 'f(x)=x+1 (x≤1), f(x)=3x (x>1)', ['f(x)=2x (x≤1), f(x)=x+1 (x>1)', 'f(x)=2x+1 (x≤1), f(x)=x (x>1)', 'f(x)=x (x≤1), f(x)=−x+2 (x>1)', 'f(x)=−x+3 (x<1), f(x)=−2x+4 (x≥1)'], '일대일이면서 경계에 빈틈이 있는 것을 찾아.', 'f(x)=x+1 (x≤1), f(x)=3x (x>1)은 늘어나서 일대일이지만 경계 y값이 2와 3으로 달라서 2<y≤3인 값을 갖지 못해. 일대일대응이 아니야.'),
  _fx(_t1, '〈보기〉에서 X에서 Y로의 일대일대응인 것만을 있는 대로 고른 것은?\nㄱ. f(x)=2x, X={x|0≤x≤3}, Y={y|0≤y≤6}\nㄴ. f(x)=−x+2, X={x|−1≤x≤2}, Y={y|0≤y≤3}\nㄷ. f(x)=x+1 (0≤x≤2), f(x)=2x (2<x≤4), X={x|0≤x≤4}, Y={y|1≤y≤7}', 'ㄱ, ㄴ', ['ㄱ', 'ㄴ', 'ㄴ, ㄷ', 'ㄱ, ㄴ, ㄷ'], '정의역의 양 끝이 공역의 양 끝과 대응하는지 확인해.', 'ㄱ은 f(0)=0, f(3)=6으로 양 끝이 대응해. ㄴ은 f(−1)=3, f(2)=0으로 대응해. ㄷ은 y의 범위가 1≤y≤3과 4<y≤8이라서 3<y≤4에 빈틈이 있고 8은 Y에 없어.'),
  _fx(_t2, '정의역과 공역이 모두 실수 전체인 함수 f(x)=x+a (x≤2), f(x)=3x−1 (x>2)가 일대일대응일 때, 상수 a의 값은?', '3', ['5', '−3', '7', '1'], '경계에서 두 식의 값이 같아야 해.', 'x=2에서 오른쪽 식의 값은 5야. 왼쪽 식의 값 2+a가 5여야 하니까 a=3이야. 두 조각 모두 늘어나서 방향도 맞아.'),
  _fx(_t2, '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax+1 (x≤1), f(x)=−2x+b (x>1)가 일대일대응이고 f(3)=−7일 때, a+b의 값은?', '−5', ['5', '−3', '−4', '−1'], 'f(3)으로 b를 먼저 구해.', 'f(3)=−6+b=−7에서 b=−1이야. 경계에서 a+1=−2+b=−3이니까 a=−4야. 둘 다 줄어드는 쪽이라서 맞아. a+b=−5야.'),
  _fx(_t2, '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax+1 (x≤2), f(x)=(a−3)x+7 (x>2)가 일대일대응이 되도록 하는 정수 a (−5≤a≤8)의 개수를 구하시오.', '10', ['5', '9', '11', '14'], '경계의 y값은 a에 상관없이 같아. 기울기의 부호가 같아야 해.', '경계에서 2a+1과 2(a−3)+7이 항상 같아. a(a−3)>0에서 a<0 또는 a>3이야. 정수는 −5~−1의 5개와 4~8의 5개라서 10개야.'),
  _fx(_t2, '정의역과 공역이 모두 실수 전체인 함수 f(x)=ax+1 (x≤2), f(x)=bx−3 (x>2)가 일대일대응이고 b=a+2일 때, 조건을 만족하는 정수 a (−6≤a≤6)의 값을 모두 더하시오.', '3', ['−18', '21', '0', '6'], 'b=a+2를 경계 조건에 넣어 봐.', '경계에서 2a+1=2b−3인데 b=a+2를 넣으면 항상 성립해. 기울기 a와 a+2의 부호가 같으려면 a<−2 또는 a>0이야. −6~−3의 합 −18과 1~6의 합 21을 더하면 3이야.'),
  _fx(_t3, 'f(x)=ax+b (a>0)가 정의역 {x|1≤x≤3}에서 공역 {y|2≤y≤6}로 가는 일대일대응일 때, a+b의 값은?', '2', ['0', '4', '6', '−2'], 'a>0이면 시작은 시작으로, 끝은 끝으로 가.', 'f(1)=2, f(3)=6에서 a=2, b=0이야. a+b=2야.'),
  _fx(_t3, 'f(x)=ax+b (a<0)가 정의역 {x|−2≤x≤1}에서 공역 {y|0≤y≤6}로 가는 일대일대응일 때, ab의 값을 구하시오.', '−4', ['4', '−2', '2', '−6'], 'a<0이면 정의역의 시작이 공역의 끝으로 가.', 'f(−2)=6, f(1)=0에서 a=−2, b=2야. ab=−4야.'),
  _fx(_t3, 'f(x)=ax+b (a≠0)가 정의역 {x|−1≤x≤2}에서 공역 {y|1≤y≤7}로 가는 일대일대응일 때, 가능한 모든 ab의 값의 합은?', '−4', ['6', '−10', '−60', '16'], 'a>0인 경우와 a<0인 경우를 따로 풀어.', 'a>0이면 a=2, b=3이고 ab=6이야. a<0이면 a=−2, b=5이고 ab=−10이야. 합은 −4야.'),
  _fx(_t3, 'f(x)=x+1 (0≤x≤a), f(x)=2x+b (a<x≤6)이 정의역 {x|0≤x≤6}에서 공역 {y|1≤y≤9}로 가는 일대일대응일 때, ab의 값을 구하시오. (단, 0<a<6)', '−12', ['12', '−4', '8', '−8'], '끝점이 공역의 끝으로 가고 경계에서 값이 같아야 해.', 'f(6)=12+b=9에서 b=−3이야. 경계에서 a+1=2a−3이니까 a=4야. ab=−12야.'),
  _fx(_t4, '두 일차 조각을 이을 때 경계 x=c를 양쪽 식에 모두 등호로 넣으면 생기는 문제로 옳은 것은?', '한 x에 y값이 둘이 되어 함수가 깨질 수 있다', ['아무 문제 없다', '항상 일대일대응이 된다', '치역이 넓어진다', '정의역이 줄어든다'], '같은 x에 두 식을 쓰면 값이 같은지 확인해야 해.', '같은 x에 두 식을 쓰면 함수 정의에 어긋날 수 있어.'),
  _fx(_t5, 'x<0에서 f(x)=x+a, x≥0에서 f(x)=2x+a가 실수 전체에서 일대일대응이 되려면 a에 대한 추가 제한이 있는가?', 'a는 임의의 실수이다', ['a>0', 'a<0', 'a=0일 때만 가능하다', 'a≠0'], '경계 x=0에서 두 식의 값을 비교해.', '두 조각이 x=0에서 값 a로 이어지고 기울기가 모두 양수라서 전체에서 순증가하고 치역이 실수 전체야.'),
];

AdvUnit buildUnit251() => AdvUnit(
  levelId: 'H-FN-25-1',
  title: '일대일대응과 일차함수의 관계 [심화]',
  groupLabel: '일대일대응과 일차함수 심화',
  tail: '경계의 y값이 같아서 빈틈도 겹침도 없고 기울기의 부호가 같으면 일대일대응이야.',
  check: _chk,
  fixed: _fixed(),
  defs: [
    AdvTypeDef(_t1, '일대일대응인지 판정하기', {
      'pick_second': _t1PickSecond,
      'view_bij': _t1ViewBij,
      'count_oto_only': _t1CountOtoOnly,
      'count_bij': _t1CountBij,
      'interval_view': _t1IntervalView,
    }),
    AdvTypeDef(_t2, '일대일대응이 되도록 하는 상수 구하기 (실수 전체)', {
      'join_a': _t2JoinA,
      'two_unknown': _t2TwoUnknown,
      'count_a': _t2CountA,
      'range_text': _t2RangeText,
      'sum_a': _t2SumA,
    }),
    AdvTypeDef(_t3, '정의역과 공역이 구간인 일대일대응', {
      'ab_pos': _t3AbPos,
      'ab_neg': _t3AbNeg,
      'ab_both': _t3AbBoth,
      'two_piece': _t3TwoPiece,
      'find_end': _t3FindEnd,
    }),
    AdvTypeDef(_t4, '경계를 어느 조각이 갖는지', {
      'owner_class': _t4OwnerClass,
      'owner_count': _t4OwnerCount,
      'owner_param': _t4OwnerParam,
      'owner_pick': _t4OwnerPick,
    }),
    AdvTypeDef(_t5, '실수 전체 두 조각의 상수 결정', {
      'ab_rel': _t5AbRel,
      'three_const': _t5ThreeConst,
      'free_a_count': _t5FreeCount,
      'abs_k': _t5AbsK,
      'which_a': _t5WhichA,
    }),
  ],
);