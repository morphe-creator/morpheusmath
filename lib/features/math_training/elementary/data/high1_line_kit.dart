/// 고1 「평면좌표와 직선의 방정식」 단원 공용 도구: 유리수(기약분수) 계산, 근호 정리, 점 · 직선 글, 좌표평면 그림.
///
/// 표기 규칙(집합 · 명제 · 함수 단원 [high1_set_kit] · [high1_fn_kit]과 같음)
/// - 기호는 실제 유니코드(² √ ≤ ≥ ≠ −)를 쓰고 `^`는 쓰지 않는다.
/// - 분수는 학습소 수식 글의 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다). 근호는 `√{…}`.
/// - 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high1_fn_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_fn_kit.dart';

/// 기약분수로 늘 정리된 유리수(분모 > 0).
class Fr {
  factory Fr(int n, [int d = 1]) {
    if (d == 0) throw ArgumentError('분모 0');
    if (d < 0) {
      n = -n;
      d = -d;
    }
    final g = gcd(n.abs(), d);
    return Fr.c(n ~/ (g == 0 ? 1 : g), d ~/ (g == 0 ? 1 : g));
  }
  /// 이미 기약분수인 값(분모 > 0)을 그대로 담는다(상수 목록용).
  const Fr.c(this.n, this.d);

  final int n;
  final int d;

  bool get isInt => d == 1;
  bool get isZero => n == 0;
  int get sign => n.sign;

  Fr operator +(Fr o) => Fr(n * o.d + o.n * d, d * o.d);
  Fr operator -(Fr o) => Fr(n * o.d - o.n * d, d * o.d);
  Fr operator *(Fr o) => Fr(n * o.n, d * o.d);
  Fr operator /(Fr o) => Fr(n * o.d, d * o.n);
  Fr operator -() => Fr(-n, d);

  @override
  bool operator ==(Object other) => other is Fr && other.n == n && other.d == d;

  @override
  int get hashCode => Object.hash(n, d);

  /// 화면 글: 정수, {3/4}, −{3/4}.
  String get text => fq(n, d);

  @override
  String toString() => text;
}

Fr fi(int n) => Fr(n);

/// √s를 정리한 글(s ≥ 0): rad(20) → 2√{5}, rad(9) → 3, rad(2) → √{2}.
String rad(int s) {
  if (s < 0) throw ArgumentError('음수 근호');
  if (s == 0) return '0';
  var k = 1, m = s;
  for (var f = 2; f * f <= m; f++) {
    while (m % (f * f) == 0) {
      m ~/= f * f;
      k *= f;
    }
  }
  if (m == 1) return '$k';
  return k == 1 ? '√{$m}' : '$k√{$m}';
}

/// √s를 정리한 (k, m): √s = k√m.
(int, int) radParts(int s) {
  var k = 1, m = s;
  for (var f = 2; f * f <= m; f++) {
    while (m % (f * f) == 0) {
      m ~/= f * f;
      k *= f;
    }
  }
  return (k, m);
}

/// num × √s ÷ den 을 정리한 글. num ≥ 0, den > 0.
/// 예: radFrac(1, 20, 5) → {2√{5}/5}, radFrac(3, 25, 5) → 3.
String radFrac(int num, int s, int den) {
  if (num == 0 || s == 0) return '0';
  final (k0, m) = radParts(s);
  final top = Fr(num * k0, den);
  if (m == 1) return top.text;
  final head = top.n == 1 ? '' : '${top.n}';
  if (top.d == 1) return '$head√{$m}';
  return '{$head√{$m}/${top.d}}';
}

/// 분수 계수를 붙인 항: term(Fr(1,2), 'x') → {1/2}x, term(Fr(−1), 'x') → −x.
String term(Fr c, String v) {
  if (c.isZero) return '0';
  if (c == fi(1)) return v;
  if (c == fi(-1)) return '−$v';
  return '${c.text}$v';
}

/// y = mx + b 글(분수 계수 가능).
String yLine(Fr m, Fr b) {
  if (m.isZero) return 'y = ${b.text}';
  final head = term(m, 'x');
  if (b.isZero) return 'y = $head';
  return b.sign > 0 ? 'y = $head + ${b.text}' : 'y = $head − ${(-b).text}';
}

String yLineI(int m, int b) => yLine(fi(m), fi(b));

/// ax + by + c = 0 글(정수 계수).
String gen3(int a, int b, int c) {
  final parts = <String>[];
  void add(int k, String v) {
    if (k == 0) return;
    final mag = k.abs() == 1 && v.isNotEmpty ? v : '${k.abs()}$v';
    if (parts.isEmpty) {
      parts.add(k < 0 ? '−$mag' : mag);
    } else {
      parts.add(k < 0 ? '− $mag' : '+ $mag');
    }
  }

  add(a, 'x');
  add(b, 'y');
  add(c, '');
  if (parts.isEmpty) return '0 = 0';
  return '${parts.join(' ')} = 0';
}

