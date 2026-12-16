/// 중3 2학기 — 삼각비(삼각비의 뜻, 삼각비로 변의 길이 구하기, 특수각의 삼각비 · 0°와 90°, 삼각비의 활용) (중3 과정 grade 9).
///
/// 개념 화면은 docs/elementary_concepts/m3-trig.md 에서 읽고 연습 단계만 여기서 만든다.
/// 2022 개정 [9수03-16] · [9수03-17]. 삼각비 사이의 관계(sin^{2} + cos^{2} = 1 등)는 다루지 않고,
/// 삼각비의 값은 0°~90° 만, 값은 깔끔한 것(특수각 · 피타고라스 수 3-4-5 등)만 쓴다. 삼각비표 · 어림값은 쓰지 않는다.
/// 높이 · 밑변은 늘 「기준각과 마주 보는 변 = 높이, 기준각을 낀 빗변 아닌 변 = 밑변」으로 가르치고,
/// 그림을 90°씩 돌리고 뒤집어 높이가 늘 세로에 있지 않게 한다. 넓이(½ab sin C)는 응용 트리에서 다룬다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid2_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_geo3_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_poly_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _c = ElemStageKind.compute;
const _names = ['ABC', 'DEF', 'PQT'];
const _fs = ['sin', 'cos', 'tan'];

/// 직각삼각형: 이름 [names](세 글자), 직각 꼭짓점 [r], 나머지 [p] · [q], 변 [r][p] = [lp], [r][q] = [lq].
class _Rt {
  _Rt(this.names, this.r, this.p, this.q, this.lp, this.lq);

  /// 이름 세 글자 중 [ri] 번째를 직각으로, 나머지 두 점에 길이를 준다.
  factory _Rt.of(String names, int ri, int lp, int lq) {
    final ch = names.split('');
    final r = ch.removeAt(ri);
    return _Rt(names, r, ch[0], ch[1], lp, lq);
  }

  final String names, r, p, q;
  final int lp, lq;

  int get hyp => sqrt(lp * lp + lq * lq).round();
  String get hypSeg => sg(p, q);
  String get other1 => p;
  String get other2 => q;
  String opp(String x) => x == p ? sg(r, q) : sg(r, p);
  String adj(String x) => x == p ? sg(r, p) : sg(r, q);
  int oppLen(String x) => x == p ? lq : lp;
  int adjLen(String x) => x == p ? lp : lq;
  String otherAcute(String x) => x == p ? q : p;
  String get head => '∠$r = 90°인 직각삼각형 $names';

  /// 기준각 [x] 의 삼각비 [f] (분자, 분모).
  (int, int) ratio(String f, String x) => switch (f) {
        'sin' => (oppLen(x), hyp),
        'cos' => (adjLen(x), hyp),
        _ => (oppLen(x), adjLen(x)),
      };

  /// 기준각 [x] 의 삼각비 [f] 를 변 이름으로: {BC/AB}.
  String ratioSeg(String f, String x) => switch (f) {
        'sin' => '{${opp(x)}/$hypSeg}',
        'cos' => '{${adj(x)}/$hypSeg}',
        _ => '{${opp(x)}/${adj(x)}}',
      };

  int lenOf(String seg) => seg == hypSeg ? hyp : (seg == sg(r, p) ? lp : lq);

  /// 그림(직각 표시, 기준각 [mark] 에 호, 변 글자 [side]). 모양은 [seed] 로 정한다.
  ElemGeoFigure fig(int seed, {String? mark, Map<String, String> side = const {}}) {
    final pts = rightPts(r, p, q, lp, lq, seed % 8);
    return geoFig(pts,
        poly: '$r$p$q',
        right: ['$p$r$q'],
        ang: [if (mark != null) ('$r$mark${otherAcute(mark)}', '')],
        side: [for (final e in side.entries) (e.key, e.value)]);
  }
}

/// 분수 글 {n/d}(약분되면 = 기약분수까지).
String _fr(int n, int d) {
  final g = gcdInt(n, d);
  return g == 1 ? '{$n/$d}' : '{$n/$d} = ${ratS(n, d)}';
}

/// 피타고라스 수 하나를 [k] 배, 두 다리 순서를 섞어서.
(int, int, int) _triple(Random r, {int maxK = 3, int maxHyp = 40}) {
  while (true) {
    final (a, b, c) = pyTriples[r.nextInt(pyTriples.length)];
    final k = rnd(r, 1, maxK);
    if (c * k > maxHyp) continue;
    return r.nextBool() ? (a * k, b * k, c * k) : (b * k, a * k, c * k);
  }
}

String _role(_Rt t, String x) => '∠${eul(x)} 기준각으로 하면 빗변은 ${t.hypSeg}, 높이(∠$x와 마주 보는 변)는 ${t.opp(x)}, 밑변(∠$x를 낀 변)은 ${yo(t.adj(x))}';

// ───────────────────────── 01 삼각비의 뜻 ─────────────────────────

