/// 고3 「통계」 심화 사다리 Lv 2~5.
///
/// - Lv 2 응용: 기댓값 · 분산 · 이항분포 ㄱ·ㄴ·ㄷ, 두 상수가 있는 확률분포 표(E(X)가 주어진 조건), 「풀이 1 vs 풀이 2」 V(aX + b).
/// - Lv 3 심화 Lv1: 정규분포 대칭 · 표준화 ㄱ·ㄴ·ㄷ, 두 조건으로 m · σ 구하기, 「풀이 1 vs 풀이 2」 표준화와 대칭으로 꼬리 확률 구하기.
/// - Lv 4 심화 Lv2: 표본평균 · 신뢰구간 ㄱ·ㄴ·ㄷ, 표본의 크기 · 신뢰도가 함께 바뀐 신뢰구간의 길이, 「풀이 1 vs 풀이 2」 신뢰구간의 길이.
/// - Lv 5 최상위(수능 · 모의 28 · 29 · 30번): 조건 (가) · (나)를 만족시키는 정규분포의 대칭성 확률 비교, 두 정규분포의 표준화 비교,
///   신뢰구간의 길이 조건을 만족시키는 표본의 크기의 최솟값, 「풀이 1 vs 풀이 2」 표본의 크기, 두 정규분포 ㄱ·ㄴ·ㄷ.
///
/// 풀이 비교 문항은 두 풀이를 나란히 보여 주고, 왜 한 풀이가 더 빠르거나 안전한지 「발상 트리거」 한 줄로 정리한다.
/// 틀린 풀이는 늘 참값과 다른 값을 내도록 만든다(두 풀이의 답이 같아 보이는 모호한 보기를 막는다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/h3_stat_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/high3_stat_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

ElemAdvancedItem _item(ElemProblem p) => ElemAdvancedItem(p);

List<bool> _target(Random r) => pick(r, kHapTargets);

const List<String> _cmpChoices = [
  '풀이 1만 옳다.',
  '풀이 2만 옳다.',
  '두 풀이 모두 옳다.',
  '두 풀이 모두 옳지 않다.',
  '두 풀이의 답은 같지만 풀이 2는 성립하지 않는 성질을 썼다.',
];

ElemAdvancedItem _trig(ElemProblem p, String trigger, {ElemFigure? figure}) => _item(ElemProblem(
    prompt: p.prompt, answer: p.answer, choices: p.choices, figure: figure ?? p.figure, explanation: '${p.explanation}\n발상 트리거: $trigger'));

ElemAdvancedItem _hap(String lead, List<HapStmt> stmts, String trigger, {ElemFigure? figure, String? note}) {
  final p = hapQ(lead, stmts, figure: figure);
  // 단서는 모의고사처럼 〈보기〉 문장 안이 아니라 발문 끝에 둔다(2026-12-03 모의고사형 표기 점검).
  if (note == null) return _trig(p, trigger);
  return _trig(ElemProblem(prompt: p.prompt.replaceFirst('고른 것은?\n', '고른 것은? $note\n'), answer: p.answer, choices: p.choices, figure: p.figure, explanation: p.explanation), trigger);
}

/// 풀이 비교 문항: variant 0 둘 다 옳음, 1 풀이 1만, 2 풀이 2만, 3 둘 다 틀림.
ElemAdvancedItem _compare(String lead, int variant, (String, String) good, (String, String) bad, List<String> whys, String trigger, {ElemFigure? figure, String note = ''}) {
  final (g1, g2) = good;
  final (b1, b2) = bad;
  final (s1, s2) = switch (variant) { 0 => (g1, g2), 1 => (g1, b2), 2 => (b1, g2), _ => (b1, b2) };
  final answer = switch (variant) { 0 => _cmpChoices[2], 1 => _cmpChoices[0], 2 => _cmpChoices[1], _ => _cmpChoices[3] };
  return _item(h1Fixed('$lead 두 학생이 다음과 같이 구하였다.\n$s1\n$s2\n두 풀이에 대한 설명으로 옳은 것은?${note.isEmpty ? '' : ' $note'}', answer, _cmpChoices, '${whys[variant]}\n발상 트리거: $trigger',
      figure: figure));
}

/// 비교 설명 네 가지(답 글 [ans]).
List<String> _whys(String ans, String good, String bad1, String bad2) => [
      '두 풀이 모두 옳아요. 답은 ${syo(ans)}. $good',
      '풀이 1만 옳아요. 답은 ${syo(ans)}. 풀이 2는 $bad2',
      '풀이 2만 옳아요. 답은 ${syo(ans)}. 풀이 1은 $bad1',
      '두 풀이 모두 옳지 않아요. 답은 ${syo(ans)}. 풀이 1은 $bad1 풀이 2는 $bad2',
    ];

(int, int) _ms(Random r) {
  while (true) {
    final m = pick(r, const [20, 30, 40, 50, 60, 70, 80, 100, 120]);
    final s = pick(r, const [2, 4, 6, 8, 10]);
    if (m - 3 * s > 0) return (m, s);
  }
}

int _x(int m, int s, int t) => m + t * s ~/ 10;

// ───────────────────────── Lv 2 ─────────────────────────

