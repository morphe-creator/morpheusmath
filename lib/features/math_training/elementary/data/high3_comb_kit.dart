/// 고3 「확률과 통계」 1단원 「경우의 수」 공용 도구: 순열 · 조합 · 중복순열 · 중복조합 기호 글, 계승, 받침 조사, 도로망 그림.
///
/// 표기 규칙(교과서와 같음)
/// - 기호는 진짜 아래 첨자로 쓴다: `₅P₂` · `₅C₂` · `₃Π₄`(중복순열) · `₃H₄`(중복조합), 일반형은 `ₙPᵣ` · `ₙCᵣ` · `ₙΠᵣ` · `ₙHᵣ`.
/// - 계승은 `5!`, 같은 것이 있는 순열은 쌓은 분수 `{7!/3!2!}`(1!은 쓰지 않는다), 거듭제곱은 진짜 위첨자(`3⁴`, `(a + b)⁶`).
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「원순열」 · 「중복순열」 · 「같은 것이 있는 순열」 · 「중복조합」 · 「이항계수」처럼 교과서 용어만 쓴다.
/// - 단원 파일은 고2 단원 도구에 기대지 않는다(고1 · 고2 미적분 공용 도구 [high2_integ_kit]만 쓴다). 따로 반영할 수 있게 하기 위해서다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_gen_kit.dart' show hasBatchim;
import 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_integ_kit.dart';

// ───────────────────────── 수 ─────────────────────────

/// ₙCᵣ (0 ≤ r ≤ n, 그 밖은 0).
int comb(int n, int r) {
  if (r < 0 || r > n || n < 0) return 0;
  var v = 1;
  for (var i = 1; i <= r; i++) {
    v = v * (n - r + i) ~/ i;
  }
  return v;
}

/// ₙHᵣ = ₙ₊ᵣ₋₁Cᵣ.
int hcomb(int n, int r) => r == 0 ? 1 : comb(n + r - 1, r);

/// 같은 것이 있는 순열의 수 {n!/a!b!…}.
int multi(List<int> counts) {
  var n = 0, v = 1;
  for (final c in counts) {
    for (var i = 1; i <= c; i++) {
      n++;
      v = v * n ~/ i;
    }
  }
  return v;
}

// ───────────────────────── 글 ─────────────────────────

const String _subDigits = '₀₁₂₃₄₅₆₇₈₉';

/// 아래 첨자 글: 5 → ₅, 12 → ₁₂, 'n' → ₙ, 'r' → ᵣ, 'n+1' → ₙ₊₁.
String sb(Object v) {
  final b = StringBuffer();
  for (final ch in '$v'.split('')) {
    final d = '0123456789'.indexOf(ch);
    if (d >= 0) {
      b.write(_subDigits[d]);
    } else {
      b.write(switch (ch) { 'n' => 'ₙ', 'r' => 'ᵣ', 'k' => 'ₖ', '+' => '₊', '−' || '-' => '₋', _ => ch });
    }
  }
  return b.toString();
}

/// 순열 ₙPᵣ.
String pT(Object n, Object r) => '${sb(n)}P${sb(r)}';

/// 조합 ₙCᵣ.
String cT(Object n, Object r) => '${sb(n)}C${sb(r)}';

/// 중복순열 ₙΠᵣ.
String piT(Object n, Object r) => '${sb(n)}Π${sb(r)}';

/// 중복조합 ₙHᵣ.
String hT(Object n, Object r) => '${sb(n)}H${sb(r)}';

/// 위첨자 거듭제곱 글: pw2(3, 4) → 3⁴, 지수 1이면 밑만.
String pwT(Object b, int e) => e == 1 ? '$b' : '$b${sup(e)}';

/// 계승 곱 글(1!은 뺀다): [3, 2, 1] → 3!2!.
String factsT(List<int> cs) => [for (final c in cs) if (c > 1) '$c!'].join();

/// 같은 것이 있는 순열 식 {n!/a!b!}(나누는 계승이 없으면 n!).
String multiT(List<int> counts) {
  final n = counts.fold(0, (a, b) => a + b);
  final den = factsT(counts);
  return den.isEmpty ? '$n!' : '{$n!/$den}';
}