final ElemTree _m3Tg1 = manuscriptTree(
  id: '중3-삼각비-01',
  title: '삼각비의 뜻',
  codes: const ['9수03-16'],
  summary: '∠C = 90°인 직각삼각형 ABC에서 기준각 A와 마주 보는 변을 높이, A를 낀 빗변이 아닌 변을 밑변이라 하면 '
      'sin A = {높이/빗변}, cos A = {밑변/빗변}, tan A = {높이/밑변}이에요. 기준각이 바뀌면 높이와 밑변도 바뀌고, 닮은 직각삼각형에서는 삼각비가 같아요.',
  legacy: const ['M-GEO-37'],
  stages: [
    stage('중3-삼각비-01', 'compute', _c, '높이 · 밑변 · 빗변과 삼각비', 20, 'M3-TRG-01-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final (a, b, _) = _triple(r);
            final t = _Rt.of(_names[r.nextInt(3)], 2, a, b);
            final x = r.nextBool() ? t.p : t.q, f = _fs[r.nextInt(3)];
            final (n, d) = t.ratio(f, x);
            final pr = '${t.head}에서 ${t.hypSeg} = ${t.hyp} cm, ${sg(t.r, t.p)} = ${t.lp} cm, ${sg(t.r, t.q)} = ${t.lq} cm일 때, $f $x의 값은?';
            return strQ(pr, ratTyped(n, d), '${_role(t, x)}. $f $x = ${t.ratioSeg(f, x)} = ${_fr(n, d)}',
                figure: t.fig(textSeed(pr), mark: x, side: {t.hypSeg: cm(t.hyp), sg(t.r, t.p): cm(t.lp), sg(t.r, t.q): cm(t.lq)}));
          case 1:
            final t = _Rt.of(_names[r.nextInt(3)], r.nextInt(3), 3, 4);
            final x = r.nextBool() ? t.p : t.q;
            final hi = r.nextBool();
            final ans = hi ? t.opp(x) : t.adj(x);
            final pr = '${t.head}에서 ∠${eul(x)} 기준각으로 할 때, ${hi ? '높이는' : '밑변은'}?';
            return midChoiceQ(r, pr, ans, [t.hypSeg, hi ? t.adj(x) : t.opp(x)],
                '${_role(t, x)}. 높이는 그림에서 위쪽에 있는 변이 아니라 기준각과 마주 보는 변이에요',
                figure: t.fig(textSeed(pr), mark: x));
          case 2:
            final t = _Rt.of(_names[r.nextInt(3)], r.nextInt(3), 3, 4);
            final x = r.nextBool() ? t.p : t.q, f = _fs[r.nextInt(3)];
            final ans = t.ratioSeg(f, x);
            final ws = {
              for (final g in _fs) t.ratioSeg(g, x),
              for (final g in _fs) t.ratioSeg(g, t.otherAcute(x)),
            }..remove(ans);
            final pr = '${t.head}에서 $f $x를 나타내는 것은?';
            return midChoiceQ(r, pr, ans, ws.toList()..shuffle(r), '${_role(t, x)}. 그래서 $f $x = $ans',
                figure: t.fig(textSeed(pr), mark: x));
          default:
            final (a, b, c) = _triple(r);
            final t = _Rt.of(_names[r.nextInt(3)], 2, a, b);
            final x = r.nextBool() ? t.p : t.q, f = _fs[r.nextInt(3)];
            // 구할 삼각비에 들어가는 변 하나를 감춘다.
            final need = switch (f) { 'sin' => [t.opp(x), t.hypSeg], 'cos' => [t.adj(x), t.hypSeg], _ => [t.opp(x), t.adj(x)] };
            final hide = need[r.nextInt(2)];
            final shown = [t.hypSeg, sg(t.r, t.p), sg(t.r, t.q)].where((s) => s != hide).toList();
            final (n, d) = t.ratio(f, x);
            final hl = t.lenOf(hide);
            final why = hide == t.hypSeg
                ? '$hide^{2} = ${shown[0]}^{2} + ${shown[1]}^{2} = ${t.lenOf(shown[0]) * t.lenOf(shown[0])} + ${t.lenOf(shown[1]) * t.lenOf(shown[1])} = ${hl * hl}이니까 $hide = $hl'
                : '$hide^{2} = ${t.hypSeg}^{2} − ${[for (final s in shown) if (s != t.hypSeg) s].first}^{2} = ${c * c} − ${pow(t.lenOf([for (final s in shown) if (s != t.hypSeg) s].first), 2)} = ${hl * hl}이니까 $hide = $hl';
            final pr = '${t.head}에서 ${shown[0]} = ${t.lenOf(shown[0])} cm, ${shown[1]} = ${t.lenOf(shown[1])} cm일 때, $f $x의 값은?';
            return strQ(pr, ratTyped(n, d), '$why. $f $x = ${t.ratioSeg(f, x)} = ${_fr(n, d)}',
                figure: t.fig(textSeed(pr), mark: x, side: {for (final s in shown) s: cm(t.lenOf(s))}));
        }
      }
    }),
    stage('중3-삼각비-01', 'compute2', _c, '한 삼각비로 다른 삼각비 · 닮음', 20, 'M3-TRG-01-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
          case 3:
            // 삼각비 하나가 주어지면 그 비를 변으로 가진 직각삼각형을 그려 나머지를 구한다.
            final (a, b, c) = pyTriples[r.nextInt(pyTriples.length)];
            final swap = r.nextBool();
            final t = _Rt.of(_names[r.nextInt(3)], 2, swap ? a : b, swap ? b : a);
            final x = r.nextBool() ? t.p : t.q;
            final f1 = i % 4 == 3 ? 'tan' : (r.nextBool() ? 'sin' : 'cos');
            final f2 = (_fs.toList()..remove(f1))[r.nextInt(2)];
            final (n1, d1) = t.ratio(f1, x);
            final (n2, d2) = t.ratio(f2, x);
            final known = switch (f1) { 'sin' => [t.opp(x), t.hypSeg], 'cos' => [t.adj(x), t.hypSeg], _ => [t.opp(x), t.adj(x)] };
            final third = [t.hypSeg, t.opp(x), t.adj(x)].firstWhere((s) => !known.contains(s));
            final pr = '${t.head}에서 $f1 $x = ${ratS(n1, d1)}일 때, $f2 $x의 값은?';
            return strQ(pr, ratTyped(n2, d2),
                '$f1 $x = ${t.ratioSeg(f1, x)} = ${ratS(n1, d1)}이니까 ${known[0]} = $n1, ${known[1]} = ${ig('$d1')} 되는 직각삼각형을 그려요. 피타고라스 정리로 $third = ${t.lenOf(third)}. 그래서 $f2 $x = ${t.ratioSeg(f2, x)} = ${ratS(n2, d2)}',
                figure: t.fig(textSeed(pr), mark: x, side: {known[0]: '$n1', known[1]: '$d1'}));
          case 1:
            // 직각삼각형 ABC 의 빗변에 내린 수선 CH: ∠BCH = ∠A, ∠ACH = ∠B.
            final (a, b, c) = _triple(r, maxK: 2, maxHyp: 34);
            final toA = r.nextBool();
            final f = _fs[r.nextInt(3)];
            // BC = a, AC = b, AB = c. ∠BCH = ∠A, ∠ACH = ∠B.
            final (n, d) = switch (f) {
              'sin' => toA ? (a, c) : (b, c),
              'cos' => toA ? (b, c) : (a, c),
              _ => toA ? (a, b) : (b, a),
            };
            final give = [('AB', c), ('BC', a), ('AC', b)]..shuffle(r);
            final g2 = give.take(2).toList()..sort((p, q) => p.$1.compareTo(q.$1));
            final ang = toA ? 'BCH' : 'ACH';
            final eq = toA ? 'A' : 'B';
            final pts = <String, GeoPt>{'C': (0, 0), 'B': (a.toDouble(), 0), 'A': (0, b.toDouble())};
            final hx = a * b * b / (c * c), hy = a * a * b / (c * c);
            pts['H'] = (hx, hy);
            final pr = '∠C = 90°인 직각삼각형 ABC에서 CH ⊥ AB이고 ${g2[0].$1} = ${g2[0].$2} cm, ${g2[1].$1} = ${g2[1].$2} cm예요. ∠$ang = x일 때, $f x의 값은?';
            final rot = textSeed(pr) % 4 * 90;
            return strQ(pr, ratTyped(n, d),
                '∠$ang = 90° − ∠${toA ? 'B' : 'A'} = ∠${yo(eq)}. 그래서 $f x = $f $eq이고, 피타고라스 정리로 세 변은 AB = $c, BC = $a, AC = ${yo('$b')}. $f $eq = ${_fr(n, d)}',
                figure: geoFig({for (final e in pts.entries) e.key: gRot(e.value, rot)},
                    poly: 'ABC', seg: const ['CH'], right: const ['ACB', 'CHB'], ang: [('${toA ? 'B' : 'A'}CH', 'x')], side: [for (final (s, v) in g2) (s, cm(v))]));
          default:
            final (a, b, _) = _triple(r);
            final ri = r.nextInt(2);
            final t = _Rt.of(_names[r.nextInt(3)], ri, a, b);
            final x = r.nextBool() ? t.p : t.q, f = _fs[r.nextInt(3)];
            final (n, d) = t.ratio(f, x);
            final pr = '${t.head}에서 ${t.hypSeg} = ${t.hyp} cm, ${sg(t.r, t.p)} = ${t.lp} cm, ${sg(t.r, t.q)} = ${t.lq} cm일 때, $f $x의 값은?';
            return strQ(pr, ratTyped(n, d), '직각은 ∠${yo(t.r)}. ${_role(t, x)}. $f $x = ${t.ratioSeg(f, x)} = ${_fr(n, d)}',
                figure: t.fig(textSeed(pr), mark: x, side: {t.hypSeg: cm(t.hyp), sg(t.r, t.p): cm(t.lp), sg(t.r, t.q): cm(t.lq)}));
        }
      }
    }),
  ],
);

// ───────────────────────── 02 삼각비로 변의 길이 구하기 ─────────────────────────

/// AH 를 한 변으로 하는 피타고라스 수의 다른 변들(AH^{2} + HC^{2} 이 제곱수).
List<int> _partners(int h) => [for (var x = 1; x <= 40; x++) if (isSq(h * h + x * x)) x];

