/// 고3 「확률과 통계」 3단원 「통계」 공용 도구: 확률분포 표, 표준정규분포표, 소수 글, 받침 조사, 정규분포 확률 계산.
///
/// 표기 규칙(교과서와 같음)
/// - 기댓값 · 분산 · 표준편차는 `E(X)` · `V(X)` · `σ(X)`, 이항분포는 `B(n, p)`, 정규분포는 `N(m, σ²)` · `N(50, 4²)`로 쓴다.
/// - 표본평균은 `X̄`(위 줄), 그 값은 `x̄`, 분수는 쌓은 분수 `{a/b}`, 근호는 `√{n}`, 거듭제곱은 진짜 위첨자(`σ²` · `X²`)로 쓴다.
/// - 표준정규분포표 값은 문제마다 그림(표)으로 함께 준다: P(0 ≤ Z ≤ 0.5) = 0.1915, 1 → 0.3413, 1.5 → 0.4332, 2 → 0.4772, 2.5 → 0.4938, 3 → 0.4987.
///   신뢰구간은 P(|Z| ≤ 1.96) = 0.95, P(|Z| ≤ 2.58) = 0.99를 문제에 적어 준다.
/// - 확률은 소수 넷째 자리까지(0.8413), 신뢰구간 끝 값은 소수 둘째 자리까지 쓴다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「확률질량함수」 · 「확률밀도함수」 · 「표준화」 · 「신뢰구간」처럼 교과서 용어만 쓴다.
/// - 단원 파일은 고3 「경우의 수」 도구에 기대지 않는다(고2 [high2_integ_kit]만 쓴다). 따로 반영할 수 있게 하기 위해서다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

// ───────────────────────── 기호 ─────────────────────────

/// 표본평균 X̄ · 그 값 x̄.
const String kXbar = 'X\u0304';
const String kxbar = 'x\u0304';

/// 이항계수 ₙCᵣ 값.
int binom(int n, int r) {
  if (r < 0 || r > n) return 0;
  var v = 1;
  for (var i = 1; i <= r; i++) {
    v = v * (n - r + i) ~/ i;
  }
  return v;
}

const String _subDigits = '₀₁₂₃₄₅₆₇₈₉';

/// 아래 첨자 수: 5 → ₅.
String sbs(int v) => [for (final ch in '$v'.split('')) _subDigits['0123456789'.indexOf(ch)]].join();

/// 일차식 aX + b 글: (2, 1) → 2X + 1, (−1, 3) → −X + 3, (3, 0) → 3X.
String linT(int a, int b, [String v = 'X']) {
  final head = a == 1 ? v : (a == -1 ? '−$v' : '${numText(a)}$v');
  if (b == 0) return head;
  return b > 0 ? '$head + $b' : '$head − ${-b}';
}

/// B(n, p) 글.
String bT(int n, Fr p) => 'B($n, ${p.text})';

/// N(m, σ²) 글: σ는 정수(N(50, 4²)), 표준정규분포는 N(0, 1).
String nT(int m, int s) => s == 1 && m == 0 ? 'N(0, 1)' : 'N(${numText(m)}, $s²)';

/// 분수(유리수) 글.
String frT(Fr f) => f.text;

// ───────────────────────── 소수 ─────────────────────────

/// 만분의 값(0 ~ 10000)을 소수 넷째 자리 글로: 8413 → 0.8413, 5000 → 0.5000.
String d4(int v) {
  final neg = v < 0;
  final a = v.abs();
  final s = '${a ~/ 10000}.${(a % 10000).toString().padLeft(4, '0')}';
  return neg ? '−$s' : s;
}

/// 백분의 값을 소수 둘째 자리까지(끝의 0은 지운다): 9608 → 96.08, 250 → 2.5, 10000 → 100.
String d2(int v) {
  final neg = v < 0;
  final a = v.abs();
  final ip = a ~/ 100, fp = a % 100;
  var s = fp == 0 ? '$ip' : '$ip.${fp.toString().padLeft(2, '0')}';
  if (s.contains('.') && s.endsWith('0')) s = s.substring(0, s.length - 1);
  return neg ? '−$s' : s;
}

/// 십분의 값(표준화한 값 z)을 글로: 15 → 1.5, 20 → 2, −5 → −0.5.
String zT(int t) {
  final neg = t < 0;
  final a = t.abs();
  final s = a % 10 == 0 ? '${a ~/ 10}' : '${a ~/ 10}.${a % 10}';
  return neg ? '−$s' : s;
}

// ───────────────────────── 표준정규분포 ─────────────────────────

/// P(0 ≤ Z ≤ z) × 10000 (z는 십분의 값).
const Map<int, int> kPhi = {0: 0, 5: 1915, 10: 3413, 15: 4332, 20: 4772, 25: 4938, 30: 4987};

/// 표에 있는 z(십분의 값, 양수).
const List<int> kZs = [5, 10, 15, 20, 25, 30];

int phi(int t) => t >= 0 ? kPhi[t]! : kPhi[-t]!;