/// 1부터 n까지의 집합 글 {1, 2, …, n}.
String upTo(int n) => n <= 6 ? '{${[for (var i = 1; i <= n; i++) i].join(', ')}}' : '{1, 2, 3, …, $n}';

/// 문자 n개 나열 글: a, a, b, b, b.
String lettersT(List<String> xs) => xs.join(', ');

// ───────────────────────── 받침 조사 ─────────────────────────

/// 읽는 소리로 받침을 판단한다: `5!` 팩토리얼(ㄹ), 위첨자 지수는 「…제곱」, `ₙ` 엔 · `ᵣ` 알, 아래 첨자 숫자는 그 수.
bool cb(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return false;
  final last = t[t.length - 1];
  if (last == '!') return true;
  if ('⁰¹²³⁴⁵⁶⁷⁸⁹ⁿ'.contains(last)) return true;
  if (last == 'ₙ' || last == 'ᵣ') return true;
  if (last == 'ₖ') return false;
  if (_subDigits.contains(last)) {
    var i = t.length;
    while (i > 0 && _subDigits.contains(t[i - 1])) {
      i--;
    }
    return hasBatchim([for (final ch in t.substring(i).split('')) '${_subDigits.indexOf(ch)}'].join());
  }
  return fnBatchim(t);
}

/// ㄹ 받침으로 끝나는 소리(팩토리얼 · 알 · 1 · 7 · 8 · 일 · 칠 · 팔)인지.
bool _rieul(String t) {
  if (t.endsWith('!') || t.endsWith('ᵣ')) return true;
  if (RegExp(r'[178]$').hasMatch(t)) return true;
  if (RegExp('[₁₇₈]\$').hasMatch(t)) return true;
  final c = t.codeUnitAt(t.length - 1);
  return c >= 0xAC00 && c <= 0xD7A3 && (c - 0xAC00) % 28 == 8;
}

String cyo(Object w) => '$w${cb(w) ? '이에요' : '예요'}';
String cen(Object w) => '$w${cb(w) ? '은' : '는'}';
String cga(Object w) => '$w${cb(w) ? '이' : '가'}';
String ceul(Object w) => '$w${cb(w) ? '을' : '를'}';
String cwa(Object w) => '$w${cb(w) ? '과' : '와'}';
String cro(Object w) {
  final t = '$w'.trimRight();
  if (_rieul(t)) return '$w로';
  return '$w${cb(w) ? '으로' : '로'}';
}

/// 식 · 수 뒤의 이라 · 이면 · 이고는 온전한 꼴(5이라 · ₅C₂이면). 한글 낱말 뒤만 받침에 따라 줄인다.
bool _full(Object w) {
  final t = '$w'.trimRight();
  if (t.isEmpty) return true;
  final c = t.codeUnitAt(t.length - 1);
  return !(c >= 0xAC00 && c <= 0xD7A3) || cb(w);
}

String cira(Object w) => '$w${_full(w) ? '이라' : '라'}';
String cmyeon(Object w) => '$w${_full(w) ? '이면' : '면'}';
String cgo(Object w) => '$w${_full(w) ? '이고' : '고'}';

// ───────────────────────── 문항 ─────────────────────────

/// 정수 답 5지선다: 흔한 실수 값([mistakes])을 먼저, 모자라면 2배 · 절반 · 가까운 수로 채운다(음수 · 0 · 정답은 뺀다).
ElemProblem cntChoice(Random r, String prompt, int ans, List<int> mistakes, String why, {ElemFigure? figure}) {
  final wrong = <String>[];
  void add(int v) {
    if (v <= 0 || v == ans || wrong.contains('$v')) return;
    wrong.add('$v');
  }

  for (final m in mistakes) {
    add(m);
  }
  for (final v in [ans * 2, if (ans.isEven) ans ~/ 2, ans + 1, ans - 1, ans + 2, ans * 3, ans + 10]) {
    add(v);
  }
  return h1Choice(r, prompt, '$ans', wrong.take(4), why, figure: figure);
}