final ElemTree _m3Tg2 = manuscriptTree(
  id: '중3-삼각비-02',
  title: '삼각비로 변의 길이 구하기',
  codes: const ['9수03-16'],
  summary: '직각삼각형에서 한 변의 길이와 삼각비 하나를 알면 나머지 변의 길이를 구할 수 있어요. '
      'sin A = {높이/빗변}이면 높이 = 빗변 × sin A, cos A = {밑변/빗변}이면 밑변 = 빗변 × cos A, tan A = {높이/밑변}이면 높이 = 밑변 × tan A예요.',
  legacy: const ['M-GEO-38'],
  stages: [
    stage('중3-삼각비-02', 'compute', _c, '빗변 · 높이 · 밑변 구하기', 20, 'M3-TRG-02-C', (r, i) {
      while (true) {
        final (a0, b0, c0) = pyTriples[r.nextInt(pyTriples.length)];
        final k = rnd(r, 1, 3);
        if (c0 * k > 60) continue;
        final swap = r.nextBool();
        final (a, b) = swap ? (a0, b0) : (b0, a0);
        switch (i % 4) {
          case 0:
            final t = _Rt.of(_names[r.nextInt(3)], 2, a * k, b * k);
            final x = r.nextBool() ? t.p : t.q, f = r.nextBool() ? 'sin' : 'cos';
            final (n, d) = t.ratio(f, x);
            final seg = f == 'sin' ? t.opp(x) : t.adj(x);
            final pr = '${t.head}에서 ${t.hypSeg} = ${t.hyp} cm이고 $f $x = ${ratS(n, d)}일 때, $seg의 길이는 몇 cm일까요?';
            return numQ(pr, t.lenOf(seg),
                '$f $x = ${t.ratioSeg(f, x)}이니까 $seg = ${t.hypSeg} × $f $x = ${t.hyp} × ${ratS(n, d)} = ${t.lenOf(seg)}',
                figure: t.fig(textSeed(pr), mark: x, side: {t.hypSeg: cm(t.hyp), seg: '?'}));
          case 1:
            final t = _Rt.of(_names[r.nextInt(3)], 2, a * k, b * k);
            final x = r.nextBool() ? t.p : t.q;
            final (n, d) = t.ratio('tan', x);
            final giveAdj = r.nextBool();
            final give = giveAdj ? t.adj(x) : t.opp(x), ask = giveAdj ? t.opp(x) : t.adj(x);
            final pr = '${t.head}에서 $give = ${t.lenOf(give)} cm이고 tan $x = ${ratS(n, d)}일 때, $ask의 길이는 몇 cm일까요?';
            return numQ(pr, t.lenOf(ask),
                giveAdj
                    ? 'tan $x = ${t.ratioSeg('tan', x)}이니까 $ask = $give × tan $x = ${t.lenOf(give)} × ${ratS(n, d)} = ${t.lenOf(ask)}'
                    : 'tan $x = ${t.ratioSeg('tan', x)}이니까 ${t.lenOf(give)} = $ask × ${ratS(n, d)}, $ask = ${t.lenOf(ask)}',
                figure: t.fig(textSeed(pr), mark: x, side: {give: cm(t.lenOf(give)), ask: '?'}));
          case 2:
            final t = _Rt.of(_names[r.nextInt(3)], 2, a * k, b * k);
            final x = r.nextBool() ? t.p : t.q, f = r.nextBool() ? 'sin' : 'cos';
            final (n, d) = t.ratio(f, x);
            final give = f == 'sin' ? t.opp(x) : t.adj(x);
            final pr = '${t.head}에서 $give = ${t.lenOf(give)} cm이고 $f $x = ${ratS(n, d)}일 때, ${t.hypSeg}의 길이는 몇 cm일까요?';
            return numQ(pr, t.hyp,
                '$f $x = ${t.ratioSeg(f, x)}이니까 ${t.lenOf(give)} = ${t.hypSeg} × ${ratS(n, d)}, ${t.hypSeg} = ${t.lenOf(give)} ÷ ${ratS(n, d)} = ${t.hyp}',
                figure: t.fig(textSeed(pr), mark: x, side: {give: cm(t.lenOf(give)), t.hypSeg: '?'}));
          default:
            // 직각이 어느 꼭짓점이든: 기준각과 마주 보는 변이 높이.
            final t = _Rt.of(_names[r.nextInt(3)], r.nextInt(2), a * k, b * k);
            final y = r.nextBool() ? t.p : t.q, f = r.nextBool() ? 'sin' : 'cos';
            final (n, d) = t.ratio(f, y);
            final seg = f == 'sin' ? t.opp(y) : t.adj(y);
            final pr = '그림의 직각삼각형 ${t.names}에서 ${t.hypSeg} = ${t.hyp} cm, $f $y = ${ratS(n, d)}일 때, x의 값은?';
            return numQ(pr, t.lenOf(seg),
                '직각은 ∠${yo(t.r)}. ∠$y의 ${f == 'sin' ? '높이(마주 보는 변)' : '밑변(낀 변)'}가 x이니까 x = ${t.hyp} × ${ratS(n, d)} = ${t.lenOf(seg)}',
                figure: t.fig(textSeed(pr), mark: y, side: {t.hypSeg: cm(t.hyp), seg: 'x cm'}));
        }
      }
    }),
    stage('중3-삼각비-02', 'compute2', _c, '두 번 구하기 · 둘레 · 수선', 20, 'M3-TRG-02-C2', (r, i) {
      while (true) {
        final (a0, b0, c0) = pyTriples[r.nextInt(pyTriples.length)];
        final k = rnd(r, 1, 3);
        if (c0 * k > 60) continue;
        final swap = r.nextBool();
        final (a, b) = swap ? (a0, b0) : (b0, a0);
        switch (i % 4) {
          case 0:
            final t = _Rt.of(_names[r.nextInt(3)], r.nextInt(3), a * k, b * k);
            final x = r.nextBool() ? t.p : t.q, f = r.nextBool() ? 'sin' : 'cos';
            final (n, d) = t.ratio(f, x);
            final first = f == 'sin' ? t.opp(x) : t.adj(x), ask = f == 'sin' ? t.adj(x) : t.opp(x);
            final fl = t.lenOf(first), al = t.lenOf(ask);
            final pr = '${t.head}에서 ${t.hypSeg} = ${t.hyp} cm이고 $f $x = ${ratS(n, d)}일 때, $ask의 길이는 몇 cm일까요?';
            return numQ(pr, al,
                '$first = ${t.hyp} × ${ratS(n, d)} = ${yo('$fl')}. $ask^{2} = ${t.hyp}^{2} − $fl^{2} = ${al * al}이니까 $ask = $al',
                figure: t.fig(textSeed(pr), mark: x, side: {t.hypSeg: cm(t.hyp), ask: '?'}));
          case 1:
            // △ABC 에서 AH ⊥ BC: AB 와 sin B 로 AH · BH, AH 와 AC 로 HC.
            final m = rnd(r, 1, 2);
            final ah = a0 * m, bh = b0 * m, ab = c0 * m;
            final ps = _partners(ah);
            if (ps.isEmpty) continue;
            final hc = ps[r.nextInt(ps.length)];
            final ac = isqrt(ah * ah + hc * hc);
            if (ab > 60 || ac > 60) continue;
            final pr = '△ABC에서 AH ⊥ BC이고 AB = $ab cm, AC = $ac cm, sin B = ${ratS(a0, c0)}일 때, BC의 길이는 몇 cm일까요?';
            final pts = <String, GeoPt>{'B': (0, 0), 'H': (bh.toDouble(), 0), 'C': ((bh + hc).toDouble(), 0), 'A': (bh.toDouble(), ah.toDouble())};
            return numQ(pr, bh + hc,
                'AH = AB × sin B = $ab × ${ratS(a0, c0)} = ${yo('$ah')}. 피타고라스 정리로 BH = $bh, HC = ${yo('$hc')}. BC = $bh + $hc = ${bh + hc}',
                figure: geoFig(pts, poly: 'ABC', seg: const ['AH'], right: const ['AHC'], ang: const [('ABC', '')], side: [('AB', cm(ab)), ('AC', cm(ac))]));
          case 2:
            final t = _Rt.of(_names[r.nextInt(3)], r.nextInt(3), a * k, b * k);
            final x = r.nextBool() ? t.p : t.q, f = r.nextBool() ? 'sin' : 'cos';
            final (n, d) = t.ratio(f, x);
            final per = t.lp + t.lq + t.hyp;
            final pr = '${t.head}에서 ${t.hypSeg} = ${t.hyp} cm이고 $f $x = ${ratS(n, d)}일 때, 삼각형의 둘레의 길이는 몇 cm일까요?';
            return numQ(pr, per,
                '${f == 'sin' ? t.opp(x) : t.adj(x)} = ${t.hyp} × ${ratS(n, d)} = ${f == 'sin' ? t.oppLen(x) : t.adjLen(x)}, 피타고라스 정리로 나머지 변은 ${f == 'sin' ? t.adjLen(x) : t.oppLen(x)}. 둘레는 ${t.hyp} + ${t.lp} + ${t.lq} = $per',
                figure: t.fig(textSeed(pr), mark: x, side: {t.hypSeg: cm(t.hyp)}));
          default:
            final t = _Rt.of(_names[r.nextInt(3)], r.nextInt(3), a * k, b * k);
            final x = r.nextBool() ? t.p : t.q;
            final (n, d) = t.ratio('tan', x);
            final askOpp = r.nextBool();
            final ask = askOpp ? t.opp(x) : t.adj(x);
            final pr = '${t.head}에서 ${t.hypSeg} = ${t.hyp} cm이고 tan $x = ${ratS(n, d)}일 때, $ask의 길이는 몇 cm일까요?';
            final g = gcdInt(n, d);
            final n1 = n ~/ g, d1 = d ~/ g, c1 = isqrt(n1 * n1 + d1 * d1), kk = t.hyp ~/ c1;
            return numQ(pr, t.lenOf(ask),
                'tan $x = ${ratS(n, d)}이니까 ${t.opp(x)} = ${n1}k, ${t.adj(x)} = ${d1}k로 놓으면 ${t.hypSeg} = ${c1}k = ${t.hyp}, k = ${yo('$kk')}. 그래서 $ask = ${t.lenOf(ask)}',
                figure: t.fig(textSeed(pr), mark: x, side: {t.hypSeg: cm(t.hyp), ask: '?'}));
        }
      }
    }),
  ],
);

