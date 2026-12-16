/// 고2 「삼각함수」 단원 공용 도구: 라디안(π의 유리수배) 글, 특수각의 삼각함수 값(정확한 값), 근호 값 계산, 삼각함수 식 글.
///
/// 표기 규칙(고2 「지수함수와 로그함수」 [high2_explog_kit]과 같음)
/// - 각은 호도법이면 `{π/3}` · `{5π/6}` · `−{π/4}` · `2π`처럼 π를 그대로 쓰고(소수 어림값 없음), 육십분법이면 `120°`.
/// - 삼각함수는 `sin θ` · `cos {π/3}` · `tan(−{π/4})` · `sin(2x + {π/3})`, 거듭제곱은 `sin²θ`(진짜 위첨자).
/// - 값은 `{√{3}/2}` · `−{√{2}/2}` · `√{3}`처럼 쌓은 분수와 근호로 쓴다(근호 가로선은 √{…} 안만).
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「y축에 대하여 대칭」 · 「원점에 대하여 대칭」처럼 교과서 용어만 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high2_explog_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_explog_kit.dart';

// ───────────────────────── 각 ─────────────────────────

/// π의 유리수배 글: piText(Fr(1, 3)) → {π/3}, Fr(5, 6) → {5π/6}, Fr(−1, 6) → −{π/6}, fi(1) → π, fi(2) → 2π, fi(0) → 0.
String piText(Fr k) {
  if (k.isZero) return '0';
  final a = k.n.abs();
  final top = a == 1 ? 'π' : '$aπ';
  final body = k.d == 1 ? top : '{$top/${k.d}}';
  return k.n < 0 ? '−$body' : body;
}

/// 육십분법 글: degText(−120) → −120°.
String degText(int d) => '${numText(d)}°';

/// 분수 꼴 `{n/d}`. 분자나 분모가 이미 분수(`/`)를 품으면 분수 안 분수가 되어 조판이 깨지므로
/// `n ÷ d`로 풀어 쓴다(해설용, 2026-12-03 모의고사형 표기 점검).
String frq(String n, String d) => (n.contains('/') || d.contains('/')) ? '$n ÷ $d' : '{$n/$d}';

/// 라디안(π의 배수) → 도: Fr(1, 3) → 60.
int toDeg(Fr k) => k.n * 180 ~/ k.d;

/// 도 → 라디안(π의 배수): 135 → Fr(3, 4).
Fr toRad(int d) => Fr(d, 180);

/// 0 이상 360 미만으로 줄인 도.
int deg360(int d) => ((d % 360) + 360) % 360;

/// 동경이 놓인 사분면(1~4). 좌표축 위면 0.
int quadrantOf(int d) {
  final a = deg360(d);
  if (a % 90 == 0) return 0;
  return a ~/ 90 + 1;
}

/// 삼각함수 이름.
const List<String> kTrigNames = ['sin', 'cos', 'tan'];

/// 함수 글: fnOf('sin', '{π/3}') → sin {π/3}, fnOf('cos', '−{π/4}') → cos(−{π/4}), fnOf('sin', '2x + {π/3}') → sin(2x + {π/3}),
/// fnOf('tan', 'θ') → tan θ. 음수 · 식 · 도 단위 음수는 괄호로 묶는다.
String fnOf(String f, String arg) {
  if (arg.startsWith('−') || arg.contains(' ')) return '$f($arg)';
  return '$f $arg';
}

/// 계수 · 함수 · 상수 글: coefFn(2, 'sin', '3x', −1) → 2sin 3x − 1, coefFn(−1, 'cos', 'x', 0) → −cos x.
String coefFn(int a, String f, String arg, int d) {
  final head = a == 1 ? '' : (a == -1 ? '−' : numText(a));
  final tail = d == 0 ? '' : (d > 0 ? ' + $d' : ' − ${-d}');
  return '$head${fnOf(f, arg)}$tail';
}

/// 일차식 bx + c(c는 π의 배수) 글: linArg(2, Fr(1, 3)) → 2x + {π/3}, linArg(1, fi(0)) → x, linArg(3, Fr(−1, 2)) → 3x − {π/2}.
String linArg(int b, Fr c, [String v = 'x']) {
  final head = b == 1 ? v : (b == -1 ? '−$v' : '${numText(b)}$v');
  if (c.isZero) return head;
  return c.n > 0 ? '$head + ${piText(c)}' : '$head − ${piText(-c)}';
}