ElemAdvancedItem _lv2Hap(Random r) {
  final want = _target(r);
  if (r.nextBool()) {
    final m = rnd(r, -3, 8), s = rnd(r, 1, 5);
    final v = s * s;
    final a = pick(r, const [2, 3, -2, -3, 4]), b = pick(r, const [1, 2, 3, -1, -4]);
    final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
    HapStmt make(int k, bool t) {
      switch (k) {
        case 0:
          final ans = a * m + b;
          final shown = t ? ans : a * m;
          return (text: 'E(${linT(a, b)}) = ${numText(shown)}이다.', truth: t, why: 'E(${linT(a, b)}) = ${numText(a)}E(X)${b > 0 ? ' + $b' : ' − ${-b}'} = ${syo(numText(ans))}');
        case 1:
          final ans = a * a * v;
          final shown = t ? ans : a * v;
          return (text: 'V(${linT(a, b)}) = ${numText(shown)}이다.', truth: t, why: 'V(${linT(a, b)}) = ${a * a}V(X) = ${syo('$ans')}. 더한 수는 분산에 영향을 주지 않아요');
        case 2:
          final ans = a.abs() * s;
          final wrong = a < 0 ? a * s : a * v;
          final shown = t ? ans : (wrong == ans ? ans + 1 : wrong);
          return (text: 'σ(${linT(a, b)}) = ${numText(shown)}이다.', truth: t, why: 'σ(${linT(a, b)}) = |${numText(a)}|σ(X) = ${a.abs()} × $s = ${syo('$ans')}');
        default:
          final ans = v + m * m;
          final shown = t ? ans : m * m;
          return (text: 'E(X²) = ${numText(shown)}이다.', truth: t, why: 'E(X²) = V(X) + {E(X)}² = $v + ${m * m} = ${syo('$ans')}');
      }
    }

    final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
    return _hap('확률변수 X에 대하여 E(X) = ${numText(m)}, V(X) = $v일 때,', stmts,
        '일차식 aX + b는 평균에 「a배 하고 b 더하기」, 분산에 「a²배」, 표준편차에 「|a|배」만 해요. E(X²)은 V(X) + {E(X)}²으로 거꾸로 꺼내요.');
  }
  final pool = <(int, Fr, int)>[
    (16, const Fr.c(1, 2), 2), (36, const Fr.c(1, 2), 3), (64, const Fr.c(1, 2), 4), (100, const Fr.c(1, 2), 5), (25, const Fr.c(1, 5), 2), (100, const Fr.c(1, 5), 4),
    (18, const Fr.c(1, 3), 2), (72, const Fr.c(1, 3), 4), (48, const Fr.c(1, 4), 3), (100, const Fr.c(1, 10), 3),
  ];
  final (n, p, s) = pick(r, pool);
  final e = (fi(n) * p).n, v = s * s;
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final shown = t ? e : (v == e ? e + 1 : v);
        return (text: 'E(X) = $shown이다.', truth: t, why: 'E(X) = np = $n × ${p.text} = ${syo('$e')}');
      case 1:
        final shown = t ? v : (v == e ? v + 1 : e);
        return (text: 'V(X) = $shown이다.', truth: t, why: 'V(X) = npq = $n × ${p.text} × ${(fi(1) - p).text} = ${syo('$v')}');
      case 2:
        final shown = t ? s : v;
        return (text: 'σ(X) = $shown이다.', truth: t, why: 'σ(X) = √{npq} = √{$v} = ${syo('$s')}');
      default:
        final ans = v + e * e;
        final shown = t ? ans : e * e;
        return (text: 'E(X²) = $shown이다.', truth: t, why: 'E(X²) = V(X) + {E(X)}² = $v + ${e * e} = ${syo('$ans')}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('확률변수 X가 이항분포 ${seul(bT(n, p))} 따를 때,', stmts,
      '이항분포는 표를 만들지 말고 np · npq로 바로 가요. E(X²)이 나오면 분산 공식을 거꾸로 써서 V(X) + {E(X)}²이에요.');
}

/// 두 상수 a, b가 있는 확률분포 표와 E(X) 조건 → V(X).
ElemAdvancedItem _lv2Table(Random r) {
  while (true) {
    final xs = pick(r, const [
      [0, 1, 2],
      [1, 2, 3],
      [0, 1, 2, 3],
      [1, 2, 3, 4],
      [-1, 0, 1, 2],
    ]);
    final den = pick(r, const [4, 5, 6, 8, 10]);
    if (den < xs.length) continue;
    final nums = splitInto(r, den, xs.length);
    final probs = [for (final k in nums) Fr(k, den)];
    final i = r.nextInt(xs.length);
    var j = r.nextInt(xs.length);
    if (j == i) continue;
    final d = (xs, probs);
    final e = distE(d), v = distV(d);
    final cells = [for (var q = 0; q < xs.length; q++) q == i ? 'a' : (q == j ? 'b' : probs[q].text)];
    final p = frAns(r, '확률변수 X의 확률분포를 표로 나타내면 다음과 같다. E(X) = ${e.text}일 때, V(X)의 값은? (단, a, b는 상수이다.)', v, [distE2(d), v + fi(1), e * e, v * fi(2)],
        'a + b = ${(probs[i] + probs[j]).text}, ${_abLin(xs[i], xs[j])} = ${(fi(xs[i]) * probs[i] + fi(xs[j]) * probs[j]).text}인 두 식을 연립하면 a = ${probs[i].text}, b = ${sira(probs[j].text)} '
        'E(X²) = ${sira(distE2(d).text)} V(X) = ${distE2(d).text} − (${e.text})² = ${syo(v.text)}',
        figure: distTable([for (final x in xs) numText(x)], cells));
    return _trig(p, '모르는 확률이 둘이면 「확률의 합 = 1」과 「E(X) 조건」 두 식을 세워 연립해요. 그다음 E(X²) − {E(X)}²이에요.');
  }
}