// ───────────────────────── 03 특수각의 삼각비 ─────────────────────────

const _vals = ['0', '{1/2}', '{√{2}/2}', '{√{3}/2}', '1', '{√{3}/3}', '√{3}'];

/// 삼각비 하나: (글, 값). [deg] 가 0 · 90 이면 0°와 90°.
(String, Surd) _term(String f, int deg) => ('$f $deg°', Surd.trig(f, deg)!);

/// 계산식 하나(값이 유리수인 것만). [edge] 면 0° 또는 90° 가 들어간다.
(String, Surd)? _expr(Random r, {bool edge = false}) {
  const degs = [30, 45, 60];
  (String, Surd) any({bool allowEdge = false}) {
    while (true) {
      final f = _fs[r.nextInt(3)];
      final d = allowEdge && r.nextBool() ? (r.nextBool() ? 0 : 90) : degs[r.nextInt(3)];
      if (f == 'tan' && d == 90) continue;
      return _term(f, d);
    }
  }

  final t1 = edge ? (() {
    while (true) {
      final f = _fs[r.nextInt(3)], d = r.nextBool() ? 0 : 90;
      if (f == 'tan' && d == 90) continue;
      return _term(f, d);
    }
  })() : any();
  final t2 = any(allowEdge: edge), t3 = any();
  final k = rnd(r, 2, 4);
  final (String, Surd) e = switch (r.nextInt(5)) {
    0 => ('${t1.$1} + ${t2.$1}', t1.$2 + t2.$2),
    1 => ('${t1.$1} − ${t2.$1}', t1.$2 - t2.$2),
    2 => ('${t1.$1} × ${t2.$1}', t1.$2 * t2.$2),
    3 => ('$k ${t1.$1} + ${t2.$1}', t1.$2.scale(k) + t2.$2),
    _ => ('${t1.$1} × ${t2.$1} + ${t3.$1}', t1.$2 * t2.$2 + t3.$2),
  };
  if (!e.$2.isRational) return null;
  // 같은 항끼리 더하거나 빼는 식(tan 60° − tan 60°)은 내지 않는다.
  if (t1.$1 == t2.$1 && !e.$1.contains('×')) return null;
  final (n, d) = e.$2.rational;
  if (n.abs() > 30 || d > 12) return null;
  return e;
}

/// 특수각으로 그린 직각삼각형: 직각 [r], 기준각 [p] = [deg]°, 빗변 [h].
ElemGeoFigure _special(String r, String p, String q, double h, int deg, int seed, {Map<String, String> side = const {}, bool showAngle = true}) {
  final pts = rightPts(r, p, q, h * cos(deg * geoDeg), h * sin(deg * geoDeg), seed % 8);
  return geoFig(pts,
      poly: '$r$p$q', right: ['$p$r$q'], ang: [if (showAngle) ('$r$p$q', '$deg°')], side: [for (final e in side.entries) (e.key, e.value)]);
}