// ───────────────────────── 근호 값 ─────────────────────────

/// 근호 값 c√s(s는 제곱인수가 없는 자연수, s = 1이면 유리수 c).
class Sv {
  factory Sv(Fr c, [int s = 1]) {
    if (c.isZero || s == 1) return Sv._(c, 1);
    var k = 1, t = s;
    for (var q = 2; q * q <= t; q++) {
      while (t % (q * q) == 0) {
        t ~/= q * q;
        k *= q;
      }
    }
    return Sv._(c * fi(k), t);
  }
  const Sv._(this.c, this.s);

  final Fr c;
  final int s;

  static Sv i(int n) => Sv(fi(n));

  bool get isZero => c.isZero;
  bool get isRational => s == 1;
  double get v => c.n / c.d * sqrt(s);

  Sv operator -() => Sv._(-c, s);
  Sv operator *(Sv o) => Sv(c * o.c, s * o.s);
  Sv operator /(Sv o) => Sv(c / (o.c * fi(o.s)), s * o.s);

  /// 같은 근호끼리만 더한다(다르면 null).
  Sv? plus(Sv o) {
    if (isZero) return o;
    if (o.isZero) return this;
    if (s != o.s) return null;
    return Sv(c + o.c, s);
  }

  /// 제곱(유리수).
  Fr get sq => c * c * fi(s);

  /// 화면 글: {√{3}/2}, −{√{2}/2}, √{3}, 2√{3}, {1/2}, −1.
  String get text {
    if (s == 1) return c.text;
    final rad = '√{$s}';
    final a = c.n.abs();
    final neg = c.n < 0 ? '−' : '';
    if (c.d == 1) return '$neg${a == 1 ? '' : '$a'}$rad';
    return '$neg{${a == 1 ? '' : '$a'}$rad/${c.d}}';
  }

  @override
  bool operator ==(Object other) => other is Sv && other.c == c && other.s == s;

  @override
  int get hashCode => Object.hash(c, s);

  @override
  String toString() => text;
}

/// 0° ~ 90° 사이 특수각의 sin 값.
Sv _sinRef(int a) => switch (a) {
      0 => Sv.i(0),
      30 => Sv(Fr(1, 2)),
      45 => Sv(Fr(1, 2), 2),
      60 => Sv(Fr(1, 2), 3),
      90 => Sv.i(1),
      _ => throw ArgumentError('특수각이 아니에요: $a'),
    };

/// 특수각(30° · 45°의 배수)인지.
bool isSpecialDeg(int d) => d % 30 == 0 || d % 45 == 0;

/// sin d° (d는 30° 또는 45°의 배수).
Sv sinDeg(int d) {
  final a = deg360(d);
  if (a <= 90) return _sinRef(a);
  if (a <= 180) return _sinRef(180 - a);
  if (a <= 270) return -_sinRef(a - 180);
  return -_sinRef(360 - a);
}

/// cos d°.
Sv cosDeg(int d) => sinDeg(90 - d);

/// tan d° (정의되지 않으면 null).
Sv? tanDeg(int d) {
  final c = cosDeg(d);
  if (c.isZero) return null;
  return sinDeg(d) / c;
}

/// 이름으로 삼각함수 값(도).
Sv? trigDeg(String f, int d) => switch (f) { 'sin' => sinDeg(d), 'cos' => cosDeg(d), _ => tanDeg(d) };

/// 이름으로 삼각함수 값(라디안, π의 배수).
Sv? trigRad(String f, Fr k) => trigDeg(f, toDeg(k));

/// 0 < x < 2π에서 자주 쓰는 특수각(π의 배수, 분모 1 · 2 · 3 · 4 · 6).
final List<Fr> kSpecialRad = [
  for (var d = 0; d < 360; d += 15)
    if (isSpecialDeg(d)) toRad(d),
];

/// 오답용 근호 값 후보(정답과 다른 값만, 글).
List<String> svWrongs(Sv v) {
  final pool = <Sv>[
    -v,
    Sv(Fr(1, 2)),
    -Sv(Fr(1, 2)),
    Sv(Fr(1, 2), 2),
    -Sv(Fr(1, 2), 2),
    Sv(Fr(1, 2), 3),
    -Sv(Fr(1, 2), 3),
    Sv.i(1),
    Sv.i(-1),
    Sv(fi(1), 3),
    -Sv(fi(1), 3),
    Sv(Fr(1, 3), 3),
    -Sv(Fr(1, 3), 3),
    Sv.i(0),
    if (!v.isRational) Sv(v.c),
    if (!v.isZero) Sv(v.c * fi(2), v.s),
    if (!v.isZero) Sv(v.c / fi(2), v.s),
  ];
  return [
    for (final w in pool)
      if (w != v) w.text,
  ];
}