/// P(Z ≤ z) × 10000.
int cdf(int t) => t >= 0 ? 5000 + kPhi[t]! : 5000 - kPhi[-t]!;

/// P(a ≤ Z ≤ b) × 10000.
int pBetween(int a, int b) => cdf(b) - cdf(a);

/// P(Z ≥ z) × 10000.
int pGe(int t) => 10000 - cdf(t);

/// 표준정규분포표 그림: 필요한 z(양수, 십분의 값)를 모두 담은 4칸.
ElemTableFigure normTable(Iterable<int> need) {
  final want = {for (final t in need) t.abs()}..remove(0);
  final cols = <int>[...want];
  for (final t in kZs) {
    if (cols.length >= 4) break;
    if (!cols.contains(t)) cols.add(t);
  }
  cols.sort();
  return ElemTableFigure(['z', for (final t in cols) _zTab(t)], [
    ['P(0 ≤ Z ≤ z)', for (final t in cols) d4(kPhi[t]!)],
  ]);
}

String _zTab(int t) => '${t ~/ 10}.${t % 10}';

/// 확률분포 표 그림: X의 값과 P(X = x), 끝 칸은 합계 1.
ElemTableFigure distTable(List<String> xs, List<String> ps, {String v = 'X'}) => ElemTableFigure([
      v,
      ...xs,
      '합계',
    ], [
      ['P($v = ${v.toLowerCase()})', ...ps, '1'],
    ]);

/// 표를 문제 안에서 부르는 말.
const String kTableNote = '(단, 주어진 표준정규분포표를 이용한다.)';

// ───────────────────────── 받침 조사 ─────────────────────────

/// 읽는 소리의 끝소리: 'T' 받침(ㄹ 아님) · 'R' ㄹ 받침 · 'F' 받침 없음 · null 모름.
/// x̄ · X̄ 「바」, σ 「시그마」, % 「퍼센트」, 위첨자 「제곱」, 분수 {a/b}는 「b분의 a」라 분자의 끝소리,
/// 괄호는 안쪽 끝, 수는 끝자리(1 · 7 · 8 → ㄹ, 0 · 3 · 6 → 받침), 단위 kg · g 「그램」, cm 「센티미터」.
String? _tb(String x) {
  final t = x.trimRight();
  if (t.isEmpty) return null;
  final c = t[t.length - 1];
  if (RegExp(r'\d\s?(m|cm|km|mm)$').hasMatch(t)) return 'F';
  if (RegExp(r'\d\s?(kg|g)$').hasMatch(t)) return 'T';
  if (c == '\u0304' || c == 'σ' || c == '%') return 'F';
  if (c == ')') {
    var d = 0, i = t.length - 1;
    for (; i >= 0; i--) {
      if (t[i] == ')') d++;
      if (t[i] == '(') {
        d--;
        if (d == 0) break;
      }
    }
    if (i > 0) {
      final inner = t.substring(i);
      final p = t[i - 1];
      final cu = p.codeUnitAt(0);
      if (p == ' ' && RegExp(r'[≤≥<>≠=]|은 |는 ').hasMatch(inner)) return _tb(t.substring(0, i - 1));
      if (((cu >= 0xAC00 && cu <= 0xD7A3) || p == '」') && RegExp('[가-힣]').hasMatch(inner)) return _tb(t.substring(0, i));
    }
    return _tb(t.substring(0, t.length - 1));
  }
  if (c == '}') {
    var d = 0, i = t.length - 1;
    for (; i >= 0; i--) {
      if (t[i] == '}') d++;
      if (t[i] == '{') {
        d--;
        if (d == 0) break;
      }
    }
    if (i < 0) return null;
    final inner = t.substring(i + 1, t.length - 1);
    if (t.substring(0, i).endsWith('^')) return 'T';
    var dd = 0, sl = -1;
    for (var q = 0; q < inner.length; q++) {
      if (inner[q] == '{') dd++;
      if (inner[q] == '}') dd--;
      if (inner[q] == '/' && dd == 0) sl = q;
    }
    return _tb(sl >= 0 ? inner.substring(0, sl) : inner);
  }
  if ('²³⁴⁵⁶⁷⁸⁹⁰¹ⁿᵐˣʳ'.contains(c)) return 'T';
  if (c == '!') return 'R';
  if ('□○|'.contains(c)) return 'F';
  if ('0123456789'.contains(c)) return '178'.contains(c) ? 'R' : ('036'.contains(c) ? 'T' : 'F');
  if ('πθ°'.contains(c)) return 'F';
  if (c == '」') return _tb(t.substring(0, t.length - 1));
  if ('lrLR'.contains(c)) return 'R';
  if ('mnMN'.contains(c)) return 'T';
  if (RegExp('[A-Za-z]').hasMatch(c)) return 'F';
  final cu = c.codeUnitAt(0);
  if (cu >= 0xAC00 && cu <= 0xD7A3) {
    final k = (cu - 0xAC00) % 28;
    return k == 0 ? 'F' : (k == 8 ? 'R' : 'T');
  }
  return null;
}

/// 받침이 있는가(읽는 소리 기준, [_tb]).
bool sb(Object w) {
  final r = _tb('$w');
  return r == 'T' || r == 'R';
}