final ElemTree _m3Tg3 = manuscriptTree(
  id: '중3-삼각비-03',
  title: '특수각의 삼각비',
  codes: const ['9수03-16'],
  summary: '30°, 45°, 60°의 삼각비는 정삼각형을 반으로 나눈 직각삼각형(세 변의 비 1 : √{3} : 2)과 직각이등변삼각형(1 : 1 : √{2})에서 구해요. '
      'sin 30° = cos 60° = {1/2}, sin 45° = cos 45° = {√{2}/2}, tan 45° = 1, tan 60° = √{3}이에요. 0°와 90°에서는 sin 0° = 0, cos 0° = 1, sin 90° = 1, cos 90° = 0, tan 0° = 0이고 tan 90°의 값은 정할 수 없어요.',
  legacy: const ['M-GEO-77', 'M-GEO-36'],
  stages: [
    stage('중3-삼각비-03', 'compute', _c, '특수각 · 0° · 90°의 삼각비 값', 20, 'M3-TRG-03-C', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            final f = _fs[r.nextInt(3)];
            final d = const [0, 30, 45, 60, 90][r.nextInt(5)];
            if (f == 'tan' && d == 90) continue;
            if (i % 8 < 4) {
              final ans = trigText[f]![d]!;
              return midChoiceQ(r, '$f $d°의 값은?', ans, (_vals.toList()..remove(ans))..shuffle(r),
                  d == 0 || d == 90 ? '반지름이 1인 사분원에서 $d°일 때 높이(sin)는 ${trigText['sin']![d]}, 밑변(cos)은 ${trigText['cos']![d]}이에요. 그래서 $f $d° = $ans' : '특수각의 삼각비 표에서 $f $d° = $ans');
            }
            final ans = '$f $d°';
            final v = trigText[f]![d]!;
            final ws = <String>[
              for (final g in _fs)
                for (final e in const [0, 30, 45, 60, 90])
                  if (!(g == 'tan' && e == 90) && trigText[g]![e] != v) '$g $e°',
            ]..shuffle(r);
            return midChoiceQ(r, '다음 중 값이 $v인 것은?', ans, ws, '$ans = ${yo(v)}');
          case 1:
          case 3:
            final e = _expr(r, edge: i % 4 == 3);
            if (e == null) continue;
            final (n, d) = e.$2.rational;
            return strQ('${e.$1}의 값은?', ratTyped(n, d), '${e.$1} = ${ratS(n, d)}${i % 4 == 3 ? ' (0°와 90°의 값을 넣어 계산)' : ''}');
          default:
            final f = _fs[r.nextInt(3)];
            final x = const [30, 45, 60][r.nextInt(3)];
            final shift = r.nextInt(3) == 0 ? 0 : const [5, 10, 15, 20][r.nextInt(4)] * (r.nextBool() ? 1 : -1);
            final arg = x + shift;
            if (arg != 30 && arg != 45 && arg != 60) continue;
            final v = trigText[f]![arg]!;
            if (shift == 0) {
              return numQ('예각 x에 대하여 $f x = ${eul(v)} 만족하는 x의 크기는 몇 도일까요?', x, '$f $arg° = ${yo(v)}');
            }
            final inner = 'x ${shift > 0 ? '+' : '−'} ${shift.abs()}°';
            return numQ('예각 A에 대하여 ∠A = $inner이고 $f A = $v일 때, x의 값은?', x,
                '$f $arg° = ${yo(v)}이니까 ∠A = $arg°. $inner = $arg°이니까 x = $x');
        }
      }
    }),
    stage('중3-삼각비-03', 'compute2', _c, '특수각으로 변의 길이 · 각의 크기', 20, 'M3-TRG-03-C2', (r, i) {
      while (true) {
        final names = _names[r.nextInt(3)];
        final ch = names.split('');
        final rv = ch.removeAt(r.nextInt(3));
        final p = ch[0], q = ch[1];
        final head = '∠$rv = 90°인 직각삼각형 $names';
        switch (i % 4) {
          case 0:
            // 30° · 60°: 빗변 2m, 짧은 변 m, 긴 변 m√3.
            final m = rnd(r, 2, 9), deg = r.nextBool() ? 30 : 60;
            final h = 2 * m;
            final askOpp = r.nextBool();
            final ask = askOpp ? sg(rv, q) : sg(rv, p);
            final isShort = (askOpp && deg == 30) || (!askOpp && deg == 60);
            final ans = isShort ? '$m' : rad(m, 3);
            final f = askOpp ? 'sin' : 'cos';
            final pr = '$head에서 ∠$p = $deg°, ${sg(p, q)} = $h cm일 때, $ask의 길이는 몇 cm일까요?';
            return strQ(pr, ans, '$ask = ${sg(p, q)} × $f $deg° = $h × ${trigText[f]![deg]} = $ans',
                figure: _special(rv, p, q, h.toDouble(), deg, textSeed(pr), side: {sg(p, q): cm(h), ask: '?'}));
          case 1:
            // 45°: 직각이등변삼각형.
            final m = rnd(r, 2, 12);
            final mode = r.nextInt(3);
            final h = mode == 0 ? m * sqrt2 : (mode == 1 ? m * sqrt2 : 2.0 * m);
            if (mode == 0) {
              final pr = '$head에서 ∠$p = 45°, ${sg(rv, p)} = $m cm일 때, ${sg(p, q)}의 길이는 몇 cm일까요?';
              return strQ(pr, rad(m, 2), '${sg(p, q)} = ${sg(rv, p)} ÷ cos 45° = $m ÷ {√{2}/2} = ${rad(m, 2)}',
                  figure: _special(rv, p, q, h, 45, textSeed(pr), side: {sg(rv, p): cm(m), sg(p, q): '?'}));
            }
            if (mode == 1) {
              final pr = '$head에서 ∠$p = 45°, ${sg(p, q)} = ${radCm(m, 2)}일 때, ${sg(rv, q)}의 길이는 몇 cm일까요?';
              return numQ(pr, m, '${sg(rv, q)} = ${sg(p, q)} × sin 45° = ${rad(m, 2)} × {√{2}/2} = $m',
                  figure: _special(rv, p, q, h, 45, textSeed(pr), side: {sg(p, q): radCm(m, 2), sg(rv, q): '?'}));
            }
            final pr = '$head에서 ∠$p = 45°, ${sg(p, q)} = ${2 * m} cm일 때, ${sg(rv, q)}의 길이는 몇 cm일까요?';
            return strQ(pr, rad(m, 2), '${sg(rv, q)} = ${2 * m} × sin 45° = ${2 * m} × {√{2}/2} = ${rad(m, 2)}',
                figure: _special(rv, p, q, h, 45, textSeed(pr), side: {sg(p, q): cm(2 * m), sg(rv, q): '?'}));
          case 2:
            // 밑변과 tan 으로 높이.
            // 45°는 높이 = 밑변이라 그림의 길이 표시가 곧 답이 되므로 30° · 60°만 쓴다.
            final deg = r.nextBool() ? 30 : 60;
            final m = rnd(r, 2, 9);
            final adjL = deg == 30 ? 3 * m : m;
            final ans = switch (deg) { 30 => rad(m, 3), 45 => '$m', _ => rad(m, 3) };
            final h = adjL / cos(deg * geoDeg);
            final pr = '$head에서 ∠$p = $deg°, ${sg(rv, p)} = $adjL cm일 때, ${sg(rv, q)}의 길이는 몇 cm일까요?';
            return strQ(pr, ans, '${sg(rv, q)} = ${sg(rv, p)} × tan $deg° = $adjL × ${trigText['tan']![deg]} = $ans',
                figure: _special(rv, p, q, h, deg, textSeed(pr), side: {sg(rv, p): cm(adjL), sg(rv, q): '?'}));
          default:
            // 두 변의 길이로 각의 크기.
            final deg = const [30, 45, 60][r.nextInt(3)];
            final m = rnd(r, 2, 9);
            final String g1, g2, l1, l2, why;
            final double h;
            if (deg == 45) {
              h = m * sqrt2;
              (g1, l1, g2, l2) = (sg(rv, p), cm(m), sg(rv, q), cm(m));
              why = 'tan $p = {${sg(rv, q)}/${sg(rv, p)}} = {$m/$m} = 1이니까 ∠$p = 45°';
            } else {
              h = 2.0 * m;
              final shortSide = deg == 30 ? sg(rv, q) : sg(rv, p);
              (g1, l1, g2, l2) = (sg(p, q), cm(2 * m), shortSide, cm(m));
              why = deg == 30
                  ? 'sin $p = {${sg(rv, q)}/${sg(p, q)}} = {$m/${2 * m}} = {1/2}이니까 ∠$p = 30°'
                  : 'cos $p = {${sg(rv, p)}/${sg(p, q)}} = {$m/${2 * m}} = {1/2}이니까 ∠$p = 60°';
            }
            final pr = '$head에서 $g1 = $l1, $g2 = $l2일 때, ∠$p의 크기는 몇 도일까요?';
            return numQ(pr, deg, why, figure: _special(rv, p, q, h, deg, textSeed(pr), side: {g1: l1, g2: l2}, showAngle: false));
        }
      }
    }),
  ],
);

// ───────────────────────── 04 삼각비의 활용 ─────────────────────────

/// 길이 [m] × tan [deg]° 의 답(가장 간단한 꼴). 30° 는 [m] 이 3의 배수일 때만.
String? _tanTimes(int m, int deg) => switch (deg) {
      45 => '$m',
      60 => rad(m, 3),
      30 => m % 3 == 0 ? rad(m ~/ 3, 3) : null,
      _ => null,
    };

/// 길이 [l] × sin [deg]° (l 은 짝수).
String _sinTimes(int l, int deg) => switch (deg) { 30 => '${l ~/ 2}', 45 => rad(l ~/ 2, 2), _ => rad(l ~/ 2, 3) };