/// 부호가 있을 수 있는 정수 답(계수): 0 이상이면 숫자 입력, 음수면 5지선다([mistakes] 먼저).
ElemProblem coefQ(Random r, String prompt, int ans, List<int> mistakes, String why) {
  if (ans >= 0) return numQ(prompt, ans, why);
  final wrong = <String>[];
  for (final v in [...mistakes, -ans, ans * 2, ans - 1, ans + 1, ans ~/ 2, ans - 2, ans + 2, -ans + 1, -ans - 1]) {
    final t = numText(v);
    if (v == ans || wrong.contains(t)) continue;
    wrong.add(t);
  }
  return h1Choice(r, prompt, numText(ans), wrong.take(4), why);
}

// ───────────────────────── 도로망 그림 ─────────────────────────

/// 가로 [w]칸 · 세로 [h]칸 바둑판 도로망. A는 왼쪽 아래 (0, 0), B는 오른쪽 위 (w, h).
/// [marks]는 이름표를 다는 교차점(대문자 한 글자), [blocked]는 지날 수 없는 도로(점선, 교차점 좌표 두 개).
ElemGeoFigure roadFigure(int w, int h,
    {List<(String, int, int)> marks = const [], List<((int, int), (int, int))> blocked = const [], String caption = ''}) {
  String nm(int x, int y) {
    for (final (n, mx, my) in marks) {
      if (mx == x && my == y) return n;
    }
    if (x == 0 && y == 0) return 'A';
    if (x == w && y == h) return 'B';
    return 'p${x}_$y';
  }

  final pts = <(String, double, double)>[
    for (var y = 0; y <= h; y++)
      for (var x = 0; x <= w; x++) (nm(x, y), x.toDouble(), y.toDouble()),
  ];
  bool isBlocked((int, int) a, (int, int) b) => blocked.any((e) => (e.$1 == a && e.$2 == b) || (e.$1 == b && e.$2 == a));
  final segs = <(String, String)>[];
  final dashed = <(String, String)>[];
  for (var y = 0; y <= h; y++) {
    for (var x = 0; x <= w; x++) {
      if (x < w) (isBlocked((x, y), (x + 1, y)) ? dashed : segs).add((nm(x, y), nm(x + 1, y)));
      if (y < h) (isBlocked((x, y), (x, y + 1)) ? dashed : segs).add((nm(x, y), nm(x, y + 1)));
    }
  }
  final named = <String>{'A', 'B', for (final (n, _, _) in marks) n};
  return ElemGeoFigure(points: pts, segments: segs, dashed: dashed, dots: named.toList(), caption: caption);
}

/// 바둑판 도로망에서 (0, 0)부터 (w, h)까지 최단 경로의 수(막힌 도로 · 지나지 않을 점 제외). 검산과 생성기가 함께 쓴다.
int roadCount(int w, int h, {List<((int, int), (int, int))> blocked = const [], List<(int, int)> avoid = const []}) {
  bool isBlocked((int, int) a, (int, int) b) => blocked.any((e) => (e.$1 == a && e.$2 == b) || (e.$1 == b && e.$2 == a));
  final f = List.generate(w + 1, (_) => List.filled(h + 1, 0));
  for (var x = 0; x <= w; x++) {
    for (var y = 0; y <= h; y++) {
      if (avoid.contains((x, y))) continue;
      if (x == 0 && y == 0) {
        f[x][y] = 1;
        continue;
      }
      var v = 0;
      if (x > 0 && !isBlocked((x - 1, y), (x, y))) v += f[x - 1][y];
      if (y > 0 && !isBlocked((x, y - 1), (x, y))) v += f[x][y - 1];
      f[x][y] = v;
    }
  }
  return f[w][h];
}

/// 바둑판 도로망에서 ([x0], [y0])부터 ([x1], [y1])까지 오른쪽 · 위쪽으로만 가는 경로의 수(막힌 도로 제외).
int roadBetween(int x0, int y0, int x1, int y1, {List<((int, int), (int, int))> blocked = const []}) {
  if (x1 < x0 || y1 < y0) return 0;
  final shifted = [for (final (a, b) in blocked) ((a.$1 - x0, a.$2 - y0), (b.$1 - x0, b.$2 - y0))];
  return roadCount(x1 - x0, y1 - y0, blocked: shifted);
}