/// ca · a + cb · b 글(계수 0은 생략, 1은 숨김).
String _abLin(int ca, int cb) {
  String term(int c, String v) => c == 1 ? v : (c == -1 ? '−$v' : '${numText(c)}$v');
  if (ca == 0) return term(cb, 'b');
  if (cb == 0) return term(ca, 'a');
  final head = term(ca, 'a');
  return cb > 0 ? '$head + ${term(cb, 'b')}' : '$head − ${term(-cb, 'b')}';
}

ElemAdvancedItem _lv2Compare(Random r) {
  while (true) {
    final a = pick(r, const [2, 3, 4, -2, -3]), b = pick(r, const [1, 2, 3, 5, -1, -3]);
    final s = rnd(r, 2, 5);
    final v = s * s;
    final ans = a * a * v;
    final bad1 = a * v + b, bad2 = (a * s + b) * (a * s + b);
    if (bad1 == ans || bad2 == ans) continue;
    final y = linT(a, b);
    final variant = r.nextInt(4);
    return _compare('확률변수 X에 대하여 V(X) = $v이고 Y = $y일 때, V(Y)의 값을', variant, (
      '풀이 1: V(Y) = (${numText(a)})²V(X) = ${a * a} × $v = $ans이다.',
      '풀이 2: σ(X) = $s이므로 σ(Y) = |${numText(a)}|σ(X) = ${a.abs() * s}이고, V(Y) = ${a.abs() * s}² = $ans이다.',
    ), (
      '풀이 1: V(Y) = ${numText(a)}V(X)${b > 0 ? ' + $b' : ' − ${-b}'} = ${numText(bad1)}이다.',
      '풀이 2: σ(X) = $s이므로 σ(Y) = ${numText(a)}σ(X)${b > 0 ? ' + $b' : ' − ${-b}'} = ${numText(a * s + b)}이고, V(Y) = (${numText(a * s + b)})² = $bad2이다.',
    ), _whys('$ans', '분산은 a²배, 표준편차는 |a|배라서 어느 쪽으로 가도 같아요.', '분산에 a를 곱하고 b를 더했어요. 분산은 a²배이고 b와 관계없어요.',
        '표준편차에 b를 더했어요. 표준편차도 b와 관계없고 |a|배만 해요.'), '더하는 수 b는 평균만 옮기고 흩어진 정도(분산 · 표준편차)는 바꾸지 않아요.');
  }
}

ElemAdvancedItem h3StatLv2(Random r, int i) => switch (i % 3) { 0 => _lv2Hap(r), 1 => _lv2Table(r), _ => _lv2Compare(r) };

// ───────────────────────── Lv 3 ─────────────────────────

ElemAdvancedItem _lv3Hap(Random r) {
  final want = _target(r);
  final (m, s) = _ms(r);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final zs = <int>{};
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final d = rnd(r, 1, 3 * s);
        return t
            ? (text: 'P(X ≤ ${m - d}) = P(X ≥ ${m + d})이다.', truth: true, why: '직선 x = $m에 대하여 대칭이라 양쪽 꼬리의 넓이가 같아요')
            : (text: 'P(X ≤ ${m - d}) = P(X ≤ ${m + d})이다.', truth: false, why: 'P(X ≤ ${m + d})의 값은 0.5보다 크고 P(X ≤ ${m - d})의 값은 0.5보다 작아요');
      case 1:
        final a = pick(r, const [5, 10, 15]), b = pick(r, const [10, 15, 20]);
        zs.addAll([a, b]);
        final ans = phi(a) + phi(b);
        final shown = t ? ans : 5000 + phi(b);
        return (text: 'P(${_x(m, s, -a)} ≤ X ≤ ${_x(m, s, b)}) = ${d4(shown)}이다.', truth: t,
            why: 'P(−${zT(a)} ≤ Z ≤ ${zT(b)}) = ${d4(phi(a))} + ${d4(phi(b))} = ${syo(d4(ans))}');
      case 2:
        final c = pick(r, const [5, 10, 15, 20]);
        zs.add(c);
        final ans = pGe(c);
        final shown = t ? ans : cdf(c);
        return (text: 'P(X ≥ ${_x(m, s, c)}) = ${d4(shown)}이다.', truth: t, why: 'P(Z ≥ ${zT(c)}) = 0.5 − ${d4(phi(c))} = ${syo(d4(ans))}');
      default:
        final c = pick(r, const [5, 10, 15, 20]);
        final shownT = t ? c : c * 2;
        return (text: 'P(X ≤ ${_x(m, s, c)}) = P(Z ≤ ${zT(shownT)})이다.', truth: t,
            why: '{(${_x(m, s, c)} − $m)/$s} = ${sira(zT(c))}서 ${syo('P(Z ≤ ${zT(c)})')}');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('확률변수 X가 정규분포 ${seul(nT(m, s))} 따를 때,', stmts,
      '정규분포 문장은 먼저 각 값을 표준화한 z로 바꾸고, 대칭(z와 −z)과 반쪽 넓이 0.5로 판단해요.',
      figure: normTable(zs.isEmpty ? [10] : zs),
      note: stmts.any((s) => s.text.contains('P(Z')) ? '(단, Z는 표준정규분포를 따르는 확률변수이다.)' : null);
}