final ElemTree _m3Tg4 = manuscriptTree(
  id: '중3-삼각비-04',
  title: '삼각비의 활용',
  codes: const ['9수03-17'],
  summary: '직접 재기 어려운 높이나 거리는 직각삼각형을 찾아 삼각비로 구해요. 높이 = 수평 거리 × tan(올려본각), 높이 = 빗변 × sin(기울어진 각)이에요. '
      '직각이 없는 삼각형은 꼭짓점에서 수선을 그어 두 개의 직각삼각형으로 나누어 풀어요.',
  legacy: const ['M-GEO-78'],
  stages: [
    stage('중3-삼각비-04', 'compute', _c, '높이 · 거리 재기', 20, 'M3-TRG-04-C', (r, i) {
      while (true) {
        final deg = const [30, 45, 60][r.nextInt(3)];
        switch (i % 4) {
          case 0:
            final d = rnd(r, 2, 30);
            // 45°이면 높이 = 거리라서 답이 그림의 AB 표시와 같아져요 → 제외.
            if (deg == 45) continue;
            final ans = _tanTimes(d, deg);
            if (ans == null) continue;
            final what = const ['나무', '건물', '탑', '깃대'][r.nextInt(4)];
            final pr = '$what에서 $d m 떨어진 지점 B에서 $what의 꼭대기 C를 올려본각의 크기가 $deg°일 때, $what의 높이 AC는 몇 m일까요? (눈높이는 생각하지 않아요)';
            final h = d * tan(deg * geoDeg);
            return strQ(pr, ans, 'AC = AB × tan $deg° = $d × ${trigText['tan']![deg]} = $ans',
                figure: geoFig({'B': (0, 0), 'A': (d.toDouble(), 0), 'C': (d.toDouble(), h)},
                    poly: 'BAC', right: const ['BAC'], ang: [('ABC', '$deg°')], side: [('AB', cm(d, 'm')), ('AC', '?')]));
          case 1:
            final l = 2 * rnd(r, 1, 12);
            final ans = _sinTimes(l, deg);
            final pr = '길이가 $l m인 사다리 AC가 지면과 $deg°를 이루며 벽에 기대어 있어요. 사다리의 위 끝 C의 높이 BC는 몇 m일까요?';
            final pts = <String, GeoPt>{'A': (0, 0), 'B': (l * cos(deg * geoDeg), 0), 'C': (l * cos(deg * geoDeg), l * sin(deg * geoDeg))};
            return strQ(pr, ans, 'BC = AC × sin $deg° = $l × ${trigText['sin']![deg]} = $ans',
                figure: geoFig(pts, poly: 'ABC', right: const ['ABC'], ang: [('BAC', '$deg°')], side: [('AC', cm(l, 'm')), ('BC', '?')]));
          case 2:
            final (a0, b0, _) = pyTriples[r.nextInt(pyTriples.length)];
            final k = rnd(r, 1, 4) * 2;
            final swap = r.nextBool();
            final (hh, dd) = swap ? (a0 * k, b0 * k) : (b0 * k, a0 * k);
            if (dd > 100) continue;
            final pr = '수평 거리가 $dd m인 비탈길 AC가 지면과 이루는 각 A에 대하여 tan A = ${ratS(hh, dd)}일 때, 비탈길을 다 올라간 높이 BC는 몇 m일까요?';
            return numQ(pr, hh, 'BC = AB × tan A = $dd × ${ratS(hh, dd)} = $hh',
                figure: geoFig({'A': (0, 0), 'B': (dd.toDouble(), 0), 'C': (dd.toDouble(), hh.toDouble())},
                    poly: 'ABC', right: const ['ABC'], ang: const [('BAC', '')], side: [('AB', cm(dd, 'm')), ('BC', '?')]));
          default:
            // 두 지점에서 올려본각 30° · 60°: 높이 = AB × √{3}/2.
            final d = 2 * rnd(r, 2, 20);
            final e = d / 2; // B 에서 H 까지
            final h = e * sqrt(3);
            final pr = '탑의 밑 H와 일직선 위의 두 지점 A, B에서 탑의 꼭대기 C를 올려본각이 각각 30°, 60°이고 AB = $d m일 때, 탑의 높이 CH는 몇 m일까요?';
            return strQ(pr, rad(d ~/ 2, 3),
                '∠ACB = 60° − 30° = 30° = ∠CAB이니까 △ABC는 이등변삼각형이고 BC = AB = $d. CH = BC × sin 60° = $d × {√{3}/2} = ${rad(d ~/ 2, 3)}',
                figure: geoFig({'A': (0, 0), 'B': (d.toDouble(), 0), 'H': (d + e, 0), 'C': (d + e, h)},
                    seg: const ['AH', 'AC', 'BC', 'CH'], right: const ['BHC'], ang: const [('HAC', '30°'), ('HBC', '60°')], side: [('AB', cm(d, 'm')), ('CH', '?')]));
        }
      }
    }),
    stage('중3-삼각비-04', 'compute2', _c, '수선을 그어 나누기 · 눈높이', 20, 'M3-TRG-04-C2', (r, i) {
      while (true) {
        switch (i % 4) {
          case 0:
            // ∠B = 60°, AB = 2m, BC = n: AH = m√3, BH = m, HC = n − m.
            final m = rnd(r, 1, 6), n = rnd(r, 2, 14);
            if (n <= m || n == 2 * m) continue;
            final sq = 3 * m * m + (n - m) * (n - m);
            final (k, s) = simpRad(1, sq);
            final ans = rad(k, s);
            final pr = '△ABC에서 ∠B = 60°, AB = ${2 * m} cm, BC = $n cm일 때, AC의 길이는 몇 cm일까요?';
            final pts = <String, GeoPt>{'B': (0, 0), 'C': (n.toDouble(), 0), 'A': (m.toDouble(), m * sqrt(3)), 'H': (m.toDouble(), 0)};
            return strQ(pr, ans,
                '꼭짓점 A에서 BC에 수선 AH를 그으면 AH = ${2 * m} × sin 60° = ${rad(m, 3)}, BH = ${2 * m} × cos 60° = ${yo('$m')}. HC = $n − $m = ${n - m}이니까 AC^{2} = ${3 * m * m} + ${(n - m) * (n - m)} = $sq, AC = $ans',
                figure: geoUsed(geoFig(pts, poly: 'ABC', ang: const [('ABC', '60°')], side: [('AB', cm(2 * m)), ('BC', cm(n)), ('AC', '?')])))
                .withSolution(geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHC'], ang: const [('ABC', '60°')], side: [('AB', cm(2 * m)), ('BC', cm(n)), ('AC', '?')]));
          case 1:
            // ∠B 와 ∠C 가 특수각, AB 로 AH 를 구한 뒤 AC.
            final b = const [30, 45, 60][r.nextInt(3)], c = const [30, 45, 60][r.nextInt(3)];
            if (b == c) continue;
            final m = rnd(r, 1, 6);
            // AB 를 정해 AH 가 깔끔하게: b=30 → AB = 2m, AH = m; b=45 → AB = m√2 는 쓰지 않고 AB = 2m, AH = m√2; b=60 → AB = 2m, AH = m√3.
            final ab = 2 * m;
            final ah = ab * sin(b * geoDeg);
            final ac = ah / sin(c * geoDeg);
            // AC = AH ÷ sin C: 계수 × 근호.
            final (String ans, String why) = switch ((b, c)) {
              (30, 45) => (rad(m, 2), 'AH = $ab × sin 30° = ${yo('$m')}. AC = AH ÷ sin 45° = $m ÷ {√{2}/2} = ${rad(m, 2)}'),
              (30, 60) => (m % 3 == 0 ? rad(2 * m ~/ 3, 3) : '', 'AH = $ab × sin 30° = ${yo('$m')}. AC = AH ÷ sin 60° = $m ÷ {√{3}/2} = ${m % 3 == 0 ? rad(2 * m ~/ 3, 3) : ''}'),
              (45, 30) => (rad(2 * m, 2), 'AH = $ab × sin 45° = ${yo(rad(m, 2))}. AC = AH ÷ sin 30° = ${rad(m, 2)} × 2 = ${rad(2 * m, 2)}'),
              (45, 60) => (m % 3 == 0 ? rad(2 * m ~/ 3, 6) : '', 'AH = $ab × sin 45° = ${yo(rad(m, 2))}. AC = AH ÷ sin 60° = ${rad(m, 2)} ÷ {√{3}/2} = ${m % 3 == 0 ? rad(2 * m ~/ 3, 6) : ''}'),
              (60, 30) => (rad(2 * m, 3), 'AH = $ab × sin 60° = ${yo(rad(m, 3))}. AC = AH ÷ sin 30° = ${rad(m, 3)} × 2 = ${rad(2 * m, 3)}'),
              _ => (rad(m, 6), 'AH = $ab × sin 60° = ${yo(rad(m, 3))}. AC = AH ÷ sin 45° = ${rad(m, 3)} ÷ {√{2}/2} = ${rad(m, 6)}'),
            };
            if (ans.isEmpty) continue;
            final bh = ab * cos(b * geoDeg), hc = ah / tan(c * geoDeg);
            final pr = '△ABC에서 ∠B = $b°, ∠C = $c°, AB = $ab cm일 때, AC의 길이는 몇 cm일까요?';
            final pts = <String, GeoPt>{'B': (0, 0), 'H': (bh, 0), 'C': (bh + hc, 0), 'A': (bh, ah)};
            assert((sqrt(pow(bh + hc - bh, 2) + ah * ah) - ac).abs() < 1e-9);
            return strQ(pr, ans, '꼭짓점 A에서 BC에 수선 AH를 그어요. $why',
                figure: geoUsed(geoFig(pts, poly: 'ABC', ang: [('ABC', '$b°'), ('BCA', '$c°')], side: [('AB', cm(ab)), ('AC', '?')])))
                .withSolution(geoFig(pts, poly: 'ABC', dash: const ['AH'], right: const ['AHC'], ang: [('ABC', '$b°'), ('BCA', '$c°')], side: [('AB', cm(ab)), ('AC', '?')]));
          case 2:
            // 강의 폭: A 와 C 는 강 건너편, ∠CAB = 90°. (45°는 답 = AB라서 제외)
            final deg = const [30, 60][r.nextInt(2)];
            final d = rnd(r, 3, 40) * (deg == 30 ? 3 : 1);
            if (d > 90) continue;
            final ans = _tanTimes(d, deg)!;
            final pr = '강의 폭 AC를 구하려고 강가에서 AB = $d m, ∠CAB = 90°, ∠ABC = $deg°를 쟀어요. 강의 폭 AC는 몇 m일까요?';
            return strQ(pr, ans, 'AC = AB × tan $deg° = $d × ${trigText['tan']![deg]} = $ans',
                figure: geoFig({'A': (0, 0), 'B': (d.toDouble(), 0), 'C': (0, d * tan(deg * geoDeg))},
                    poly: 'ABC', right: const ['CAB'], ang: [('ABC', '$deg°')], side: [('AB', cm(d, 'm')), ('AC', '?')]));
          default:
            // 눈높이가 있는 높이: (눈높이) + 거리 × tan.
            final deg = const [30, 45, 60][r.nextInt(3)];
            final d = rnd(r, 2, 12) * 3;
            final eye = const ['1.5', '1.6', '1.2', '1.8'][r.nextInt(4)];
            final top = _tanTimes(d, deg)!;
            final ans = '$top + $eye';
            final ws = <String>{'$top − $eye', '${_tanTimes(d, deg == 60 ? 30 : 60)!} + $eye', if (deg != 45) '$d + $eye', '${rad(d, 2)} + $eye'}..remove(ans);
            final pr = '눈높이가 $eye m인 사람이 건물에서 $d m 떨어진 곳에서 건물의 꼭대기를 올려본각의 크기가 $deg°일 때, 건물의 높이는 몇 m일까요?';
            final eh = double.parse(eye);
            return midChoiceQ(r, pr, ans, ws.toList()..shuffle(r),
                '눈높이에서 위쪽 높이는 $d × tan $deg° = $top. 여기에 눈높이 $eye m를 더해요',
                figure: geoFig({'A': (0, eh), 'B': (d.toDouble(), eh), 'C': (d.toDouble(), eh + d * tan(deg * geoDeg)), 'D': (d.toDouble(), 0), 'E': (0, 0)},
                    poly: 'ABC', seg: const ['ED', 'BD', 'AE'], right: const ['ABC'], ang: [('BAC', '$deg°')], side: [('AB', cm(d, 'm')), ('AE', '$eye m')]));
        }
      }
    }),
  ],
);

// ───────────────────────── 응용: 삼각형 · 평행사변형의 넓이 ─────────────────────────

/// ½ab sin C 또는 ab sin C 의 답: 계수 × 근호.
String _area(int ab, int deg, {required bool half}) {
  // half: ab/2 × sin, 아니면 ab × sin.
  final num = half ? ab : 2 * ab; // 4로 나누기 전 (sin = s/2 꼴)
  return switch (deg) {
    30 => '${num ~/ 4}',
    45 => rad(num ~/ 4, 2),
    _ => rad(num ~/ 4, 3),
  };
}

ElemGeoFigure _triFig(int a, int b, int deg, {String la = '', String lb = '', String lang = ''}) {
  // B 원점, C = (a, 0), A = b(cos, sin): AB = b, BC = a, 끼인각 B.
  final pts = <String, GeoPt>{'B': (0, 0), 'C': (a.toDouble(), 0), 'A': gPolar(b, deg)};
  return geoFig(pts, poly: 'ABC', ang: [('ABC', lang.isEmpty ? '$deg°' : lang)], side: [('BC', la.isEmpty ? cm(a) : la), ('AB', lb.isEmpty ? cm(b) : lb)]);
}

ElemGeoFigure _paraFig(int a, int b, int deg, {String la = ''}) {
  final d = gPolar(b, deg);
  final pts = <String, GeoPt>{'A': d, 'B': (0, 0), 'C': (a.toDouble(), 0), 'D': gAdd(d, (a.toDouble(), 0))};
  return geoFig(pts, poly: 'ABCD', ang: [('ABC', '$deg°')], side: [('BC', la.isEmpty ? cm(a) : la), ('AB', cm(b))]);
}

final ElemTree _m3TgApplied = appliedTree(
  id: '중3-삼각비-응용',
  title: '삼각비 응용 · 넓이',
  codes: const ['9수03-17'],
  summary: '두 변의 길이와 그 끼인각을 알면 높이를 삼각비로 구해 넓이를 구할 수 있어요. 끼인각이 예각 B이면 높이는 AB × sin B이니까 '
      '△ABC = {1/2} × BC × AB × sin B, 평행사변형 ABCD = BC × AB × sin B예요.',
  legacy: const [],
  remember: 'sin 30° = {1/2} · sin 45° = {√{2}/2} · sin 60° = {√{3}/2} · 높이 = 빗변 × sin',
  core: '삼각형의 넓이 = {1/2} × (두 변의 길이의 곱) × sin(끼인각), 평행사변형은 {1/2}을 빼고 곱한다',
  typePrefix: 'M3-TRGX',
  titles: const ['□ 안의 수', '넓이로 변 구하기', '여러 가지 넓이', '높이 먼저 · 두 단계', '시간 단축 도전'],
  blank: (r, i) {
    while (true) {
      final a = rnd(r, 2, 12), b = rnd(r, 2, 12);
      if ((a * b) % 4 != 0 || (i.isEven && a == b)) continue;
      final deg = const [30, 45, 60][r.nextInt(3)];
      final s = _area(a * b, deg, half: true);
      if (i.isEven) {
        return numQ('△ABC에서 AB = $b cm, ∠B = $deg°이고 넓이가 $s cm²일 때, {1/2} × □ × $b × sin $deg° = $s에서 □ 안에 알맞은 수는?', a,
            '{1/2} × □ × $b × ${trigText['sin']![deg]} = ${yo(s)}. 풀면 □ = BC = $a',
            figure: _triFig(a, b, deg, la: '□ cm'));
      }
      return midChoiceQ(r, '△ABC에서 BC = $a cm, AB = $b cm, ∠B = $deg°일 때, 넓이는 {1/2} × $a × $b × □예요. □ 안에 알맞은 것은?', 'sin $deg°',
          // 45°는 sin 45° = cos 45° 라서 cos 45° 를 보기에 넣지 않는다.
          deg == 45 ? ['tan 45°', 'sin 30°', 'sin 60°'] : ['cos $deg°', 'tan $deg°'], '높이는 AB × sin B이니까 □ = sin $deg°',
          figure: _triFig(a, b, deg));
    }
  },
  reverse: (r, i) {
    while (true) {
      final a = rnd(r, 2, 14), b = rnd(r, 2, 14);
      // 구하는 변과 주어진 변의 길이가 같으면 그림의 길이 표시가 곧 답이 된다.
      if (a == b) continue;
      final deg = const [30, 45, 60][r.nextInt(3)];
      if (i.isEven) {
        if ((a * b) % 4 != 0) continue;
        final s = _area(a * b, deg, half: true);
        return numQ('△ABC에서 AB = $b cm, ∠B = $deg°이고 넓이가 $s cm²일 때, BC의 길이는 몇 cm일까요?', a,
            '{1/2} × BC × $b × ${trigText['sin']![deg]} = $s이니까 BC = ${yo('$a')}',
            figure: _triFig(a, b, deg, la: '?'));
      }
      if ((2 * a * b) % 4 != 0) continue;
      final s = _area(a * b, deg, half: false);
      return numQ('평행사변형 ABCD에서 AB = $b cm, ∠B = $deg°이고 넓이가 $s cm²일 때, BC의 길이는 몇 cm일까요?', a,
          '$b × BC × ${trigText['sin']![deg]} = $s이니까 BC = ${yo('$a')}',
          figure: _paraFig(a, b, deg, la: '?'));
    }
  },
  mix: (r, i) {
    while (true) {
      final a = rnd(r, 2, 14), b = rnd(r, 2, 14);
      switch (i % 3) {
        case 0:
          final deg = const [30, 45, 60][r.nextInt(3)];
          if ((a * b) % 4 != 0) continue;
          final s = _area(a * b, deg, half: true);
          if (s == '$a' || s == '$b') continue;
          return strQ('△ABC에서 BC = $a cm, AB = $b cm, ∠B = $deg°일 때, △ABC의 넓이는 몇 cm²일까요?', s,
              '{1/2} × $a × $b × sin $deg° = {1/2} × ${a * b} × ${trigText['sin']![deg]} = $s',
              figure: _triFig(a, b, deg));
        case 1:
          final deg = const [30, 45, 60][r.nextInt(3)];
          if ((2 * a * b) % 4 != 0) continue;
          final s = _area(a * b, deg, half: false);
          if (s == '$a' || s == '$b') continue;
          return strQ('평행사변형 ABCD에서 BC = $a cm, AB = $b cm, ∠B = $deg°일 때, 넓이는 몇 cm²일까요?', s,
              '$a × $b × sin $deg° = ${a * b} × ${trigText['sin']![deg]} = $s',
              figure: _paraFig(a, b, deg));
        default:
          // sin B 가 피타고라스 수의 비.
          final (p0, q0, c0) = pyTriples[r.nextInt(3)];
          final top = r.nextBool() ? p0 : q0;
          final bb = c0 * rnd(r, 1, 2);
          if ((a * bb * top) % (2 * c0) != 0) continue;
          final s = a * bb * top ~/ (2 * c0);
          if (s == a || s == bb) continue;
          final ang = asin(top / c0) / geoDeg;
          final pts = <String, GeoPt>{'B': (0, 0), 'C': (a.toDouble(), 0), 'A': gPolar(bb, ang)};
          return numQ('△ABC에서 BC = $a cm, AB = $bb cm, sin B = ${ratS(top, c0)}일 때, △ABC의 넓이는 몇 cm²일까요? (∠B는 예각)', s,
              '높이는 AB × sin B = $bb × ${ratS(top, c0)} = ${ratS(bb * top, c0)}. 넓이는 {1/2} × $a × ${ratS(bb * top, c0)} = $s',
              figure: geoFig(pts, poly: 'ABC', ang: const [('ABC', '')], side: [('BC', cm(a)), ('AB', cm(bb))]));
      }
    }
  },
  twoStep: (r, i) {
    while (true) {
      switch (i % 3) {
        case 0:
          // 정삼각형의 넓이 = {√{3}/4} a^{2}.
          final a = 2 * rnd(r, 1, 8);
          final pts = <String, GeoPt>{'B': (0, 0), 'C': (a.toDouble(), 0), 'A': gPolar(a, 60)};
          return strQ('한 변의 길이가 $a cm인 정삼각형 ABC의 넓이는 몇 cm²일까요?', rad(a * a ~/ 4, 3),
              '두 변 $a cm와 끼인각 60°이니까 {1/2} × $a × $a × {√{3}/2} = ${rad(a * a ~/ 4, 3)}',
              figure: geoUsed(geoFig(pts, poly: 'ABC', tick: const [('AB', 1), ('BC', 1), ('CA', 1)], side: [('BC', cm(a))])))
                .withSolution(geoFig(pts, poly: 'ABC', tick: const [('AB', 1), ('BC', 1), ('CA', 1)], ang: const [('ABC', '60°')], side: [('BC', cm(a))]));
        case 1:
          // 이등변삼각형 AB = AC, 꼭지각 A.
          final deg = const [30, 45, 60][r.nextInt(3)];
          final a = rnd(r, 2, 12);
          if ((a * a) % 4 != 0) continue;
          final s = _area(a * a, deg, half: true);
          if (s == '$a') continue;
          final pts = <String, GeoPt>{'A': (0, 0), 'B': gPolar(a, -90 - deg / 2), 'C': gPolar(a, -90 + deg / 2)};
          return strQ('AB = AC = $a cm이고 ∠A = $deg°인 이등변삼각형 ABC의 넓이는 몇 cm²일까요?', s,
              '두 변 AB, AC와 끼인각 ∠A를 써요. {1/2} × $a × $a × sin $deg° = $s',
              figure: geoFig(pts, poly: 'ABC', tick: const [('AB', 1), ('AC', 1)], ang: [('BAC', '$deg°')], side: [('AB', cm(a))]));
        default:
          // 마름모: 한 변 a, 한 내각 deg.
          final deg = const [30, 45, 60][r.nextInt(3)];
          final a = rnd(r, 2, 10);
          if ((2 * a * a) % 4 != 0) continue;
          final s = _area(a * a, deg, half: false);
          if (s == '$a') continue;
          final d = gPolar(a, deg);
          final pts = <String, GeoPt>{'A': d, 'B': (0, 0), 'C': (a.toDouble(), 0), 'D': gAdd(d, (a.toDouble(), 0))};
          return strQ('한 변의 길이가 $a cm이고 ∠B = $deg°인 마름모 ABCD의 넓이는 몇 cm²일까요?', s,
              '마름모는 평행사변형이니까 $a × $a × sin $deg° = $s',
              figure: geoFig(pts, poly: 'ABCD', tick: const [('AB', 1), ('BC', 1), ('CD', 1), ('DA', 1)], ang: [('ABC', '$deg°')], side: [('BC', cm(a))]));
      }
    }
  },
  speed: (r, i) {
    while (true) {
      final a = rnd(r, 2, 12), b = rnd(r, 2, 12);
      if ((a * b) % 4 != 0 || a * b ~/ 4 == a || a * b ~/ 4 == b) continue;
      return numQ('두 변의 길이가 $a cm, $b cm이고 그 끼인각이 30°인 삼각형의 넓이는 몇 cm²일까요?', a * b ~/ 4,
          '{1/2} × $a × $b × {1/2} = ${a * b ~/ 4}',
          figure: _triFig(a, b, 30));
    }
  },
);

final ElemUnit unitM3Trig = ElemUnit(
  id: 'm3-trig',
  grade: 9,
  term: 2,
  title: '삼각비',
  achievementCodes: const ['9수03-16', '9수03-17'],
  trees: [_m3Tg1, _m3Tg2, _m3Tg3, _m3Tg4],
  applied: _m3TgApplied,
);