/// ax + by + c = 0 을 최대공약수로 나누고 x의 계수(없으면 y의 계수)를 양수로 맞춘다.
(int, int, int) normLine(int a, int b, int c) {
  var g = gcd(gcd(a.abs(), b.abs()), c.abs());
  if (g == 0) g = 1;
  a ~/= g;
  b ~/= g;
  c ~/= g;
  if (a < 0 || (a == 0 && b < 0)) {
    a = -a;
    b = -b;
    c = -c;
  }
  return (a, b, c);
}

/// 좌표 글: (a, b) — 분수 좌표도 된다.
String ptq(Fr x, Fr y) => '(${x.text}, ${y.text})';

/// 이름 붙은 점 글: A(1, −2).
String npt(String name, int x, int y) => '$name${pt(x, y)}';

/// 두 점 사이 거리의 제곱.
int dist2(int x1, int y1, int x2, int y2) => (x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2);

/// 정수 제곱근(완전제곱수가 아니면 null).
int? isqrt(int s) {
  if (s < 0) return null;
  final r = sqrt(s).round();
  for (final t in [r - 1, r, r + 1]) {
    if (t >= 0 && t * t == s) return t;
  }
  return null;
}

/// 길이 제곱이 같은 정수 벡터 묶음(같은 거리 문항용). 각 묶음은 서로 다른 방향의 (x, y)들.
const Map<int, List<(int, int)>> kSameLength = {
  5: [(1, 2), (2, 1), (-1, 2), (-2, 1), (1, -2), (2, -1), (-1, -2), (-2, -1)],
  10: [(1, 3), (3, 1), (-1, 3), (-3, 1), (1, -3), (3, -1), (-1, -3), (-3, -1)],
  13: [(2, 3), (3, 2), (-2, 3), (-3, 2), (2, -3), (3, -2), (-2, -3), (-3, -2)],
  25: [(3, 4), (4, 3), (-3, 4), (-4, 3), (3, -4), (4, -3), (-3, -4), (-4, -3), (5, 0), (0, 5), (-5, 0), (0, -5)],
};

/// 피타고라스 수(세 변이 정수인 직각삼각형의 두 직각변).
const List<(int, int)> kTriples = [(3, 4), (4, 3), (6, 8), (8, 6), (5, 12), (12, 5), (8, 15), (15, 8)];

/// 근호 계수용 (a, b): a² + b²이 완전제곱수(빗변 c).
const List<(int, int, int)> kNormTriples = [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13), (6, 8, 10), (8, 6, 10)];

/// 부호를 섞은 피타고라스 벡터 하나.
(int, int) signedTriple(Random r, {List<(int, int)> pool = kTriples}) {
  final (a, b) = pick(r, pool);
  return (r.nextBool() ? a : -a, r.nextBool() ? b : -b);
}

/// 좌표평면 그림: 문제 글에 주어진 점 · 직선만 그린다(풀이 단서 없음).
ElemPlaneFigure planeFig({List<(String, int, int)> points = const [], List<(double, double)> lines = const [], List<double> verticals = const [], int range = 6}) {
  var need = range;
  for (final (_, x, y) in points) {
    need = max(need, max(x.abs(), y.abs()) + 1);
  }
  return ElemPlaneFigure(range: min(need, 10), points: points, lines: lines, verticals: verticals);
}

/// 유리수 답 5지선다: 정답이 분수면 문제 끝에 「(기약분수로)」를 붙인다. 오답은 값이 다른 것만 쓴다.
ElemProblem frChoice(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  final seen = <Fr>{ans};
  final ws = <String>[];
  for (final w in wrong) {
    if (seen.add(w)) ws.add(w.text);
  }
  for (final d in const [1, -1, 2, -2, 3, -3, 4, -4, 5]) {
    final w = ans + fi(d);
    if (seen.add(w)) ws.add(w.text);
  }
  final p = ans.isInt ? prompt : '$prompt (기약분수로)';
  return h1Choice(r, p, ans.text, ws, why, figure: figure);
}

/// 정수 또는 부호 있는 답: 0 이상이면 숫자 입력, 음수면 5지선다([signedQ]와 같음).
ElemProblem frOrSigned(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  if (ans.isInt && ans.n >= 0) return numQ(prompt, ans.n, why, figure: figure);
  return frChoice(r, prompt, ans, wrong, why, figure: figure);
}

/// 근호 길이 답 5지선다: 길이의 제곱 [s2]가 다른 오답만 쓴다.
ElemProblem radChoice(Random r, String prompt, int s2, Iterable<int> wrongSquares, String why, {ElemFigure? figure}) {
  final seen = <int>{s2};
  final ws = <String>[];
  for (final w in [...wrongSquares, s2 + 1, s2 + 2, s2 + 3, s2 * 2, s2 + 5, s2 + 7]) {
    if (w > 0 && seen.add(w)) ws.add(rad(w));
  }
  return h1Choice(r, prompt, rad(s2), ws, why, figure: figure);
}