bool _rieul(String t) => _tb(t) == 'R';

String syo(Object w) => '$w${sb(w) ? '이에요' : '예요'}';
String sen(Object w) => '$w${sb(w) ? '은' : '는'}';
String sga(Object w) => '$w${sb(w) ? '이' : '가'}';
String seul(Object w) => '$w${sb(w) ? '을' : '를'}';
String swa(Object w) => '$w${sb(w) ? '과' : '와'}';
String sro(Object w) {
  final t = '$w'.trimRight();
  if (sb(w) && _rieul(t)) return '$w로';
  return '$w${sb(w) ? '으로' : '로'}';
}

/// 식 · 수 뒤의 이라 · 이면 · 이고는 온전한 꼴(5이라 · E(X)이면). 한글 낱말 뒤만 받침에 따라 줄인다.
bool _full(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return true;
  final c = t.codeUnitAt(t.length - 1);
  return !(c >= 0xAC00 && c <= 0xD7A3) || sb(w);
}

String sira(Object w) => '$w${_full(w) ? '이라' : '라'}';
String smyeon(Object w) => '$w${_full(w) ? '이면' : '면'}';
String sgo(Object w) => '$w${_full(w) ? '이고' : '고'}';

// ───────────────────────── 문항 ─────────────────────────

/// 글 답 5지선다: 오답은 정답과 다른 것만, 모자라면 [pad]에서 채운다.
ElemProblem strPick(Random r, String prompt, String ans, Iterable<String> wrong, String why, {ElemFigure? figure, Iterable<String> pad = const []}) {
  final ws = <String>[];
  for (final w in [...wrong, ...pad]) {
    if (w == ans || ws.contains(w) || w.isEmpty) continue;
    ws.add(w);
    if (ws.length == 4) break;
  }
  return h1Choice(r, prompt, ans, ws, why, figure: figure);
}

/// 확률(만분의 값) 5지선다: 흔한 실수 값을 먼저, 모자라면 표의 다른 값으로 채운다(0 이하 · 1 이상은 뺀다).
ElemProblem probPick(Random r, String prompt, int ans, Iterable<int> wrong, String why, {ElemFigure? figure}) {
  final pool = <int>[...wrong, for (final t in kZs) 5000 + kPhi[t]!, for (final t in kZs) 5000 - kPhi[t]!, for (final t in kZs) kPhi[t]!];
  final ws = <String>[];
  for (final v in pool) {
    if (v <= 0 || v >= 10000 || v == ans) continue;
    final s = d4(v);
    if (ws.contains(s)) continue;
    ws.add(s);
    if (ws.length == 4) break;
  }
  return h1Choice(r, prompt, d4(ans), ws, why, figure: figure);
}

/// 정수 답 5지선다(음수 가능): 흔한 실수 값을 먼저, 모자라면 가까운 수로 채운다.
ElemProblem intPick(Random r, String prompt, int ans, Iterable<int> wrong, String why, {ElemFigure? figure, bool positive = true}) {
  final ws = <String>[];
  for (final v in [...wrong, ans + 1, ans - 1, ans * 2, ans + 2, ans - 2, ans + 3, ans + 5]) {
    if (v == ans || (positive && v <= 0)) continue;
    final s = numText(v);
    if (ws.contains(s)) continue;
    ws.add(s);
    if (ws.length == 4) break;
  }
  return h1Choice(r, prompt, numText(ans), ws, why, figure: figure);
}

/// 유리수 답: 0 이상의 정수면 숫자 입력, 아니면 5지선다(분수면 「(기약분수로)」).
ElemProblem frAns(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) =>
    frOrSigned(r, prompt, ans, wrong, why, figure: figure);

/// 확률분포: 값과 확률(분수) 목록.
typedef Dist = (List<int>, List<Fr>);

Fr distE(Dist d) {
  var s = fi(0);
  for (var i = 0; i < d.$1.length; i++) {
    s = s + fi(d.$1[i]) * d.$2[i];
  }
  return s;
}

Fr distE2(Dist d) {
  var s = fi(0);
  for (var i = 0; i < d.$1.length; i++) {
    s = s + fi(d.$1[i] * d.$1[i]) * d.$2[i];
  }
  return s;
}

Fr distV(Dist d) {
  final e = distE(d);
  return distE2(d) - e * e;
}

/// 분모 [den]인 양의 분자 [k]개(합 den).
List<int> splitInto(Random r, int den, int k) {
  while (true) {
    final cuts = <int>{};
    while (cuts.length < k - 1) {
      cuts.add(rnd(r, 1, den - 1));
    }
    final s = [0, ...cuts.toList()..sort(), den];
    final parts = [for (var i = 0; i < k; i++) s[i + 1] - s[i]];
    if (parts.every((p) => p > 0)) return parts;
  }
}

/// 정수 제곱근(완전제곱수가 아니면 −1).
int isqrt(int v) {
  if (v < 0) return -1;
  final s = sqrt(v).round();
  return s * s == v ? s : -1;
}