ElemAdvancedItem _lv3Solve(Random r) {
  while (true) {
    final (m, s) = _ms(r);
    final t1 = pick(r, const [-20, -15, -10, -5]), t2 = pick(r, const [5, 10, 15, 20]);
    if (t1.abs() == t2) continue;
    final a = _x(m, s, t1), b = _x(m, s, t2);
    final p = numQ('확률변수 X가 정규분포 N(m, σ²)을 따르고 P(X ≤ $a) = ${d4(cdf(t1))}, P(X ≥ $b) = ${d4(pGe(t2))}일 때, m + σ의 값은? (단, σ > 0이고, 주어진 표준정규분포표를 이용한다.)', m + s,
        'P(X ≤ $a) = ${d4(cdf(t1))}에서 {($a − m)/σ} = ${zT(t1)}, P(X ≥ $b) = ${d4(pGe(t2))}에서 {($b − m)/σ} = ${syo(zT(t2))}. '
        '두 식을 연립하면 $b − $a = (${zT(t2)} + ${zT(-t1)})σ라 σ = $s, m = ${sira('$m')} m + σ = ${syo('${m + s}')}',
        figure: normTable([t1, t2]));
    return _trig(p, '확률 두 개가 주어지면 표에서 z를 각각 찾아 「x = m + zσ」 두 식을 세워 연립해요.');
  }
}

ElemAdvancedItem _lv3Compare(Random r) {
  final (m, s) = _ms(r);
  final t = pick(r, const [5, 10, 15, 20]);
  final c = _x(m, s, t);
  final ans = pGe(t), bad = cdf(t);
  final variant = r.nextInt(4);
  return _compare('확률변수 X가 정규분포 ${seul(nT(m, s))} 따를 때, P(X ≥ $c)의 값을', variant, (
    '풀이 1: Z = ${sro('{(X − $m)/$s}')} 표준화하면 P(X ≥ $c) = P(Z ≥ ${zT(t)}) = 0.5 − ${d4(phi(t))} = ${d4(ans)}이다.',
    '풀이 2: 직선 x = $m에 대하여 대칭이므로 P(X ≥ $c) = P(X ≤ ${2 * m - c}) = P(Z ≤ −${zT(t)}) = 0.5 − ${d4(phi(t))} = ${d4(ans)}이다.',
  ), (
    '풀이 1: Z = ${sro('{(X − $m)/$s}')} 표준화하면 P(X ≥ $c) = P(Z ≥ ${zT(t)}) = 0.5 + ${d4(phi(t))} = ${d4(bad)}이다.',
    '풀이 2: 직선 x = $m에 대하여 대칭이므로 P(X ≥ $c) = P(X ≤ $c) = 0.5 + ${d4(phi(t))} = ${d4(bad)}이다.',
  ), _whys(d4(ans), '표준화한 오른쪽 꼬리도, 대칭으로 옮긴 왼쪽 꼬리도 넓이가 같아요.', '오른쪽 꼬리인데 0.5에 표의 값을 더했어요.',
      '대칭으로 옮길 때 ${seul('$c')} 그대로 두었어요. 대칭인 값은 2 × $m − $c = ${syo('${2 * m - c}')}.'),
      '꼬리 확률은 「0.5 − 표의 값」이에요. 그림에서 칠할 부분이 평균의 어느 쪽인지 먼저 정해요.', figure: normTable([t]));
}

ElemAdvancedItem h3StatLv3(Random r, int i) => switch (i % 3) { 0 => _lv3Hap(r), 1 => _lv3Solve(r), _ => _lv3Compare(r) };

// ───────────────────────── Lv 4 ─────────────────────────

const List<(int, int, int)> _se = [
  (4, 4, 2), (6, 9, 2), (8, 16, 2), (10, 25, 2), (12, 36, 2), (12, 9, 4), (16, 16, 4), (20, 25, 4), (24, 36, 4), (10, 4, 5), (15, 9, 5), (20, 16, 5),
  (9, 9, 3), (12, 16, 3), (15, 25, 3), (18, 9, 6), (24, 16, 6),
];