/// 근호 값 답 5지선다(오답은 정답과 값이 다른 것만).
ElemProblem svChoice(Random r, String prompt, Sv ans, String why, {Iterable<Sv> wrong = const [], ElemFigure? figure}) {
  final ws = <String>[
    for (final w in wrong)
      if (w != ans) w.text,
    ...svWrongs(ans),
  ];
  final p = ans.isRational && !ans.c.isInt ? '$prompt (기약분수로)' : prompt;
  return h1Choice(r, p, ans.text, ws, why, figure: figure);
}

/// π 배수 답 5지선다(오답은 값이 다른 π 배수).
ElemProblem piChoice(Random r, String prompt, Fr ans, Iterable<Fr> wrong, String why, {ElemFigure? figure}) {
  final seen = <Fr>{ans};
  final ws = <String>[];
  for (final w in [...wrong, ans * fi(2), ans / fi(2), ans + Fr(1, 2), ans - Fr(1, 2), ans + fi(1), ans + Fr(1, 3), ans - Fr(1, 3), ans + fi(2)]) {
    if (seen.add(w)) ws.add(piText(w));
  }
  return h1Choice(r, prompt, piText(ans), ws, why, figure: figure);
}

// ───────────────────────── 받침 · 그림 ─────────────────────────

/// 사분면 이름: 제2사분면.
String quadName(int q) => '제$q사분면';

/// 삼각함수 그래프 그림(곡선만, 눈금 π/2 단위). [range]는 눈금 범위.
ElemPlaneFigure trigFigure(int fn, int a, int b, Fr c, int d, {int range = 5, bool asymptotes = false}) => ElemPlaneFigure(
      range: range,
      piTicks: true,
      curves: [ElemPlaneCurve.trig(fn, a.toDouble(), b.toDouble(), c.n / c.d * pi, d.toDouble(), asymptotes: asymptotes)],
    );

/// 정수 근호 길이 글: radLen(12) → 2√{3}, radLen(9) → 3.
String radLen(int sq) => Sv(fi(1), sq).text;

/// 삼각형 ABC 그림: B를 원점, C를 x축 위에 두고 ∠B와 변 BA로 A를 정한다(길이는 실제 비율, 화면에 맞게 줄인다).
/// [sides]는 (두 꼭짓점 이름, 글자), [angles]는 (세 꼭짓점 이름 · 가운데가 꼭짓점, 글자). 문제에 주어진 것만 적는다(답 · 보조선 없음).
/// [circum]이면 외접원(중심 O는 점만 찍는다)을 함께 그린다.
ElemGeoFigure triFigure(double a, double angleB, double c,
    {List<(String, String)> sides = const [], List<(String, String)> angles = const [], bool circum = false}) {
  final rb = angleB * pi / 180;
  final ax = c * cos(rb), ay = c * sin(rb);
  final big = [a, c, ax.abs(), ay.abs(), (a - ax).abs()].reduce(max);
  final k = 4 / big;
  double r3(double v) => (v * k * 1000).roundToDouble() / 1000;
  final pts = <(String, double, double)>[('A', r3(ax), r3(ay)), ('B', 0, 0), ('C', r3(a), 0)];
  final circles = <(String, double)>[];
  final dots = <String>[];
  if (circum) {
    // 외심: BC의 수직이등분선 x = a/2 위, OB = OA.
    final ox = a / 2;
    final oy = (ax * ax + ay * ay - a * ax) / (2 * ay);
    final rr = sqrt(ox * ox + oy * oy);
    pts.add(('O', r3(ox), r3(oy)));
    circles.add(('O', r3(rr)));
    dots.add('O');
  }
  return ElemGeoFigure(
    points: pts,
    polygon: const ['A', 'B', 'C'],
    sideLabels: [for (final (s, l) in sides) (s[0], s[1], l)],
    angles: [for (final (s, l) in angles) (s[0], s[1], s[2], l)],
    circles: circles,
    dots: dots,
  );
}