ElemAdvancedItem _lv4Hap(Random r) {
  final want = _target(r);
  final (sig, n, se) = pick(r, [for (final e in _se) if (e.$3.isEven) e]);
  final m = rnd(r, 5, 30) * 10;
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final zs = <int>{};
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        final shown = t ? Fr(sig * sig, n) : fi(sig * sig);
        return (text: 'V(X̄) = ${shown.text}이다.', truth: t, why: 'V(X̄) = {σ²/n} = {${sig * sig}/$n} = ${syo(Fr(sig * sig, n).text)}');
      case 1:
        final shown = t ? se : se * se;
        return (text: 'σ(X̄) = $shown이다.', truth: t, why: 'σ(X̄) = {σ/√{n}} = {$sig/√{$n}} = {$sig/${isqrt(n)}} = ${syo('$se')}. 분산 ${swa(se * se)} 헷갈리지 않아요');
      case 2:
        final c = pick(r, const [5, 10, 15, 20]);
        zs.add(c);
        final x = _x(m, se, c);
        final ans = pGe(c);
        final shown = t ? ans : cdf(c);
        return (text: 'P(X̄ ≥ $x) = ${d4(shown)}이다.', truth: t, why: 'X̄는 ${seul(nT(m, se))} 따르니 P(X̄ ≥ $x) = P(Z ≥ ${zT(c)}) = ${syo(d4(ans))}');
      default:
        return t
            ? (text: 'E(X̄) = $m이다.', truth: true, why: '표본평균의 평균은 모평균과 같아요')
            : (text: 'E(X̄) = ${Fr(m, n).text}이다.', truth: false, why: '표본평균의 평균은 모평균 $m 그대로예요. n으로 나누는 것은 분산이에요');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('정규분포 ${seul(nT(m, sig))} 따르는 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균을 X̄라 할 때,', stmts,
      '표본평균은 평균 그대로, 분산 {1/n}배, 표준편차 {1/√{n}}배예요. 확률은 σ(X̄)로 표준화해요.',
      figure: normTable(zs.isEmpty ? [10] : zs));
}

ElemAdvancedItem _lv4Length(Random r) {
  final k = rnd(r, 2, 3);
  final se1 = k * rnd(r, 1, 4);
  final n1 = pick(r, const [16, 25, 36, 49, 64, 100]);
  final l1 = 2 * 196 * se1;
  final l2 = 2 * 258 * se1 ~/ k;
  final wrong = [d2(2 * 258 * se1), d2(2 * 196 * se1 ~/ k), d2(258 * se1 ~/ k), d2(l1), d2(2 * 258 * se1 * k)];
  final p = strPick(r, '어느 모집단에서 크기가 $n1인 표본을 임의추출하여 구한 모평균에 대한 신뢰도 95%의 신뢰구간의 길이가 ${d2(l1)}이다. 같은 모집단에서 크기가 ${n1 * k * k}인 표본을 임의추출하여 구한 모평균에 대한 신뢰도 99%의 신뢰구간의 길이는? '
      '(단, 모표준편차는 같고, Z가 표준정규분포를 따르는 확률변수일 때, P(|Z| ≤ 1.96) = 0.95, P(|Z| ≤ 2.58) = 0.99로 계산한다.)', d2(l2), wrong,
      '2 × 1.96 × {σ/√{$n1}} = ${sira(d2(l1))} {σ/√{$n1}} = ${syo('$se1')}. 표본의 크기가 ${k * k}배면 {σ/√{n}}는 {1/$k}배라 2 × 2.58 × {$se1/$k} = ${syo(d2(l2))}');
  return _trig(p, '신뢰구간의 길이 2k{σ/√{n}}에서 바뀐 것만 따로 곱해요. 신뢰도는 k, 표본의 크기는 {1/√{n}}로 들어가요.');
}

ElemAdvancedItem _lv4Compare(Random r) {
  final (sig, n, se) = pick(r, _se);
  final xbar = rnd(r, 3 * sig, 3 * sig + 100);
  final len = 2 * 196 * se, half = 196 * se, wrong2 = 2 * 196 * sig;
  final variant = r.nextInt(4);
  return _compare('모표준편차가 $sig인 정규분포를 따르는 모집단에서 크기가 $n인 표본을 임의추출하여 구한 표본평균이 $xbar일 때, 모평균에 대한 신뢰도 95%의 신뢰구간의 길이를', variant, (
    '풀이 1: 신뢰구간의 길이는 2 × 1.96 × {$sig/√{$n}} = ${d2(len)}이다.',
    '풀이 2: 신뢰구간은 $xbar − 1.96 × $se ≤ m ≤ $xbar + 1.96 × $se이므로 길이는 ${d2(xbar * 100 + half)} − ${d2(xbar * 100 - half)} = ${d2(len)}이다.',
  ), (
    '풀이 1: 신뢰구간의 길이는 1.96 × {$sig/√{$n}} = ${d2(half)}이다.',
    '풀이 2: 신뢰구간은 $xbar − 1.96 × $sig ≤ m ≤ $xbar + 1.96 × $sig이므로 길이는 ${d2(wrong2)}이다.',
  ), _whys(d2(len), '공식 2k{σ/√{n}}와 두 끝 값의 차가 같아요.', '반 길이 k{σ/√{n}}만 구했어요. 길이는 그 두 배예요.',
      '모표준편차 σ를 그대로 썼어요. 표본평균의 표준편차 {σ/√{n}}를 써야 해요.'),
      '신뢰구간의 길이에는 표본평균 x̄가 들어가지 않아요. 2k{σ/√{n}}만 보면 돼요.', note: '(단, P(|Z| ≤ 1.96) = 0.95로 계산한다.)');
}

ElemAdvancedItem h3StatLv4(Random r, int i) => switch (i % 3) { 0 => _lv4Hap(r), 1 => _lv4Length(r), _ => _lv4Compare(r) };

// ───────────────────────── Lv 5 ─────────────────────────

/// 조건 (가) f(a) = f(b), (나) P(X ≥ c) = p → P(X ≤ e).
ElemAdvancedItem _lv5Sym(Random r) {
  while (true) {
    final (m, s) = _ms(r);
    final d = rnd(r, 1, 3 * s);
    final t1 = pick(r, const [5, 10, 15, 20]);
    final t2 = pick(r, const [-15, -10, -5, 5, 10, 15, 20]);
    if (t1 == t2) continue;
    final c = _x(m, s, t1), e = _x(m, s, t2);
    final ans = cdf(t2);
    final p = probPick(r, '정규분포 N(m, σ²)을 따르는 확률변수 X의 확률밀도함수 f(x)가 다음 조건을 만족시킨다.\n(가) f(${m - d}) = f(${m + d})\n(나) P(X ≥ $c) = ${d4(pGe(t1))}\nP(X ≤ $e)의 값을 주어진 표준정규분포표를 이용하여 구한 것은? (단, σ > 0)',
        ans, [pGe(t2), phi(t2), cdf(-t2), cdf(t1)],
        '(가)에서 정규분포곡선은 직선 x = {(${m - d} + ${m + d})/2} = $m에 대하여 대칭이라 m = ${syo('$m')}. (나)에서 P(0 ≤ Z ≤ {($c − $m)/σ}) = ${sira(d4(phi(t1)))} {${c - m}/σ} = ${zT(t1)}, σ = ${syo('$s')}. '
        'P(X ≤ $e) = P(Z ≤ ${zT(t2)}) = ${syo(d4(ans))}',
        figure: normTable([t1, t2]));
    return _trig(p, '확률밀도함수의 값이 같은 두 점의 한가운데가 평균 m이에요. 그다음 주어진 확률로 표에서 z를 찾아 σ를 정해요.');
  }
}

/// 두 정규분포의 표준화 비교: P(X ≤ a) = P(Y ≥ b) → Y의 평균 → P(Y ≤ c).
ElemAdvancedItem _lv5Two(Random r) {
  while (true) {
    final (m1, s1) = _ms(r);
    final s2 = pick(r, const [2, 4, 6, 8, 10]);
    if (s1 == s2) continue;
    final t = pick(r, const [5, 10, 15, 20]);
    final a = _x(m1, s1, t);
    final m2 = pick(r, const [30, 40, 50, 60, 70, 80, 100]);
    final b = m2 - t * s2 ~/ 10;
    final t3 = pick(r, const [-15, -10, -5, 5, 10, 15, 20]);
    final c = _x(m2, s2, t3);
    final ans = cdf(t3);
    final p = probPick(r, '두 확률변수 X, Y가 각각 정규분포 ${nT(m1, s1)}, N(m, $s2²)을 따르고 P(X ≤ $a) = P(Y ≥ $b)일 때, P(Y ≤ $c)의 값을 주어진 표준정규분포표를 이용하여 구한 것은?',
        ans, [pGe(t3), phi(t3), cdf(-t3)],
        'P(X ≤ $a) = P(Z ≤ {($a − $m1)/$s1}) = P(Z ≤ ${zT(t)})이고 P(Y ≥ $b) = ${syo('P(Z ≥ {($b − m)/$s2})')}. 대칭이라 {($b − m)/$s2} = −${zT(t)}, m = ${syo('$m2')}. '
        'P(Y ≤ $c) = P(Z ≤ ${zT(t3)}) = ${syo(d4(ans))}',
        figure: normTable([t, t3]));
    return _trig(p, '서로 다른 두 정규분포는 각자 표준화해야 비교할 수 있어요. 같은 확률이면 표준화한 z가 같거나(같은 쪽) 부호만 반대(반대쪽)예요.');
  }
}

/// 신뢰도 99% · 95% 신뢰구간의 길이가 L 이하가 되는 표본의 크기의 최솟값.
(int, int, int, int) _minN(Random r) {
  while (true) {
    final pct = r.nextBool() ? 95 : 99;
    final k = pct == 95 ? 196 : 258;
    final sig = pick(r, const [4, 5, 6, 8, 10, 12, 15, 20]);
    final len = rnd(r, 2, 8);
    // n ≥ (2kσ / (100 L))²
    final num = 2 * k * sig, den = 100 * len;
    final need = (num * num + den * den - 1) ~/ (den * den);
    if (need < 4 || need > 2000) continue;
    return (pct, sig, len, need);
  }
}

int _ceilSq(int num, int den) => (num * num + den * den - 1) ~/ (den * den);

ElemAdvancedItem _lv5MinN(Random r) {
  final (pct, sig, len, need) = _minN(r);
  final k = pct == 95 ? '1.96' : '2.58';
  final p = numQ('모표준편차가 $sig인 정규분포를 따르는 모집단에서 크기가 n인 표본을 임의추출하여 모평균을 신뢰도 $pct%로 추정할 때, 신뢰구간의 길이가 $len 이하가 되도록 하는 자연수 n의 최솟값은? '
      '(단, Z가 표준정규분포를 따르는 확률변수일 때, ${pct == 95 ? 'P(|Z| ≤ 1.96) = 0.95' : 'P(|Z| ≤ 2.58) = 0.99'}로 계산한다.)', need,
      '2 × $k × {$sig/√{n}} ≤ $len에서 √{n} ≥ ${syo('{(2 × $k × $sig)/$len}')}. 양변을 제곱한 ({(2 × $k × $sig)/$len})²은 ${need - 1}보다 크고 $need 이하라 n의 최솟값은 ${syo('$need')}');
  return _trig(p, '길이 조건은 「2k{σ/√{n}} ≤ L」 한 줄로 세우고, √{n}에 대해 풀어 제곱해요. 최솟값은 올림해요.');
}

ElemAdvancedItem _lv5Compare(Random r) {
  while (true) {
    final (pct, sig, len, need) = _minN(r);
    final k = pct == 95 ? 196 : 258, ko = pct == 95 ? 258 : 196;
    final bad1 = _ceilSq(2 * ko * sig, 100 * len);
    final bad2 = _ceilSq(k * sig, 100 * len);
    if (bad1 == need || bad2 == need) continue;
    final kt = d2(k), kot = d2(ko);
    final variant = r.nextInt(4);
    return _compare('모표준편차가 $sig인 정규분포를 따르는 모집단에서 크기가 n인 표본을 임의추출하여 모평균을 신뢰도 $pct%로 추정할 때, 신뢰구간의 길이가 $len 이하가 되도록 하는 자연수 n의 최솟값을', variant, (
      '풀이 1: 2 × $kt × {$sig/√{n}} ≤ $len에서 n ≥ ({(2 × $kt × $sig)/$len})²이므로 최솟값은 $need이다.',
      '풀이 2: 반 길이 $kt × {$sig/√{n}} ≤ ${Fr(len, 2).text}에서 n ≥ ({(2 × $kt × $sig)/$len})²이므로 최솟값은 $need이다.',
    ), (
      '풀이 1: 2 × $kot × {$sig/√{n}} ≤ $len에서 n ≥ ({(2 × $kot × $sig)/$len})²이므로 최솟값은 $bad1이다.',
      '풀이 2: $kt × {$sig/√{n}} ≤ $len에서 n ≥ ({($kt × $sig)/$len})²이므로 최솟값은 $bad2이다.',
    ), _whys('$need', '길이로 세우든 반 길이로 세우든 같은 부등식이에요.', '신뢰도 $pct%인데 k = ${seul(kot)} 썼어요.', '반 길이를 길이 ${swa('$len')} 비교했어요. 반 길이는 ${Fr(len, 2).text} 이하여야 해요.'),
        '신뢰도에 맞는 k를 먼저 확인하고, 「길이 = 2 × 반 길이」를 지켜 부등식을 세워요.', note: '(단, P(|Z| ≤ 1.96) = 0.95, P(|Z| ≤ 2.58) = 0.99로 계산한다.)');
  }
}

/// 두 정규분포 ㄱ·ㄴ·ㄷ: X ~ N(m, σ²), Y ~ N(m + d, (2σ)²).
ElemAdvancedItem _lv5Hap(Random r) {
  final want = _target(r);
  final m = pick(r, const [40, 50, 60, 70, 80]);
  final s = pick(r, const [2, 3, 4, 5]);
  final d = pick(r, const [0, 5, 10, 20]);
  final kinds = ([0, 1, 2, 3]..shuffle(r)).take(3).toList();
  final zs = <int>{5, 10, 20};
  HapStmt make(int k, bool t) {
    switch (k) {
      case 0:
        return t
            ? (text: 'P(${m - s} ≤ X ≤ ${m + s}) = P(${m + d - 2 * s} ≤ Y ≤ ${m + d + 2 * s})이다.', truth: true, why: '두 확률 모두 표준화하면 P(−1 ≤ Z ≤ 1) = 0.6826이에요')
            : (text: 'P(${m - s} ≤ X ≤ ${m + s}) = P(${m + d - s} ≤ Y ≤ ${m + d + s})이다.', truth: false,
                why: 'Y의 표준편차는 ${2 * s}라 P(${m + d - s} ≤ Y ≤ ${m + d + s}) = P(−0.5 ≤ Z ≤ 0.5) = 0.3830이고, X 쪽은 0.6826이에요');
      case 1:
        return t
            ? (text: 'P(X ≥ ${m + 2 * s}) < P(Y ≥ ${m + d + 2 * s})이다.', truth: true,
                why: 'P(X ≥ ${m + 2 * s}) = P(Z ≥ 2) = 0.0228, P(Y ≥ ${m + d + 2 * s}) = P(Z ≥ 1) = 0.1587이에요')
            : (text: 'P(X ≥ ${m + 2 * s}) > P(Y ≥ ${m + d + 2 * s})이다.', truth: false,
                why: 'P(X ≥ ${m + 2 * s}) = P(Z ≥ 2) = 0.0228이 P(Y ≥ ${m + d + 2 * s}) = P(Z ≥ 1) = 0.1587보다 작아요');
      case 2:
        return t
            ? (text: 'P(X ≤ ${m + 2 * s}) = P(Y ≤ ${m + d + 4 * s})이다.', truth: true, why: '두 확률 모두 표준화하면 P(Z ≤ 2) = 0.9772예요')
            : (text: 'P(X ≤ ${m + 2 * s}) = P(Y ≤ ${m + d + 2 * s})이다.', truth: false,
                why: 'X 쪽은 P(Z ≤ 2) = 0.9772, Y 쪽은 표준편차가 ${2 * s}라 P(Z ≤ 1) = 0.8413이에요');
      default:
        final ans = cdf(10) - cdf(-20);
        return t
            ? (text: 'P(${m + d - 4 * s} ≤ Y ≤ ${m + d + 2 * s}) = ${d4(ans)}이다.', truth: true, why: 'Y를 표준화하면 P(−2 ≤ Z ≤ 1) = 0.4772 + 0.3413 = 0.8185예요')
            : (text: 'P(${m + d - 4 * s} ≤ Y ≤ ${m + d + 2 * s}) = ${d4(cdf(10))}이다.', truth: false,
                why: 'P(−2 ≤ Z ≤ 1) = 0.4772 + 0.3413 = 0.8185예요. 왼쪽 끝이 −2라서 0.5 전체가 아니라 0.4772만 더해요');
    }
  }

  final stmts = [for (var j = 0; j < 3; j++) make(kinds[j], want[j])];
  return _hap('두 확률변수 X, Y가 각각 정규분포 ${nT(m, s)}, ${seul(nT(m + d, 2 * s))} 따를 때,', stmts,
      '두 정규분포를 비교할 때는 값끼리 비교하지 말고, 각자 표준화한 z끼리 비교해요.', figure: normTable(zs));
}

ElemAdvancedItem h3StatLv5(Random r, int i) => switch (i % 5) {
      0 => _lv5Sym(r),
      1 => _lv5Two(r),
      2 => _lv5MinN(r),
      3 => _lv5Compare(r),
      _ => _lv5Hap(r),
    };

final ElemAdvancedLadder h3StatLadder = ElemAdvancedLadder(
  unitId: 'h3-stat',
  treeId: '고3-통계-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '기댓값 · 분산 ㄱ·ㄴ·ㄷ · 두 상수가 있는 확률분포 · 풀이 비교(V(aX + b))',
      summary: '일차변환과 이항분포의 평균 · 분산을 ㄱ·ㄴ·ㄷ으로 판단하고, 모르는 확률이 둘인 표를 E(X) 조건과 연립하고, V(aX + b)를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 기댓값 · 분산 · 이항분포', '두 상수가 있는 확률분포 표', '풀이 1 vs 풀이 2 V(aX + b)'],
      seconds: 80,
      gen: h3StatLv2,
      guideSource: h3StatGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '정규분포 ㄱ·ㄴ·ㄷ · 두 조건으로 m, σ 구하기 · 풀이 비교(꼬리 확률)',
      summary: '정규분포의 대칭과 표준화를 ㄱ·ㄴ·ㄷ으로 판단하고, 확률 두 개로 평균과 표준편차를 구하고, 꼬리 확률을 구한 두 풀이(표준화 vs 대칭)를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 정규분포의 대칭 · 표준화', '두 조건으로 m, σ 구하기', '풀이 1 vs 풀이 2 꼬리 확률'],
      seconds: 100,
      gen: h3StatLv3,
      guideSource: h3StatGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '표본평균 ㄱ·ㄴ·ㄷ · 표본의 크기와 신뢰도가 바뀐 신뢰구간 · 풀이 비교(신뢰구간의 길이)',
      summary: '표본평균의 평균 · 분산 · 확률을 ㄱ·ㄴ·ㄷ으로 판단하고, 표본의 크기와 신뢰도가 함께 바뀔 때 신뢰구간의 길이를 구하고, 길이를 구한 두 풀이를 비교해요.',
      typeTitles: const ['ㄱ·ㄴ·ㄷ 표본평균의 분포', '표본의 크기 · 신뢰도와 신뢰구간의 길이', '풀이 1 vs 풀이 2 신뢰구간의 길이'],
      seconds: 120,
      gen: h3StatLv4,
      guideSource: h3StatGuideLv4,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.challenge,
      title: '대칭성 확률 비교 · 두 정규분포의 표준화 · 표본의 크기의 최솟값 · 풀이 비교',
      summary: '수능 · 모의고사 28 · 29 · 30번 수준이에요. 조건 (가) · (나)로 정규분포를 정해 확률을 구하고, 두 정규분포를 표준화해 비교하고, '
          '신뢰구간의 길이 조건을 만족시키는 표본의 크기의 최솟값을 구하고, 두 풀이를 비교해요.',
      typeTitles: const ['조건 (가) · (나)와 정규분포의 대칭성', '두 정규분포의 표준화 비교', '신뢰구간의 길이와 표본의 크기의 최솟값', '풀이 1 vs 풀이 2 표본의 크기', 'ㄱ·ㄴ·ㄷ 두 정규분포'],
      seconds: 150,
      gen: h3StatLv5,
      guideSource: h3StatGuideLv5,
    ),
  ],
);
