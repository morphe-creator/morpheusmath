/// 고3 「기하」 1단원 「이차곡선」 (고3 과정 grade 12, 2022 개정 기하 첫째 단원).
///
/// 흐름: 개념(원고 docs/elementary_concepts/h3-conic.md) → 개념 이해(O/X · 잘 모르겠다 · 5지선다)
/// → 연산 2단계 → 2순환 응용 → 심화 사다리(data/advanced/h3_conic_advanced.dart: 응용 → 심화 Lv1 → 심화 Lv2) → 대단원 평가.
///
/// 소단원
/// - 고3-이차곡선-01 포물선 (초점 · 준선, y² = 4px · x² = 4py, 평행이동, 「초점까지 거리 = 준선까지 거리」)
/// - 고3-이차곡선-02 타원 (두 초점까지 거리의 합 2a, c² = a² − b², 장축 · 단축, 평행이동)
/// - 고3-이차곡선-03 쌍곡선 (두 초점까지 거리의 차 2a, c² = a² + b², 주축 · 점근선, 평행이동)
/// - 고3-이차곡선-04 이차곡선과 직선(접선) (판별식, 곡선 위의 점에서의 접선, 기울기가 주어진 접선)
///
/// 단계 key 규칙은 고2 · 고3 단원과 같다: `check`(개념 이해), `compute` · `compute2`(연산),
/// 응용 트리는 [appliedTree] 규칙, 심화는 `adv<N>`, 평가는 `exam-<난이도>`.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart' show manuscriptTree, appliedTree, stage;
import 'package:morpheusmath/features/math_training/elementary/data/high3_geo_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';

const _check = ElemStageKind.conceptCheck;
const _c = ElemStageKind.compute;

/// 2022 개정 기하 「이차곡선」 성취기준(번호는 반영 전 교육과정 문서로 확인): 포물선 · 타원 · 쌍곡선의 뜻과 방정식, 이차곡선의 접선.
const List<String> _codesPara = ['12기하01-01'];
const List<String> _codesEll = ['12기하01-02'];
const List<String> _codesHyp = ['12기하01-03'];
const List<String> _codesTan = ['12기하01-04'];
const List<String> _codesAll = ['12기하01-01', '12기하01-02', '12기하01-03', '12기하01-04'];

// ───────────────────────── 식 글 ─────────────────────────

/// x − h 꼴: h = 0이면 x, 아니면 (x − h) · (x + h).
String _sh(String v, int h) => h == 0 ? v : (h > 0 ? '($v − $h)' : '($v + ${-h})');

/// (x − h)² 꼴.
String _sq(String v, int h) => '${_sh(v, h)}²';

/// 계수 × 문자(1 · −1 생략).
String _cv(int k, String v) => k == 1 ? v : (k == -1 ? '−$v' : '${numText(k)}$v');

/// 포물선 y² = 4px(가로) · x² = 4py(세로).
String paraT(int p, {bool vertical = false}) => vertical ? 'x² = ${_cv(4 * p, 'y')}' : 'y² = ${_cv(4 * p, 'x')}';

/// 평행이동한 포물선 (y − k)² = 4p(x − h).
String paraShT(int p, int h, int k, {bool vertical = false}) =>
    vertical ? '${_sq('x', h)} = ${numText(4 * p)}${_sh('y', k)}' : '${_sq('y', k)} = ${numText(4 * p)}${_sh('x', h)}';

/// 타원 {x²/A} + {y²/B} = 1.
String ellT(int a2, int b2, {int h = 0, int k = 0}) => '{${_sq('x', h)}/$a2} + {${_sq('y', k)}/$b2} = 1';

/// 쌍곡선 {x²/A} − {y²/B} = 1(초점이 y축 위면 = −1).
String hypT(int a2, int b2, {bool vertical = false, int h = 0, int k = 0}) =>
    '{${_sq('x', h)}/$a2} − {${_sq('y', k)}/$b2} = ${vertical ? '−1' : '1'}';

/// 좌표 글 (a, b).
String pT(Object a, Object b) => '(${a is int ? numText(a) : a}, ${b is int ? numText(b) : b})';

/// 두 초점 글 F(c, 0), F'(−c, 0).
String fociT(int c, {bool vertical = false}) => vertical ? "F(0, $c), F'(0, −$c)" : "F($c, 0), F'(−$c, 0)";

/// 일차식 글 ax + by + c (0인 항 생략).
String polyT(List<(int, String)> terms) {
  final b = StringBuffer();
  for (final (k, v) in terms) {
    if (k == 0) continue;
    final abs = k.abs();
    final body = v.isEmpty ? '$abs' : (abs == 1 ? v : '$abs$v');
    if (b.isEmpty) {
      b.write(k < 0 ? '−$body' : body);
    } else {
      b.write(k < 0 ? ' − $body' : ' + $body');
    }
  }
  return b.isEmpty ? '0' : b.toString();
}

// ───────────────────────── 수 모음 ─────────────────────────

/// 타원 (A, B, c): A − B = c² (A > B ≥ 1).
final List<(int, int, int)> _ellPool = [
  for (var a2 = 5; a2 <= 50; a2++)
    for (var c = 1; c * c < a2; c++)
      if (a2 - c * c >= 2 && a2 - c * c != c * c) (a2, a2 - c * c, c),
];

/// 장축 반지름이 정수인 타원 (a, b², c): a² = b² + c².
final List<(int, int, int)> _ellA = [
  for (var a = 3; a <= 9; a++)
    for (var c = 1; c < a; c++)
      if (a * a - c * c >= 2) (a, a * a - c * c, c),
];

/// 세 반지름이 모두 정수인 타원 (a, b, c).
final List<(int, int, int)> _ellInt = [for (final (b, c, a) in kTriples) if (a <= 17) (a, b, c)];

/// 쌍곡선 (A, B, c): A + B = c².
final List<(int, int, int)> _hypPool = [
  for (var c = 2; c <= 7; c++)
    for (var a2 = 1; a2 < c * c; a2++)
      if (c * c - a2 >= 1) (a2, c * c - a2, c),
];

/// 주축 반지름이 정수인 쌍곡선 (a, b², c).
final List<(int, int, int)> _hypA = [
  for (var c = 2; c <= 9; c++)
    for (var a = 1; a < c; a++) (a, c * c - a * a, c),
];

/// 세 수가 모두 정수인 쌍곡선 (a, b, c).
final List<(int, int, int)> _hypInt = [for (final (a, b, c) in kTriples) if (c <= 17) (a, b, c)];

/// 정수 점이 있는 타원 (A, B, x₁, y₁): x₁²B + y₁²A = AB, A ≠ B.
final List<(int, int, int, int)> _ellPts = [
  for (var a2 = 2; a2 <= 40; a2++)
    for (var b2 = 1; b2 <= 40; b2++)
      if (a2 != b2)
        for (var x = 1; x * x < a2; x++)
          for (var y = 1; y * y < b2; y++)
            if (x * x * b2 + y * y * a2 == a2 * b2) (a2, b2, x, y),
];

/// 정수 점이 있는 쌍곡선 (A, B, x₁, y₁): x₁²B − y₁²A = AB.
final List<(int, int, int, int)> _hypPts = [
  for (var a2 = 1; a2 <= 30; a2++)
    for (var b2 = 1; b2 <= 30; b2++)
      for (var x = 1; x <= 9; x++)
        for (var y = 1; y <= 9; y++)
          if (x * x * b2 - y * y * a2 == a2 * b2) (a2, b2, x, y),
];

/// 기울기 m인 타원의 접선 y = mx + n (n² = Am² + B, n은 자연수).
final List<(int, int, int, int)> _ellTan = [
  for (var a2 = 2; a2 <= 30; a2++)
    for (var b2 = 1; b2 <= 30; b2++)
      if (a2 != b2)
        for (final m in const [1, 2, 3, -1, -2])
          if (isqrt(a2 * m * m + b2) != null) (a2, b2, m, isqrt(a2 * m * m + b2)!),
];

/// 기울기 m인 쌍곡선의 접선 (n² = Am² − B > 0).
final List<(int, int, int, int)> _hypTan = [
  for (var a2 = 1; a2 <= 30; a2++)
    for (var b2 = 1; b2 <= 30; b2++)
      for (final m in const [1, 2, 3, -1, -2])
        if (a2 * m * m - b2 > 0 && isqrt(a2 * m * m - b2) != null) (a2, b2, m, isqrt(a2 * m * m - b2)!),
];

int _p(Random r) => pick(r, const [1, 2, 3, 4, 5]);
int _ps(Random r) => (r.nextBool() ? 1 : -1) * _p(r);

// ───────────────────────── 그림 ─────────────────────────

GeoSketch _axesSk(ConicBox b) {
  final g = GeoSketch();
  final span = max(b.$2 - b.$1, b.$4 - b.$3);
  g.axes(b.$1, b.$2, b.$3, b.$4, head: span * 0.035);
  return g;
}

/// 포물선 그림(곡선 + 좌표축). [reach]는 열린 쪽으로 보일 거리.
(GeoSketch, ConicBox) paraSk(int p, {bool vertical = false, double? reach}) {
  final ap = p.abs().toDouble();
  final rr = max(4 * ap + 2, (reach ?? 0) + 1.5);
  final back = ap + 1.5;
  final w = sqrt(4 * ap * rr) + 0.6;
  final lo = p > 0 ? -back : -rr, hi = p > 0 ? rr : back;
  final box = vertical ? (-w, w, lo, hi) : (lo, hi, -w, w);
  final g = _axesSk(box);
  addCurve(g, parabolaPts(p.toDouble(), vertical: vertical, span: w + 1), box);
  return (g, box);
}

/// 타원 그림(중심 (h, k), 반지름 a · b).
(GeoSketch, ConicBox) ellSk(double a, double b, {double h = 0, double k = 0}) {
  final box = (min(-0.8, h - a - 1.2), max(0.8, h + a + 1.2), min(-0.8, k - b - 1.2), max(0.8, k + b + 1.2));
  final g = _axesSk(box);
  g.polyline(ellipsePts(a, b, h: h, k: k));
  return (g, box);
}

/// 쌍곡선 그림(초점이 x축 위, [vertical]이면 y축 위).
(GeoSketch, ConicBox) hypSk(double a, double b, {bool vertical = false, double h = 0, double k = 0}) {
  final c = sqrt(a * a + b * b);
  final xr = max(c, 2 * a) + 1.6;
  final u = log(xr / a + sqrt(xr * xr / (a * a) - 1));
  final yr = min(b * (exp(u) - exp(-u)) / 2, 1.4 * xr) + 0.4;
  final box = vertical ? (h - yr * a / b - 0.2, h + yr * a / b + 0.2, k - xr * b / a, k + xr * b / a) : (h - xr, h + xr, k - yr, k + yr);
  final full = vertical ? (min(-0.8, box.$1), max(0.8, box.$2), min(-0.8, box.$3), max(0.8, box.$4)) : (min(-0.8, box.$1), max(0.8, box.$2), min(-0.8, box.$3), max(0.8, box.$4));
  final g = _axesSk(full);
  for (final run in hyperbolaPts(a, b, vertical: vertical, h: h, k: k, u: u + 0.3)) {
    addCurve(g, run, full);
  }
  return (g, full);
}

/// 그림 상자 안의 직선 ax + by = c 조각(점선 · 실선).
void lineIn(GeoSketch g, ConicBox box, double a, double b, double c, {bool dashed = true}) {
  final (x0, x1, y0, y1) = box;
  final ps = <(double, double)>[];
  if (b.abs() > 1e-9) {
    for (final x in [x0, x1]) {
      ps.add((x, (c - a * x) / b));
    }
  }
  if (a.abs() > 1e-9) {
    for (final y in [y0, y1]) {
      ps.add(((c - b * y) / a, y));
    }
  }
  final inside = [for (final p in ps) if (p.$1 >= x0 - 1e-9 && p.$1 <= x1 + 1e-9 && p.$2 >= y0 - 1e-9 && p.$2 <= y1 + 1e-9) p];
  if (inside.length < 2) return;
  inside.sort((p, q) => (p.$1 + p.$2).compareTo(q.$1 + q.$2));
  final s = g.aux(inside.first.$1, inside.first.$2), e = g.aux(inside.last.$1, inside.last.$2);
  dashed ? g.dash(s, e) : g.seg(s, e);
}

/// 두 초점 F, F'(x축 위)을 찍는다.
void fociPts(GeoSketch g, double c, {bool vertical = false}) {
  if (vertical) {
    dotPt(g, 'F', 0, c);
    dotPt(g, "F'", 0, -c);
  } else {
    dotPt(g, 'F', c, 0);
    dotPt(g, "F'", -c, 0);
  }
}

// ───────────────────────── 1. 포물선 ─────────────────────────

const List<GeoFact> _t1Facts = [
  ('포물선은 평면 위의 한 점 F와 점 F를 지나지 않는 한 직선 l에 이르는 거리가 같은 점들의 집합이다.', true,
      '이것이 포물선의 정의예요. 점 F를 초점, 직선 l을 준선이라고 해요.'),
  ('포물선 y² = 4px의 초점의 좌표는 (0, p)이다.', false, 'y² = 4px의 초점은 (p, 0)이에요. (0, p)는 x² = 4py의 초점이에요.'),
  ('포물선 x² = 4py의 준선의 방정식은 y = −p이다.', true, '초점 (0, p)와 준선 y = −p는 꼭짓점 O에서 반대쪽으로 같은 거리만큼 떨어져 있어요.'),
  ('포물선의 꼭짓점은 초점과 준선 사이의 한가운데에 있다.', true, '꼭짓점도 포물선 위의 점이라 초점까지의 거리와 준선까지의 거리가 같아요.'),
  ('포물선 y² = 4px 위의 점 P(x₁, y₁)에서 초점까지의 거리는 x₁ + p이다. (단, p > 0이다.)', true,
      '초점까지의 거리는 준선 x = −p까지의 거리와 같아서 x₁ − (−p) = x₁ + p예요.'),
  ('포물선 y² = 4px에서 p의 절댓값이 클수록 포물선의 폭이 좁아진다.', false,
      '같은 x에서 y = ±2√{px}라 |p|가 클수록 |y|가 커져요. 폭은 오히려 넓어져요.'),
  ('포물선 y² = 4px는 x축에 대하여 대칭이다.', true, 'y 대신 −y를 넣어도 식이 그대로예요.'),
  ('포물선 y² = −12x의 초점은 y축의 오른쪽에 있다.', false, '4p = −12에서 p = −3이라 초점은 (−3, 0), y축의 왼쪽이에요.'),
  ('포물선 위의 서로 다른 두 점에서 초점까지의 거리는 항상 같다.', false, '초점까지의 거리는 그 점에서 준선까지의 거리와 같을 뿐, 점마다 달라요.'),
  ('포물선 (y − 2)² = 8(x − 1)은 포물선 y² = 8x를 x축의 방향으로 1만큼, y축의 방향으로 2만큼 평행이동한 것이다.', true,
      'x 대신 x − 1, y 대신 y − 2를 넣은 식이에요. 초점도 (2, 0)에서 (3, 2)로 옮겨져요.'),
  ('포물선 x² = 4py의 축은 x축이다.', false, '꼭짓점 O와 초점 (0, p)를 지나는 축은 y축이에요.'),
  ('초점이 F(0, 2)이고 준선이 y = −2인 포물선의 방정식은 x² = 8y이다.', true, 'p = 2라서 x² = 4py = 8y예요.'),
];

ElemProblem _t1Check(Random r, int i) {
  final p = _ps(r);
  final v = r.nextBool();
  final eq = paraT(p, vertical: v);
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t1Facts);
    case 1:
      final focus = v ? pT(0, p) : pT(p, 0);
      return h1Choice(r, '포물선 $eq의 초점의 좌표는?', focus,
          [v ? pT(p, 0) : pT(0, p), v ? pT(0, -p) : pT(-p, 0), v ? pT(0, 4 * p) : pT(4 * p, 0), v ? pT(0, 2 * p) : pT(2 * p, 0), v ? pT(-p, 0) : pT(0, -p)],
          '4p = ${numText(4 * p)}에서 p = ${jira(numText(p))} 초점은 ${jyo(focus)}');
    case 2:
      final ok = r.nextBool();
      final shown = ok ? -p : pick(r, [p, 4 * p, -4 * p, 2 * p]);
      final axis = v ? 'y' : 'x';
      return gOx('포물선 $eq의 준선의 방정식은 $axis = ${numText(shown)}이다.', ok,
          '4p = ${numText(4 * p)}에서 p = ${jira(numText(p))} 준선은 $axis = −p, 곧 $axis = ${jyo(numText(-p))}');
    default:
      final a = _p(r);
      final ans = 'y² = ${_cv(4 * a, 'x')}';
      return h1Choice(r, '초점이 F($a, 0)이고 준선이 x = −$a인 포물선의 방정식은?', ans,
          ['x² = ${_cv(4 * a, 'y')}', 'y² = ${_cv(-4 * a, 'x')}', 'y² = ${_cv(2 * a, 'x')}', 'y² = ${_cv(a, 'x')}', 'x² = ${_cv(-4 * a, 'y')}'],
          '초점 (p, 0) · 준선 x = −p인 포물선은 y² = 4px예요. p = ${jira('$a')} ${jyo(ans)}');
  }
}

ElemProblem _t1Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final p = _ps(r);
      return gInt(r, '포물선 ${paraT(p)}의 초점의 x좌표는?', p, [4 * p, -p, 2 * p, -4 * p],
          '4p = ${numText(4 * p)}에서 p = ${jira(numText(p))} 초점은 (${numText(p)}, 0)이에요. 답은 ${jyo(numText(p))}');
    case 1:
      final p = _ps(r);
      return gInt(r, '포물선 ${paraT(p, vertical: true)}의 준선이 직선 y = k일 때, 상수 k의 값은?', -p, [p, -4 * p, 4 * p, -2 * p],
          '4p = ${numText(4 * p)}에서 p = ${jira(numText(p))} 준선은 y = −p, 곧 k = ${jyo(numText(-p))}');
    case 2:
      final p = _ps(r), t = pick(r, const [1, 2]), s = r.nextBool() ? 1 : -1;
      final a = p * t * t, b = s * 2 * p.abs() * t;
      return gInt(r, '꼭짓점이 원점이고 축이 x축인 포물선이 점 ${jeul(pT(a, b))} 지날 때, 이 포물선의 초점의 x좌표는?', p, [4 * p, 2 * p, -p, a],
          'y² = 4px에 x = ${numText(a)}, y = ${jeul(numText(b))} 넣으면 ${b * b} = ${numText(4 * a)}p, p = ${jyo(numText(p))} 초점은 (${numText(p)}, 0)이라 답은 ${jyo(numText(p))}');
    case 3:
      final p = _ps(r), h = sgnRnd(r, 1, 4), k = sgnRnd(r, 1, 4), v = r.nextBool();
      final fx = v ? h : h + p, fy = v ? k + p : k;
      final ans = fx + fy;
      return gInt(r, '포물선 ${paraShT(p, h, k, vertical: v)}의 초점의 좌표가 (α, β)일 때, α + β의 값은?', ans,
          [h + k, h + k + 4 * p, h + k - p, ans + 2 * p.abs()],
          '${paraT(p, vertical: v)}의 초점 ${jeul(v ? pT(0, p) : pT(p, 0))} x축의 방향으로 ${numText(h)}, y축의 방향으로 ${numText(k)}만큼 옮기면 ${jyo(pT(fx, fy))} '
          'α + β = ${jyo(numText(ans))}');
    case 4:
      final p = _p(r), t = rnd(r, 1, 6), d = t + p;
      final (g, _) = paraSk(p, reach: t.toDouble());
      final py = sqrt(4 * p * t);
      dotPt(g, 'F', p.toDouble(), 0);
      dotPt(g, 'P', t.toDouble(), py);
      g.seg('P', 'F');
      final fig = g.build();
      final (gs, box) = paraSk(p, reach: t.toDouble());
      dotPt(gs, 'F', p.toDouble(), 0);
      dotPt(gs, 'P', t.toDouble(), py);
      dotPt(gs, 'H', -p.toDouble(), py);
      gs.seg('P', 'F');
      gs.dash('P', 'H');
      lineIn(gs, box, 1, 0, -p.toDouble());
      return gInt(r, '그림과 같이 포물선 ${paraT(p)} 위의 점 P에서 초점 F까지의 거리가 $d일 때, 점 P의 x좌표는?', t, [d, d + p, t + 2 * p, d + 2 * p],
          '점 P에서 준선 x = −$p에 내린 수선의 발을 H라 하면 PF = PH = x + ${jyo(p)} ${jira('x + $p = $d')} x = ${jyo('$t')} '
          '좌표로 거리를 계산하는 것보다 정의(초점까지 거리 = 준선까지 거리)를 쓰는 쪽이 근호 없이 바로 끝나요.',
          figure: fig, solution: gs.build());
    default:
      final q = _ps(r), t = pick(r, const [1, 2, 3]), s = r.nextBool() ? 1 : -1;
      final a = s * 2 * q.abs() * t, b = q * t * t;
      return gInt(r, '초점이 F(0, ${numText(q)})이고 꼭짓점이 원점인 포물선이 점 (${numText(a)}, k)를 지날 때, k의 값은?', b, [-b, 2 * b, b + q, a],
          '초점 (0, p)이고 꼭짓점이 원점이면 x² = 4py예요. p = ${jira(numText(q))} x² = ${_cv(4 * q, 'y')}, ${a * a} = ${numText(4 * q)}k에서 k = ${jyo(numText(b))}');
  }
}

ElemProblem _t1Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final p = _ps(r), v = r.nextBool();
      final axis = v ? 'y축' : 'x축';
      return gInt(r, '포물선 ${paraT(p, vertical: v)}의 초점을 지나고 $axis에 수직인 직선이 포물선과 만나는 두 점 사이의 거리는?', 4 * p.abs(),
          [2 * p.abs(), p.abs(), 8 * p.abs(), 4 * p.abs() + 2],
          '초점 위의 점은 초점까지의 거리가 준선까지의 거리 2|p|와 같아요. 두 점이 초점의 양쪽에 있으니 거리는 2 × 2|p| = ${jyo('${4 * p.abs()}')} '
          '식에 넣어 풀어도 ${v ? 'x' : 'y'}² = 4p², 곧 ±2p가 나와요.');
    case 1:
      final p = _p(r);
      final a = rnd(r, 2, 6);
      final bmax = sqrt(4 * p * a);
      final cand = [for (var b = 1; b < bmax; b++) b];
      final b = cand.isEmpty ? 0 : pick(r, cand) * (r.nextBool() ? 1 : -1);
      final (g, _) = paraSk(p, reach: a.toDouble());
      dotPt(g, 'F', p.toDouble(), 0);
      dotPt(g, 'A', a.toDouble(), b.toDouble());
      final fig = g.build();
      final (gs, box2) = paraSk(p, reach: a.toDouble());
      dotPt(gs, 'F', p.toDouble(), 0);
      dotPt(gs, 'A', a.toDouble(), b.toDouble());
      dotPt(gs, 'P', b * b / (4 * p), b.toDouble());
      dotPt(gs, 'H', -p.toDouble(), b.toDouble());
      gs.seg('P', 'F');
      gs.seg('A', 'P');
      gs.dash('P', 'H');
      lineIn(gs, box2, 1, 0, -p.toDouble());
      return gInt(r, '그림과 같이 포물선 ${paraT(p)} 위의 점 P와 점 A${pT(a, b)}에 대하여 PA + PF의 최솟값은? (단, F는 포물선의 초점이다.)', a + p,
          [a, a + 2 * p, (a - p).abs(), a + p + 1],
          'P에서 준선 x = −$p에 내린 수선의 발을 H라 하면 PF = PH라 PA + PF = PA + PH예요. A에서 준선에 수선을 그을 때 P가 그 위에 있으면 가장 짧아서 '
          '최솟값은 A에서 준선까지의 거리 $a + $p = ${jyo('${a + p}')} 좌표로 PF를 근호로 쓰면 최솟값을 찾기 어렵지만, 정의로 PF를 PH로 바꾸면 한 직선 위의 거리가 돼요.',
          figure: fig, solution: gs.build());
    case 2:
      final p = _p(r), s = pick(r, const [1, 2]);
      final t = p * s * s, y = 2 * p * s;
      final area = p * s * (t + p);
      final (g, _) = paraSk(p, reach: t.toDouble());
      dotPt(g, 'F', p.toDouble(), 0);
      dotPt(g, 'P', t.toDouble(), y.toDouble());
      final fig = g.build();
      final (gs, box2) = paraSk(p, reach: t.toDouble());
      dotPt(gs, 'F', p.toDouble(), 0);
      dotPt(gs, 'P', t.toDouble(), y.toDouble());
      dotPt(gs, 'H', -p.toDouble(), y.toDouble());
      gs.seg('P', 'F');
      gs.seg('P', 'H');
      gs.seg('H', 'F');
      lineIn(gs, box2, 1, 0, -p.toDouble());
      return gInt(r, '그림과 같이 포물선 ${paraT(p)} 위의 점 P에서 준선에 내린 수선의 발을 H라 하자. 점 P의 x좌표가 $t일 때, 삼각형 PFH의 넓이는? '
          '(단, F는 포물선의 초점이고, 점 P는 제1사분면 위의 점이다.)', area, [2 * area, p * s * t, area + p * s, (t + p) * y],
          'PH = $t + $p = ${t + p}, 점 P의 y좌표는 ${t * 4 * p}의 양의 제곱근 ${jyo('$y')} 높이는 P의 y좌표라 넓이는 {1/2} × ${t + p} × $y = ${jyo('$area')}',
          figure: fig, solution: gs.build());
    case 3:
      final p = _p(r), m = rnd(r, 2, 8);
      final s = 2 * m + 2 * p;
      return gInt(r, '포물선 ${paraT(p)} 위의 두 점 A, B에 대하여 AF + BF = $s일 때, 선분 AB의 중점의 x좌표는? (단, F는 포물선의 초점이다.)', m,
          [s ~/ 2, m + p, s - p, m - 1],
          '정의로 AF = x₁ + $p, BF = x₂ + ${jyo(p)} 더하면 x₁ + x₂ + ${2 * p} = $s, x₁ + x₂ = ${2 * m}이라 중점의 x좌표는 ${jyo('$m')} '
          '두 점의 좌표를 따로 구할 필요가 없어요.');
    case 4:
      final p = _p(r), t = pick(r, const [1, 2, 3]), s = r.nextBool() ? 1 : -1;
      final a = s * 2 * p * t, b = p * t * t;
      return gInt(r, '포물선 ${paraT(p, vertical: true)} 위의 점 P(${numText(a)}, $b)에서 초점까지의 거리는?', b + p, [b, b + 2 * p, a.abs(), b + 4 * p],
          '준선이 y = −$p이라 초점까지의 거리는 준선까지의 거리 $b + $p = ${jyo('${b + p}')}');
    default:
      final p = _ps(r), k = sgnRnd(r, 1, 4), h = sgnRnd(r, 1, 3);
      final c = k * k - 4 * p * h;
      final eq = '${polyT([(1, 'y²'), (-2 * k, 'y'), (-4 * p, 'x'), (c, '')])} = 0';
      final ans = h + p + k;
      return gInt(r, '포물선 $eq의 초점의 좌표가 (α, β)일 때, α + β의 값은?', ans, [h + k, h - p + k, ans + 2, -ans],
          '${jro(paraShT(p, h, k))} 고치면 꼭짓점이 ${pT(h, k)}, p = ${jyo(numText(p))} 초점은 ${pT(h + p, k)}이라 α + β = ${jyo(numText(ans))}');
  }
}

final ElemTree _h3Conic1 = manuscriptTree(
  id: '고3-이차곡선-01',
  title: '포물선',
  codes: _codesPara,
  summary: '초점 F와 준선 l에 이르는 거리가 같은 점들이 포물선이에요. p ≠ 0에서 초점 (p, 0) · 준선 x = −p이면 y² = 4px, 초점 (0, p) · 준선 y = −p이면 x² = 4py예요. '
      '포물선 y² = 4px 위의 점 (x, y)에서 초점까지의 거리는 준선까지의 거리 |x + p|와 같아요.',
  stages: [
    stage('고3-이차곡선-01', 'check', _check, '개념 이해', 25, 'H3-CN-01-K', _t1Check),
    stage('고3-이차곡선-01', 'compute', _c, '초점 · 준선 · 포물선의 방정식', 45, 'H3-CN-01-C', _t1Calc),
    stage('고3-이차곡선-01', 'compute2', _c, '정의로 거리 바꾸기 · 최솟값 · 넓이 · 평행이동', 60, 'H3-CN-01-D', _t1Deep),
  ],
);

// ───────────────────────── 2. 타원 ─────────────────────────

const List<GeoFact> _t2Facts = [
  ("타원은 평면 위의 서로 다른 두 점 F, F'으로부터의 거리의 합이 일정한 점들의 집합이다.", true, "이것이 타원의 정의예요. 두 점 F, F'을 타원의 초점이라고 해요."),
  ("타원 {x²/a²} + {y²/b²} = 1 (a > b > 0)의 두 초점을 F(c, 0), F'(−c, 0)이라 하면 c² = a² + b²이다.", false,
      'c² = a² − b²예요. 단축의 끝점 (0, b)에서 두 초점까지의 거리가 각각 a라서 피타고라스 정리로 b² + c² = a²이에요.'),
  ('타원 위의 한 점에서 두 초점까지의 거리의 합은 장축의 길이와 같다.', true, '장축의 끝점 (a, 0)에서 재 보면 (a − c) + (a + c) = 2a, 곧 장축의 길이예요.'),
  ('타원 {x²/a²} + {y²/b²} = 1에서 a > b > 0이면 장축의 길이는 2b이다.', false, '장축은 x축 위에 있고 길이는 2a예요. 2b는 단축의 길이예요.'),
  ('타원 {x²/a²} + {y²/b²} = 1에서 0 < a < b이면 두 초점은 y축 위에 있다.', true, 'y² 아래 분모가 더 커서 장축이 y축 위에 있고, 초점도 y축 위의 (0, ±√{b² − a²})예요.'),
  ('타원 {x²/a²} + {y²/b²} = 1은 x축, y축, 원점에 대하여 각각 대칭이다.', true, 'x를 −x로, y를 −y로 바꿔도 식이 그대로예요.'),
  ('타원의 두 초점 사이의 거리는 장축의 길이보다 길다.', false, "두 초점은 장축의 두 끝점 사이에 있어서 FF' = 2c < 2a예요."),
  ('타원 {x²/25} + {y²/9} = 1의 두 초점의 좌표는 (4, 0), (−4, 0)이다.', true, 'c² = 25 − 9 = 16이라 c = 4예요.'),
  ('타원 {x²/16} + {y²/25} = 1의 두 초점은 x축 위에 있다.', false, 'y² 아래 분모가 더 커서 장축이 y축 위에 있어요. 초점은 (0, 3), (0, −3)이에요.'),
  ("타원 위의 점 P와 두 초점 F, F'에 대하여 삼각형 PFF'의 둘레의 길이는 점 P의 위치에 관계없이 일정하다. (단, 점 P는 장축 위에 있지 않다.)", true,
      "PF + PF' = 2a, FF' = 2c라서 둘레는 언제나 2a + 2c예요."),
];

ElemProblem _t2Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t2Facts);
    case 1:
      final (a2, b2, c) = pick(r, _ellPool);
      final v = r.nextBool();
      final eq = v ? ellT(b2, a2) : ellT(a2, b2);
      final ans = v ? '(0, $c), (0, −$c)' : '($c, 0), (−$c, 0)';
      final s2 = a2 + b2;
      final cw = isqrt(s2) ?? -1;
      return h1Choice(r, '타원 $eq의 두 초점의 좌표는?', ans, [
        v ? '($c, 0), (−$c, 0)' : '(0, $c), (0, −$c)',
        if (cw > 0) v ? '(0, $cw), (0, −$cw)' : '($cw, 0), (−$cw, 0)' else v ? '(0, ${rad(s2)}), (0, −${rad(s2)})' : '(${rad(s2)}, 0), (−${rad(s2)}, 0)',
        v ? '(0, ${rad(a2)}), (0, −${rad(a2)})' : '(${rad(a2)}, 0), (−${rad(a2)}, 0)',
        v ? '(0, ${c + 1}), (0, −${c + 1})' : '(${c + 1}, 0), (−${c + 1}, 0)',
        v ? '(0, ${c * 2}), (0, −${c * 2})' : '(${c * 2}, 0), (−${c * 2}, 0)',
      ], '분모가 큰 쪽(${v ? 'y²' : 'x²'} 아래 $a2)에 장축이 있어요. c² = $a2 − $b2 = ${c * c}에서 c = ${jira('$c')} 두 초점은 ${jyo(ans)}');
    case 2:
      final (a2, b2, c) = pick(r, _ellPool);
      final ok = r.nextBool();
      final long = rad(4 * a2);
      final shown = ok ? long : pick(r, [rad(4 * b2), rad(a2), '${2 * c}']);
      return gOx('타원 ${ellT(a2, b2)}의 장축의 길이는 $shown이다.', ok,
          '분모가 큰 x² 아래가 a² = ${jira('$a2')} a = ${rad(a2)}, 장축의 길이는 2a = ${jyo(long)}');
    default:
      final (a, b2, c) = pick(r, _ellA);
      final ans = ellT(a * a, b2);
      return h1Choice(r, "두 초점 F($c, 0), F'(−$c, 0)으로부터의 거리의 합이 ${2 * a}인 타원의 방정식은?", ans,
          [ellT(a * a, a * a + c * c), ellT(b2, a * a), ellT(4 * a * a, b2), ellT(a * a, c * c), hypT(a * a, b2)],
          '거리의 합 2a = ${2 * a}에서 a = ${jira('$a')} b² = a² − c² = ${a * a} − ${c * c} = ${jyo('$b2')} 그래서 ${jyo(ans)}');
  }
}

ElemProblem _t2Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (a2, b2, c) = pick(r, _ellPool);
      return gInt(r, "타원 ${ellT(a2, b2)}의 두 초점의 좌표가 (c, 0), (−c, 0)일 때, 양수 c의 값은?", c, [],
          'c² = $a2 − $b2 = ${c * c}에서 c = ${jyo('$c')} 타원은 「큰 분모 − 작은 분모」예요.');
    case 1:
      final (a2, b2, _) = pick(r, _ellPool);
      final major = r.nextBool();
      final s2 = 4 * (major ? a2 : b2);
      return gLen(r, '타원 ${ellT(a2, b2)}의 ${major ? '장축' : '단축'}의 길이는?', s2, [4 * (major ? b2 : a2), major ? a2 : b2, 4 * (a2 - b2), 2 * s2],
          '${major ? '장축' : '단축'}의 길이는 2${major ? 'a' : 'b'}이고 ${major ? 'a' : 'b'}² = ${jyo('${major ? a2 : b2}')} 그래서 2 × ${rad(major ? a2 : b2)} = ${jyo(rad(s2))}');
    case 2:
      final (a2, b2, c) = pick(r, _ellPool);
      final fig = () {
        final (g, _) = ellSk(sqrt(a2), sqrt(b2));
        fociPts(g, c.toDouble());
        final th = pi * (0.25 + 0.3 * r.nextDouble());
        dotPt(g, 'P', sqrt(a2) * cos(th), sqrt(b2) * sin(th));
        g.seg('P', 'F');
        g.seg('P', "F'");
        return g.build();
      }();
      return gLen(r, "그림과 같이 타원 ${ellT(a2, b2)} 위의 점 P와 두 초점 F, F'에 대하여 PF + PF'의 값은?", 4 * a2,
          [4 * b2, a2, 4 * c * c, 4 * (a2 + b2)],
          "타원의 정의로 PF + PF'은 장축의 길이 2a와 같아요. a² = $a2이라 2a = ${jyo(rad(4 * a2))} 점 P의 좌표를 몰라도 돼요.",
          figure: fig);
    case 3:
      final (a, b2, c) = pick(r, _ellA);
      final ans = a * a + b2;
      return gInt(r, "두 초점 F($c, 0), F'(−$c, 0)으로부터의 거리의 합이 ${2 * a}인 타원의 방정식이 {x²/m} + {y²/n} = 1일 때, m + n의 값은?", ans, [],
          'a = $a, c = ${jira('$c')} m = a² = ${a * a}, n = a² − c² = ${jyo('$b2')} m + n = ${jyo('$ans')}');
    case 4:
      final (a2, b2, c) = pick(r, _ellPool);
      return gInt(r, '타원 ${ellT(b2, a2)}의 두 초점 사이의 거리는?', 2 * c, [],
          'y² 아래 분모 ${jga(a2)} 더 커서 초점은 y축 위에 있어요. c² = $a2 − $b2 = ${c * c}, c = ${jira('$c')} 두 초점 (0, ±$c) 사이의 거리는 ${jyo('${2 * c}')}');
    default:
      final (a2, b2, c) = pick(r, _ellPool);
      return gInt(r, '타원 {x²/k} + {y²/$b2} = 1의 한 초점의 좌표가 ($c, 0)일 때, 상수 k의 값은?', a2, [],
          '초점이 x축 위에 있으니 k가 더 큰 분모예요. c² = k − $b2 = ${jira('${c * c}')} k = ${jyo('$a2')}');
  }
}

/// ∠FPF' = 90°인 타원 위의 점 P(제1사분면).
(double, double) _ellRightP(int a2, int b2, int c) {
  final x = sqrt(a2 * (c * c - b2) / (c * c));
  final y = b2 / c;
  return (x, y);
}

ElemProblem _t2Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (a, b2, c) = pick(r, _ellA);
      final ans = 2 * a + 2 * c;
      final (g, _) = ellSk(a.toDouble(), sqrt(b2));
      fociPts(g, c.toDouble());
      dotPt(g, 'P', a * cos(1.1), sqrt(b2) * sin(1.1));
      g.seg('P', 'F');
      g.seg('P', "F'");
      g.seg('F', "F'");
      return gInt(r, "그림과 같이 타원 ${ellT(a * a, b2)} 위의 점 P와 두 초점 F, F'에 대하여 삼각형 PFF'의 둘레의 길이는? (단, 점 P는 x축 위에 있지 않다.)", ans, [],
          "PF + PF' = 2a = ${2 * a}, FF' = 2c이고 c² = ${a * a} − $b2 = ${jira('${c * c}')} FF' = ${jyo(2 * c)} 둘레는 ${2 * a} + ${2 * c} = ${jyo('$ans')}",
          figure: g.build());
    case 1:
      final pool = [for (final e in _ellPool) if (e.$3 * e.$3 > e.$2) e];
      final (a2, b2, c) = pick(r, pool);
      final (px, py) = _ellRightP(a2, b2, c);
      final (g, _) = ellSk(sqrt(a2), sqrt(b2));
      fociPts(g, c.toDouble());
      dotPt(g, 'P', px, py);
      g.seg('P', 'F');
      g.seg('P', "F'");
      g.rights.add(('F', 'P', "F'"));
      return gInt(r, "그림과 같이 타원 ${ellT(a2, b2)} 위의 점 P와 두 초점 F, F'에 대하여 ∠FPF' = 90°일 때, 삼각형 PFF'의 넓이는?", b2, [],
          "PF = m, PF' = n이라 하면 정의로 m + n = 2a, 직각이라 m² + n² = (2c)²예요. (m + n)² − (m² + n²) = 2mn = 4a² − 4c² = 4b²라 "
          '넓이 {1/2}mn = b² = ${jyo('$b2')} P의 좌표를 구해 넓이를 재는 것보다 정의와 피타고라스 정리를 함께 쓰는 쪽이 훨씬 짧아요.',
          figure: g.build());
    case 2:
      final (a, b2, c) = pick(r, _ellA);
      final d = rnd(r, a - c, a + c);
      final ans = 2 * a - d;
      return gInt(r, "타원 ${ellT(a * a, b2)} 위의 점 P와 두 초점 F, F'에 대하여 PF = $d일 때, PF'의 값은?", ans, [],
          "정의로 PF + PF' = 2a = ${jyo(2 * a)} PF' = ${2 * a} − $d = ${jyo('$ans')}");
    case 3:
      final (a2, b2, c) = pick(r, _ellPool);
      final h = sgnRnd(r, 1, 4), k = sgnRnd(r, 1, 4);
      final ans = 2 * h + 2 * k;
      return gInt(r, '타원 ${ellT(a2, b2, h: h, k: k)}의 두 초점의 좌표가 (p, q), (r, s)일 때, p + q + r + s의 값은?', ans,
          [h + k, 2 * h, 2 * k, ans + 2 * c],
          '${ellT(a2, b2)}의 초점 (±$c, 0)을 x축의 방향으로 ${numText(h)}, y축의 방향으로 ${numText(k)}만큼 옮기면 '
          '${pT(h + c, k)}, ${jyo(pT(h - c, k))} 더하면 2 × ${numText(h)} + 2 × ${numText(k)} = ${jyo(numText(ans))}',
          );
    case 4:
      final (a, b, c) = pick(r, _ellInt);
      return gInt(r, '장축의 길이가 ${2 * a}이고 두 초점 사이의 거리가 ${2 * c}인 타원의 단축의 길이는?', 2 * b, [],
          'a = $a, c = ${jira('$c')} b² = a² − c² = ${a * a} − ${c * c} = ${b * b}, b = ${jyo('$b')} 단축의 길이는 2b = ${jyo('${2 * b}')}');
    default:
      final cands = [for (final e in _ellPts) if (e.$1 > e.$2) e];
      final (a2, b2, x, y) = pick(r, cands);
      return gInt(r, '타원 {x²/$a2} + {y²/k} = 1이 점 ${jeul(pT(x, y))} 지날 때, 상수 k의 값은?', b2, [],
          '점의 좌표를 넣으면 ${Fr(x * x, a2).text} + {${y * y}/k} = ${jyo('1')} {${y * y}/k} = 1 − ${Fr(x * x, a2).text} = ${jira(Fr(a2 - x * x, a2).text)} k = ${jyo('$b2')}');
  }
}

final ElemTree _h3Conic2 = manuscriptTree(
  id: '고3-이차곡선-02',
  title: '타원',
  codes: _codesEll,
  summary: "두 초점 F, F'까지의 거리의 합이 2a로 일정한 점들이 타원이에요. {x²/a²} + {y²/b²} = 1 (a > b > 0)이면 초점은 (±c, 0)이고 c² = a² − b², "
      '장축의 길이는 2a, 단축의 길이는 2b예요. 큰 분모가 있는 쪽에 장축과 초점이 있어요.',
  stages: [
    stage('고3-이차곡선-02', 'check', _check, '개념 이해', 25, 'H3-CN-02-K', _t2Check),
    stage('고3-이차곡선-02', 'compute', _c, '초점 · 장축 · 단축 · 타원의 방정식', 45, 'H3-CN-02-C', _t2Calc),
    stage('고3-이차곡선-02', 'compute2', _c, '정의 · 둘레 · 직각 삼각형의 넓이 · 평행이동', 60, 'H3-CN-02-D', _t2Deep),
  ],
);

// ───────────────────────── 3. 쌍곡선 ─────────────────────────

const List<GeoFact> _t3Facts = [
  ("쌍곡선은 평면 위의 서로 다른 두 점 F, F'으로부터의 거리의 차가 일정한 점들의 집합이다.", true, "이것이 쌍곡선의 정의예요. 두 점 F, F'을 쌍곡선의 초점이라고 해요."),
  ("쌍곡선 {x²/a²} − {y²/b²} = 1의 두 초점을 F(c, 0), F'(−c, 0)이라 하면 c² = a² − b²이다.", false,
      'c² = a² + b²예요. 쌍곡선은 초점이 꼭짓점보다 바깥에 있어서 c > a예요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = 1의 점근선의 방정식은 y = ±{b/a}x이다.', true, '{x²/a²} − {y²/b²} = 0, 곧 y = ±{b/a}x에 한없이 가까워져요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = 1의 점근선의 방정식은 y = ±{a/b}x이다.', false, '점근선은 y = ±{b/a}x예요. x 아래 a, y 아래 b를 그대로 「y 쪽 ÷ x 쪽」으로 읽어요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = 1의 주축의 길이는 2a이다.', true, '두 꼭짓점 (a, 0), (−a, 0)을 이은 선분이 주축이라 길이가 2a예요.'),
  ("쌍곡선 위의 점 P와 두 초점 F, F'에 대하여 |PF − PF'|의 값은 주축의 길이와 같다.", true, '꼭짓점 (a, 0)에서 재 보면 (c + a) − (c − a) = 2a, 곧 주축의 길이예요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = −1의 두 초점은 x축 위에 있다.', false, '우변이 −1이면 y축과 만나고 초점도 y축 위의 (0, ±c)에 있어요.'),
  ('쌍곡선은 점근선과 만난다.', false, '쌍곡선은 점근선에 한없이 가까워지지만 만나지는 않아요.'),
  ('쌍곡선 {x²/9} − {y²/16} = 1의 두 초점의 좌표는 (5, 0), (−5, 0)이다.', true, 'c² = 9 + 16 = 25라 c = 5예요.'),
  ('두 쌍곡선 {x²/a²} − {y²/b²} = 1과 {x²/a²} − {y²/b²} = −1의 점근선은 같다.', true, '두 곡선 모두 {x²/a²} − {y²/b²} = 0, 곧 y = ±{b/a}x에 가까워져요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = 1의 꼭짓점의 좌표는 (0, b), (0, −b)이다.', false, '이 쌍곡선은 y축과 만나지 않아요. 꼭짓점은 (a, 0), (−a, 0)이에요.'),
];

/// 점근선 글 y = ±{b/a}x.
String asymT(int a, int b, {bool vertical = false}) => pmxT(vertical ? Fr(a, b) : Fr(b, a));

/// y = ±kx 글(k = 1이면 y = ±x).
String pmxT(Fr k) => k == fi(1) ? 'y = ±x' : 'y = ±${k.text}x';

ElemProblem _t3Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t3Facts);
    case 1:
      final (a, b, c) = pick(r, _hypInt);
      final eq = hypT(a * a, b * b);
      final ans = asymT(a, b);
      return h1Choice(r, '쌍곡선 $eq의 점근선의 방정식은?', ans,
          [asymT(b, a), pmxT(Fr(c, a)), pmxT(Fr(b, c)), pmxT(Fr(a, c)), pmxT(Fr(b * b, a * a))],
          'a = $a, b = ${jira('$b')} 점근선은 y = ±{b/a}x = ±${Fr(b, a).text}x예요.');
    case 2:
      final (a2, b2, c) = pick(r, _hypPool);
      final ok = r.nextBool();
      final shown = ok ? c : pick(r, [if (a2 - b2 > 0 && isqrt(a2 - b2) != null && isqrt(a2 - b2) != c) isqrt(a2 - b2)!, c + 1, c * 2]);
      return gOx('쌍곡선 ${hypT(a2, b2)}의 두 초점의 좌표는 ($shown, 0), (−$shown, 0)이다.', shown == c,
          '쌍곡선은 c² = a² + b² = $a2 + $b2 = ${jira('${c * c}')} c = ${jyo('$c')} 타원처럼 빼면 안 돼요.');
    default:
      final (a, b2, c) = pick(r, _hypA);
      final ans = hypT(a * a, b2);
      return h1Choice(r, "두 초점 F($c, 0), F'(−$c, 0)으로부터의 거리의 차가 ${2 * a}인 쌍곡선의 방정식은?", ans,
          [hypT(a * a, c * c + a * a), hypT(b2, a * a), hypT(a * a, b2, vertical: true), ellT(c * c, b2), hypT(4 * a * a, b2)],
          '거리의 차 2a = ${2 * a}에서 a = ${jira('$a')} b² = c² − a² = ${c * c} − ${a * a} = ${jyo('$b2')} 그래서 ${jyo(ans)}');
  }
}

ElemProblem _t3Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (a2, b2, c) = pick(r, _hypPool);
      return gInt(r, '쌍곡선 ${hypT(a2, b2)}의 두 초점의 좌표가 (c, 0), (−c, 0)일 때, 양수 c의 값은?', c, [],
          'c² = $a2 + $b2 = ${c * c}에서 c = ${jyo('$c')} 쌍곡선은 두 분모를 더해요.');
    case 1:
      final (a2, b2, _) = pick(r, _hypPool);
      return gLen(r, '쌍곡선 ${hypT(a2, b2)}의 주축의 길이는?', 4 * a2, [4 * b2, a2, 4 * (a2 + b2), 2 * a2],
          '주축의 길이는 2a이고 a² = ${jira('$a2')} 2a = ${jyo(rad(4 * a2))}');
    case 2:
      final (a, b, _) = pick(r, _hypInt);
      return gFr(r, '쌍곡선 ${hypT(a * a, b * b)}의 두 점근선 중 기울기가 양수인 직선의 기울기는?', Fr(b, a),
          [Fr(a, b), Fr(b * b, a * a), Fr(b, a) + fi(1), Fr(b, 2 * a), Fr(2 * b, a)],
          '점근선은 y = ±{b/a}x이고 a = $a, b = ${jira('$b')} 양수인 기울기는 ${jyo(Fr(b, a).text)}', positive: true);
    case 3:
      final (a2, b2, c) = pick(r, _hypPool);
      final fig = () {
        final (g, _) = hypSk(sqrt(a2), sqrt(b2));
        fociPts(g, c.toDouble());
        final u = 0.9;
        dotPt(g, 'P', sqrt(a2) * (exp(u) + exp(-u)) / 2, sqrt(b2) * (exp(u) - exp(-u)) / 2);
        g.seg('P', 'F');
        g.seg('P', "F'");
        return g.build();
      }();
      return gLen(r, "그림과 같이 쌍곡선 ${hypT(a2, b2)} 위의 제1사분면의 점 P와 두 초점 F, F'에 대하여 PF' − PF의 값은?", 4 * a2,
          [4 * b2, a2, 4 * c * c, 4 * (a2 + b2)],
          "P가 오른쪽 가지 위에 있으니 F'에서 더 멀어요. 정의로 PF' − PF = 2a이고 a² = $a2이라 2a = ${jyo(rad(4 * a2))}",
          figure: fig);
    case 4:
      final (a, b2, c) = pick(r, _hypA);
      return gInt(r, "두 초점 F($c, 0), F'(−$c, 0)으로부터의 거리의 차가 ${2 * a}인 쌍곡선의 방정식이 {x²/m} − {y²/n} = 1일 때, n의 값은?", b2, [],
          'a = $a, c = ${jira('$c')} n = b² = c² − a² = ${c * c} − ${a * a} = ${jyo('$b2')}');
    default:
      final (a2, b2, c) = pick(r, _hypPool);
      return gInt(r, '쌍곡선 ${hypT(a2, b2, vertical: true)}의 두 초점 사이의 거리는?', 2 * c, [],
          '우변이 −1이라 초점은 y축 위에 있어요. c² = $a2 + $b2 = ${c * c}, c = ${jira('$c')} 거리는 ${jyo('${2 * c}')}');
  }
}

ElemProblem _t3Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (a2, b2, c) = pick(r, _hypPool);
      final x = sqrt(a2 * (c * c + b2) / (c * c)), y = b2 / c;
      final (g, _) = hypSk(sqrt(a2), sqrt(b2));
      fociPts(g, c.toDouble());
      dotPt(g, 'P', x, y);
      g.seg('P', 'F');
      g.seg('P', "F'");
      g.rights.add(('F', 'P', "F'"));
      return gInt(r, "그림과 같이 쌍곡선 ${hypT(a2, b2)} 위의 점 P와 두 초점 F, F'에 대하여 ∠FPF' = 90°일 때, 삼각형 PFF'의 넓이는?", b2, [],
          "PF' = m, PF = n이라 하면 정의로 m − n = 2a, 직각이라 m² + n² = (2c)²예요. (m² + n²) − (m − n)² = 2mn = 4c² − 4a² = 4b²라 "
          '넓이 {1/2}mn = b² = ${jyo('$b2')} 타원(넓이 b²)과 같은 꼴이에요.',
          figure: g.build());
    case 1:
      final (a, b2, c) = pick(r, _hypA);
      final d = rnd(r, c - a + 1, c - a + 6);
      return gInt(r, "쌍곡선 ${hypT(a * a, b2)} 위의 점 P와 두 초점 F($c, 0), F'(−$c, 0)에 대하여 PF = $d일 때, PF'의 값은? (단, 점 P는 제1사분면 위의 점이다.)",
          d + 2 * a, [],
          "P가 오른쪽 가지에 있으니 F'에서 더 멀어요. PF' − PF = 2a = ${2 * a}이라 PF' = $d + ${2 * a} = ${jyo('${d + 2 * a}')}");
    case 2:
      final (a, b2, c) = pick(r, _hypA);
      final d = rnd(r, c - a + 1, c - a + 5);
      final ans = 2 * d + 2 * a + 2 * c;
      return gInt(r, "쌍곡선 ${hypT(a * a, b2)} 위의 제1사분면의 점 P와 두 초점 F($c, 0), F'(−$c, 0)에 대하여 PF = $d일 때, 삼각형 PFF'의 둘레의 길이는?",
          ans, [],
          "PF' = PF + 2a = $d + ${2 * a} = ${d + 2 * a}, FF' = 2c = ${jyo('${2 * c}')} 둘레는 $d + ${d + 2 * a} + ${2 * c} = ${jyo('$ans')}");
    case 3:
      final (a0, b0, c0) = pick(r, const [(3, 4, 5), (4, 3, 5), (5, 12, 13), (12, 5, 13), (8, 15, 17)]);
      final k = pick(r, const [1, 2]);
      final a = a0 * k, c = c0 * k;
      return gInt(r, '두 점근선의 방정식이 ${asymT(a0, b0)}이고 한 초점의 좌표가 ($c, 0)인 쌍곡선의 방정식이 {x²/m} − {y²/n} = 1일 때, m의 값은?', a * a, [],
          '점근선에서 b = ${Fr(b0, a0).text}a, 초점에서 a² + b² = ${jyo('${c * c}')} a² + ${Fr(b0 * b0, a0 * a0).text}a² = ${c * c}, '
          '${Fr(c0 * c0, a0 * a0).text}a² = ${c * c}이라 m = a² = ${jyo('${a * a}')}');
    case 4:
      final (a2, b2, c) = pick(r, _hypPool);
      final h = sgnRnd(r, 1, 4), k = sgnRnd(r, 1, 4);
      final ans = 2 * h + 2 * k;
      return gInt(r, '쌍곡선 ${hypT(a2, b2, h: h, k: k)}의 두 초점의 좌표가 (p, q), (r, s)일 때, p + q + r + s의 값은?', ans,
          [h + k, 2 * h, 2 * k, ans + 2 * c],
          '${hypT(a2, b2)}의 초점 (±$c, 0)을 옮기면 ${pT(h + c, k)}, ${jyo(pT(h - c, k))} 더하면 ${jyo(numText(ans))}');
    default:
      final cands = <(int, int, int, int)>[
        for (final (a1, b1, c) in _ellPool)
          for (var a2 = 1; a2 < c * c; a2++) if (c <= 6) (a1, b1, a2, c * c - a2),
      ];
      final (a1, b1, a2, k) = pick(r, cands);
      final c2 = a1 - b1;
      return gInt(r, '타원 ${jwa(ellT(a1, b1))} 쌍곡선 {x²/$a2} − {y²/k} = 1의 초점이 일치할 때, 상수 k의 값은?', k, [],
          '타원의 c² = $a1 − $b1 = ${jyo('$c2')} 쌍곡선의 c² = $a2 + k라 $a2 + k = $c2, k = ${jyo('$k')} 타원은 빼고, 쌍곡선은 더해요.');
  }
}

final ElemTree _h3Conic3 = manuscriptTree(
  id: '고3-이차곡선-03',
  title: '쌍곡선',
  codes: _codesHyp,
  summary: "두 초점 F, F'까지의 거리의 차가 2a로 일정한 점들이 쌍곡선이에요. {x²/a²} − {y²/b²} = 1이면 초점은 (±c, 0)이고 c² = a² + b², "
      '주축의 길이는 2a, 점근선은 y = ±{b/a}x예요. 우변이 −1이면 초점이 y축 위에 있어요.',
  stages: [
    stage('고3-이차곡선-03', 'check', _check, '개념 이해', 25, 'H3-CN-03-K', _t3Check),
    stage('고3-이차곡선-03', 'compute', _c, '초점 · 주축 · 점근선 · 쌍곡선의 방정식', 45, 'H3-CN-03-C', _t3Calc),
    stage('고3-이차곡선-03', 'compute2', _c, '정의 · 직각 삼각형의 넓이 · 점근선과 초점', 60, 'H3-CN-03-D', _t3Deep),
  ],
);

// ───────────────────────── 4. 이차곡선과 직선(접선) ─────────────────────────

const List<GeoFact> _t4Facts = [
  ('포물선 y² = 4px 위의 점 (x₁, y₁)에서의 접선의 방정식은 y₁y = 2p(x + x₁)이다.', true, 'y²은 y₁y로, x는 {(x + x₁)/2}로 바꿔요. 그래서 4px가 2p(x + x₁)가 돼요.'),
  ('타원 {x²/a²} + {y²/b²} = 1 위의 점 (x₁, y₁)에서의 접선의 방정식은 {x₁x/a²} + {y₁y/b²} = 1이다.', true, 'x²을 x₁x로, y²을 y₁y로 바꾸면 돼요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = 1 위의 점 (x₁, y₁)에서의 접선의 방정식은 {x₁x/a²} + {y₁y/b²} = 1이다.', false,
      '부호를 그대로 둬야 해요. 접선은 {x₁x/a²} − {y₁y/b²} = 1이에요.'),
  ('포물선 y² = 4px에 접하고 기울기가 m인 직선의 방정식은 y = mx + {p/m}이다.', true, 'y = mx + n을 넣은 이차방정식의 판별식이 0이 되는 n이 {p/m}이에요.'),
  ('타원 {x²/a²} + {y²/b²} = 1에 접하고 기울기가 m인 직선은 y = mx ± √{a²m² + b²}이다.', true, '판별식 D = 0에서 n² = a²m² + b²가 나와요.'),
  ('쌍곡선 {x²/a²} − {y²/b²} = 1에 접하고 기울기가 m인 직선은 m의 값에 관계없이 항상 두 개 있다.', false,
      'y = mx ± √{a²m² − b²}에서 근호 안이 양수, 곧 |m| > {b/a}일 때만 두 개 있어요.'),
  ('이차곡선과 직선의 방정식을 연립한 이차방정식의 판별식이 0이면 직선은 곡선에 접한다.', true, '중근이 하나뿐이라 만나는 점이 한 개, 곧 접해요.'),
  ('직선과 쌍곡선이 한 점에서만 만나면 그 직선은 쌍곡선에 접한다.', false,
      '점근선에 평행한 직선은 쌍곡선과 한 점에서만 만나지만 접선이 아니에요. 연립하면 이차항이 사라져 일차방정식이 돼요.'),
  ('포물선 위의 한 점에서의 접선은 그 점과 초점을 이은 직선과 항상 수직이다.', false, '수직이 되는 것은 꼭짓점 같은 특별한 경우뿐이에요.'),
  ('포물선 y² = 4px의 준선 위의 한 점에서 포물선에 그은 두 접선은 서로 수직이다.', true,
      '점 (−p, t)를 지나는 접선 y = mx + {p/m}에서 pm² + tm − p = 0, 두 기울기의 곱이 −1이에요.'),
];

/// 정수 계수 직선 ax + by = c(최대공약수로 나눔).
String lineT(int a, int b, int c) {
  var g = gcd(gcd(a.abs(), b.abs()), c.abs());
  if (g == 0) g = 1;
  if (a < 0 || (a == 0 && b < 0)) g = -g;
  return '${polyT([(a ~/ g, 'x'), (b ~/ g, 'y')])} = ${numText(c ~/ g)}';
}

/// 곡선 위의 점 (x₁, y₁)에서의 접선 글 {x₁x/a²} ± {y₁y/b²} = 1(음수 계수는 분수 앞에 −).
String tanT(int x1, int y1, int a2, int b2, {bool hyp = false}) {
  String f(int k, String v, int d) => '{${k.abs()}$v/$d}';
  final ys = hyp ? -y1 : y1;
  return '${x1 < 0 ? '−' : ''}${f(x1, 'x', a2)} ${ys < 0 ? '−' : '+'} ${f(y1, 'y', b2)} = 1';
}

/// 포물선 위의 정수 점: (p t², 2pt).
(int, int, int, int) _paraPt(Random r) {
  final p = pick(r, const [1, 2, 3]);
  final t = pick(r, const [1, 2, -1, -2]);
  return (p, t, p * t * t, 2 * p * t);
}

(int, int, int, int) _signPt((int, int, int, int) e, Random r) {
  final (a2, b2, x, y) = e;
  return (a2, b2, r.nextBool() ? x : -x, r.nextBool() ? y : -y);
}

ElemProblem _t4Check(Random r, int i) {
  switch (i % 5) {
    case 0:
    case 3:
      return factOx(r, _t4Facts);
    case 1:
      final (p, t, x1, y1) = _paraPt(r);
      final m0 = Fr(1, t);
      final b0 = fi(p * t);
      final ans = yLine(m0, b0);
      return h1Choice(r, '포물선 ${paraT(p)} 위의 점 ${pT(x1, y1)}에서의 접선의 방정식은?', ans,
          [yLine(m0, -b0), yLine(m0 * fi(2), b0), yLine(fi(t), b0), yLine(m0, b0 * fi(2)), yLine(-m0, b0), yLine(m0 * fi(2), b0 * fi(2))],
          'y₁y = 2p(x + x₁)에 넣으면 ${numText(y1)}y = ${2 * p}(x + $x1)이에요. 정리하면 ${jyo(ans)}');
    case 2:
      final (a2, b2, x1, y1) = _signPt(pick(r, _ellPts), r);
      final l = lcm(a2, b2);
      final ok = r.nextBool();
      final right = lineT(x1 * (l ~/ a2), y1 * (l ~/ b2), l);
      final wrongs = [lineT(x1 * (l ~/ a2), -y1 * (l ~/ b2), l), lineT(x1 * (l ~/ b2), y1 * (l ~/ a2), l)]..removeWhere((w) => w == right);
      final shown = ok || wrongs.isEmpty ? right : pick(r, wrongs);
      return gOx('타원 ${ellT(a2, b2)} 위의 점 ${pT(x1, y1)}에서의 접선의 방정식은 $shown이다.', shown == right,
          '접선은 {x₁x/a²} + {y₁y/b²} = 1이라 ${tanT(x1, y1, a2, b2)}, 정리하면 ${jyo(right)}');
    default:
      final (a2, b2, m, n) = pick(r, _ellTan);
      final ans = '±${rad(n * n)}';
      final ws = <String>{for (final w in [a2 * m * m, b2 + m * m, (a2 + b2) * m * m, a2 * m * m - b2, a2 + b2 * m * m, n * n + 1, n * n - 1, 4 * n * n, n * n + 2]) if (w > 0 && w != n * n) '±${rad(w)}'};
      return h1Choice(r, '기울기가 ${numText(m)}이고 타원 ${ellT(a2, b2)}에 접하는 직선의 방정식이 y = ${_cv(m, 'x')} + k일 때, k의 값을 모두 고른 것은?', ans,
          ws.toList(),
          'k² = a²m² + b² = $a2 × ${m * m} + $b2 = ${jira('${n * n}')} k = ${jyo(ans)}');
  }
}

ElemProblem _t4Calc(Random r, int i) {
  switch (i % 6) {
    case 0:
      final (p, t, x1, y1) = _paraPt(r);
      if (r.nextBool()) {
        return gInt(r, '포물선 ${paraT(p)} 위의 점 ${pT(x1, y1)}에서의 접선이 x축과 만나는 점의 x좌표는?', -x1, [x1, -2 * x1, -x1 - p, p],
            '접선은 ${numText(y1)}y = ${2 * p}(x + $x1)이에요. y = 0을 넣으면 x = ${jyo(numText(-x1))} 접점의 x좌표에 −를 붙인 값이에요.');
      }
      return gInt(r, '포물선 ${paraT(p)} 위의 점 ${pT(x1, y1)}에서의 접선의 y절편은?', p * t, [-p * t, 2 * p * t, y1, p],
          '접선은 ${numText(y1)}y = ${2 * p}(x + $x1)이에요. x = 0을 넣으면 ${numText(y1)}y = ${jira('${2 * p * x1}')} y = ${jyo(numText(p * t))}');
    case 1:
      final p = _p(r), m = pick(r, const [1, 2, 3, 4, -1, -2, -3]);
      final ans = Fr(p, m);
      return gFr(r, '포물선 ${paraT(p)}에 접하고 기울기가 ${numText(m)}인 직선의 y절편은?', ans, [Fr(m, p), -ans, ans * fi(2), Fr(4 * p, m), Fr(p, 2 * m)],
          '기울기 m인 접선은 y = mx + {p/m}이에요. p = $p, m = ${jira(numText(m))} y절편은 ${jyo(ans.text)} '
          '판별식으로 풀어도 (mx + n)² = ${4 * p}x에서 D = 0이 같은 값을 줘요.');
    case 2:
      final (a2, b2, x1, y1) = _signPt(pick(r, _ellPts), r);
      final askX = r.nextBool();
      final ans = askX ? Fr(a2, x1) : Fr(b2, y1);
      return gFr(r, '타원 ${ellT(a2, b2)} 위의 점 ${pT(x1, y1)}에서의 접선의 ${askX ? 'x' : 'y'}절편은?', ans,
          [askX ? Fr(x1, a2) : Fr(y1, b2), -ans, askX ? Fr(b2, x1) : Fr(a2, y1), ans * fi(2), ans + fi(1)],
          '접선은 ${jyo(tanT(x1, y1, a2, b2))} ${askX ? 'y' : 'x'} = 0을 넣으면 ${askX ? 'x' : 'y'} = ${jyo(ans.text)}');
    case 3:
      final (a2, b2, m, n) = pick(r, _ellTan);
      return gInt(r, '직선 y = ${_cv(m, 'x')} + n이 타원 ${ellT(a2, b2)}에 접할 때, 양수 n의 값은?', n, [],
          'n² = a²m² + b² = $a2 × ${m * m} + $b2 = ${jira('${n * n}')} n = ${jyo('$n')} '
          '타원 식에 y = ${_cv(m, 'x')} + n을 넣고 판별식 D = 0으로 풀어도 같은 식이 나와요.');
    case 4:
      final (a2, b2, x1, y1) = _signPt(pick(r, _hypPts), r);
      final ans = Fr(a2, x1);
      return gFr(r, '쌍곡선 ${hypT(a2, b2)} 위의 점 ${pT(x1, y1)}에서의 접선의 x절편은?', ans, [Fr(x1, a2), -ans, Fr(b2, x1), ans * fi(2), ans + fi(1)],
          '접선은 ${jyo(tanT(x1, y1, a2, b2, hyp: true))} y = 0을 넣으면 x = ${jyo(ans.text)}');
    default:
      final (a2, b2, m, n) = pick(r, _hypTan);
      return gInt(r, '직선 y = ${_cv(m, 'x')} + n이 쌍곡선 ${hypT(a2, b2)}에 접할 때, 양수 n의 값은?', n, [],
          'n² = a²m² − b² = $a2 × ${m * m} − $b2 = ${jira('${n * n}')} n = ${jyo('$n')} 타원과 달리 b²을 빼요.');
  }
}

ElemProblem _t4Deep(Random r, int i) {
  switch (i % 6) {
    case 0:
      final p = _p(r);
      final a = pick(r, const [-3, -2, -1, 1, 2]);
      final bs = [for (var b = -9; b <= 9; b++) if (b * b > 4 * p * a) b];
      final b = pick(r, bs);
      final prod = r.nextBool() || b == 0;
      final ans = prod ? Fr(p, a) : Fr(b, a);
      return gFr(r, '점 ${pT(a, b)}에서 포물선 ${paraT(p)}에 그은 두 접선의 기울기를 각각 m₁, m₂라 할 때, ${prod ? 'm₁m₂' : 'm₁ + m₂'}의 값은?', ans,
          [-ans, ans * fi(2), Fr(a, p), Fr(b, p), ans + fi(1), ans - fi(1)],
          '접선을 y = mx + {$p/m}이라 하고 점을 넣으면 ${numText(b)} = ${numText(a)}m + {$p/m}, 곧 ${polyT([(a, 'm²'), (-b, 'm'), (p, '')])} = 0이에요. '
          '두 근이 m₁, m₂라 근과 계수의 관계로 ${prod ? 'm₁m₂' : 'm₁ + m₂'} = ${jyo(ans.text)}');
    case 1:
      final (a2, b2, x1, y1) = pick(r, _ellPts);
      final ans = Fr(a2 * b2, 2 * x1 * y1);
      final (g, _) = ellSk(sqrt(a2), sqrt(b2));
      dotPt(g, 'P', x1.toDouble(), y1.toDouble());
      final fig = g.build();
      final (gs, box) = ellSk(sqrt(a2), sqrt(b2));
      dotPt(gs, 'P', x1.toDouble(), y1.toDouble());
      final wide = (min(box.$1, -0.5), max(box.$2, a2 / x1 + 0.5), min(box.$3, -0.5), max(box.$4, b2 / y1 + 0.5));
      lineIn(gs, wide, x1 / a2, y1 / b2, 1, dashed: false);
      return gFr(r, '그림과 같이 타원 ${ellT(a2, b2)} 위의 점 P${pT(x1, y1)}에서의 접선과 x축, y축으로 둘러싸인 삼각형의 넓이는?', ans,
          [ans * fi(2), Fr(a2 * b2, x1 * y1 * 4), Fr(a2 + b2, 2), ans + fi(1), Fr(x1 * y1, 2)],
          '접선 {${x1}x/$a2} + {${y1}y/$b2} = 1의 x절편은 ${Fr(a2, x1).text}, y절편은 ${jyo(Fr(b2, y1).text)} 넓이는 {1/2} × ${Fr(a2, x1).text} × ${Fr(b2, y1).text} = ${jyo(ans.text)}',
          figure: fig, solution: gs.build(), positive: true);
    case 2:
      final p = _p(r), k = pick(r, const [1, 2, 3, 4]);
      final ans = Fr(p, k);
      return gFr(r, '직선 y = mx + ${jga(k)} 포물선 ${paraT(p)}에 접할 때, 상수 m의 값은?', ans, [Fr(k, p), -ans, ans * fi(2), Fr(4 * p, k), ans + fi(1)],
          '기울기 m인 접선의 y절편은 {p/m}이라 {$p/m} = $k, m = ${jyo(ans.text)} 판별식으로 풀면 m²x² + (${2 * k}m − ${4 * p})x + ${k * k} = 0에서 D = 0을 풀어도 같아요.');
    case 3:
      final p = _p(r), t = sgnRnd(r, 1, 6);
      return gInt(r, '포물선 ${paraT(p)}의 준선 위의 점 (−$p, ${numText(t)})에서 포물선에 그은 두 접선의 기울기를 각각 m₁, m₂라 할 때, m₁m₂의 값은?', -1,
          [1, -p, -2, 0, p],
          '접선 y = mx + {$p/m}이 점을 지나면 ${numText(t)} = −${p}m + {$p/m}, 곧 ${polyT([(p, 'm²'), (t, 'm'), (-p, '')])} = 0이에요. '
          '근과 계수의 관계로 두 근의 곱은 −1, 두 접선은 서로 수직이에요. 준선 위의 점이면 언제나 그래요.');
    case 4:
      final (p, _, x1, y1) = _paraPt(r);
      final (g, _) = paraSk(p, reach: x1.toDouble());
      dotPt(g, 'F', p.toDouble(), 0);
      dotPt(g, 'P', x1.toDouble(), y1.toDouble());
      dotPt(g, 'T', -x1.toDouble(), 0);
      g.seg('P', 'T');
      final fig = g.build();
      return gInt(r, '그림과 같이 포물선 ${paraT(p)} 위의 점 P${pT(x1, y1)}에서의 접선이 x축과 만나는 점을 T라 할 때, 선분 FT의 길이는? (단, F는 포물선의 초점이다.)',
          x1 + p, [],
          '접선 ${numText(y1)}y = ${2 * p}(x + $x1)에서 T(−$x1, 0)이라 FT = $p + $x1 = ${jyo('${x1 + p}')} '
          '정의로 PF = $x1 + ${jwa(p)} 같아서 삼각형 PFT는 이등변삼각형이에요.',
          figure: fig);
    default:
      final (a2, b2, x1, y1) = pick(r, _hypPts);
      final ans = Fr(a2 * b2, 2 * x1 * y1);
      return gFr(r, '쌍곡선 ${hypT(a2, b2)} 위의 점 ${pT(x1, y1)}에서의 접선과 x축, y축으로 둘러싸인 삼각형의 넓이는?', ans,
          [ans * fi(2), Fr(a2 * b2, x1 * y1 * 4), Fr(a2 + b2, 2), ans + fi(1), Fr(x1 * y1, 2)],
          '접선 {${x1}x/$a2} − {${y1}y/$b2} = 1의 x절편은 ${Fr(a2, x1).text}, y절편은 ${jyo((-Fr(b2, y1)).text)} '
          '넓이는 {1/2} × ${Fr(a2, x1).text} × ${Fr(b2, y1).text} = ${jyo(ans.text)}',
          positive: true);
  }
}

final ElemTree _h3Conic4 = manuscriptTree(
  id: '고3-이차곡선-04',
  title: '이차곡선과 직선',
  codes: _codesTan,
  summary: '직선과 이차곡선을 연립한 이차방정식의 판별식으로 만나는 점의 개수를 정해요. 곡선 위의 점 (x₁, y₁)에서의 접선은 x²을 x₁x, y²을 y₁y로 바꿔 쓰고, '
      '기울기가 m인 접선은 y = mx + {p/m}(포물선), y = mx ± √{a²m² + b²}(타원), y = mx ± √{a²m² − b²}(쌍곡선)예요.',
  stages: [
    stage('고3-이차곡선-04', 'check', _check, '개념 이해', 25, 'H3-CN-04-K', _t4Check),
    stage('고3-이차곡선-04', 'compute', _c, '곡선 위의 점에서의 접선 · 기울기가 주어진 접선', 45, 'H3-CN-04-C', _t4Calc),
    stage('고3-이차곡선-04', 'compute2', _c, '밖의 점에서 그은 접선 · 접선과 넓이 · 준선의 성질', 60, 'H3-CN-04-D', _t4Deep),
  ],
);

// ───────────────────────── 응용 ─────────────────────────

final ElemTree _h3ConicApplied = appliedTree(
  id: '고3-이차곡선-응용',
  title: '이차곡선 응용',
  codes: _codesAll,
  summary: '포물선 · 타원 · 쌍곡선의 초점과 정의, 접선을 거꾸로 쓰거나 두 단계로 이어 써요. 먼저 곡선의 a, b, c(또는 p)를 정하고, '
      '거리는 정의(준선까지 거리 · 거리의 합 · 거리의 차)로 바꿔 계산해요.',
  remember: '포물선: 초점 (p, 0) · 준선 x = −p · 초점까지 거리 = 준선까지 거리 · 타원: c² = a² − b², 거리의 합 2a · '
      '쌍곡선: c² = a² + b², 거리의 차 2a, 점근선 y = ±{b/a}x · 접선: y = mx + {p/m}, y = mx ± √{a²m² ± b²}',
  core: '초점이 어디 있는지(큰 분모 쪽인지, 우변의 부호가 무엇인지)부터 정해요. 곡선 위의 점과 초점 사이의 거리는 좌표로 근호를 쓰기보다 정의로 바꾸면 '
      '짧아져요. 접선은 공식과 판별식 어느 쪽으로 풀어도 같은 답이 나와요',
  typePrefix: 'H3-CNX',
  titles: const ['□ 안의 수', '거꾸로 구하기', '여러 개념 섞기', '두 단계 문제', '시간 단축 도전'],
  speedSeconds: 15,
  blank: (r, i) {
    switch (i % 3) {
      case 0:
        final p = _ps(r);
        return gInt(r, '포물선 y² = □x의 초점의 좌표가 (${numText(p)}, 0)일 때, □ 안에 알맞은 수는?', 4 * p, [p, 2 * p, -4 * p, 8 * p],
            '초점이 (p, 0)이면 y² = 4px라 □ = 4 × ${numText(p)} = ${jyo(numText(4 * p))}');
      case 1:
        final (a2, b2, c) = pick(r, _ellPool);
        return gInt(r, '타원 {x²/$a2} + {y²/□} = 1의 두 초점의 좌표가 ($c, 0), (−$c, 0)일 때, □ 안에 알맞은 수는?', b2, [],
            '타원은 c² = a² − b²라 ${c * c} = $a2 − □, □ = ${jyo('$b2')}');
      default:
        final (a2, b2, c) = pick(r, _hypPool);
        return gInt(r, '쌍곡선 {x²/□} − {y²/$b2} = 1의 두 초점의 좌표가 ($c, 0), (−$c, 0)일 때, □ 안에 알맞은 수는?', a2, [],
            '쌍곡선은 c² = a² + b²라 ${c * c} = □ + $b2, □ = ${jyo('$a2')}');
    }
  },
  reverse: (r, i) {
    switch (i % 3) {
      case 0:
        final (a, b, c) = pick(r, _ellInt);
        return gInt(r, '단축의 길이가 ${2 * b}이고 두 초점 사이의 거리가 ${2 * c}인 타원의 장축의 길이는?', 2 * a, [],
            'b = $b, c = ${jira('$c')} a² = b² + c² = ${b * b} + ${c * c} = ${a * a}, a = ${jyo('$a')} 장축의 길이는 ${jyo('${2 * a}')}');
      case 1:
        final (a, b, c) = pick(r, _hypInt);
        return gFr(r, '주축의 길이가 ${2 * a}이고 두 초점 사이의 거리가 ${2 * c}인 쌍곡선 {x²/m} − {y²/n} = 1의 점근선 중 기울기가 양수인 직선의 기울기는?', Fr(b, a),
            [Fr(a, b), Fr(c, a), Fr(b, c), Fr(a, c), Fr(b * b, a * a)],
            'a = $a, c = ${jira('$c')} b² = c² − a² = ${b * b}, b = ${jyo('$b')} 기울기는 {b/a} = ${jyo(Fr(b, a).text)}', positive: true);
      default:
        final p = _p(r), t = rnd(r, 1, 6);
        return gInt(r, '포물선 y² = 4px 위의 점 P의 x좌표가 $t이고, 점 P에서 초점까지의 거리가 ${t + p}일 때, 양수 p의 값은?', p, [],
            '초점까지의 거리는 준선 x = −p까지의 거리 $t + p와 같아요. $t + p = ${jira('${t + p}')} p = ${jyo('$p')}');
    }
  },
  mix: (r, i) {
    if (i % 2 == 0) {
      final (a2, b2, c) = pick(r, _ellPool);
      return gInt(r, '포물선 y² = 4px의 초점이 타원 ${ellT(a2, b2)}의 두 초점 중 x좌표가 양수인 점과 일치할 때, 상수 p의 값은?', c, [],
          '타원의 초점은 c² = $a2 − $b2 = ${c * c}에서 ($c, 0)이에요. 포물선의 초점 (p, 0)과 같으니 p = ${jyo('$c')}');
    }
    final cands = <(int, int, int, int)>[
      for (final (a1, b1, c) in _ellPool)
        for (var a2 = 1; a2 < c * c; a2++) if (c <= 5) (a1, b1, a2, c * c - a2),
    ];
    final (a1, b1, a2, k) = pick(r, cands);
    return gInt(r, '쌍곡선 {x²/$a2} − {y²/k} = 1의 두 초점이 타원 ${ellT(a1, b1)}의 두 초점과 같을 때, 상수 k의 값은?', k, [],
        '타원의 c² = $a1 − $b1 = ${jira('${a1 - b1}')} 쌍곡선은 $a2 + k = ${a1 - b1}, k = ${jyo('$k')}');
  },
  twoStep: (r, i) {
    switch (i % 3) {
      case 0:
        final pool = [for (final e in _ellA) if (e.$1 % 3 == 0 && 3 * e.$3 >= e.$1) e];
        final (a, b2, c) = pick(r, pool);
        final ans = 8 * a * a ~/ 9;
        return gInt(r, "타원 ${ellT(a * a, b2)} 위의 점 P와 두 초점 F, F'에 대하여 PF : PF' = 1 : 2일 때, PF × PF'의 값은?", ans, [],
            "정의로 PF + PF' = 2a = ${jyo('${2 * a}')} 1 : 2로 나누면 PF = ${2 * a ~/ 3}, PF' = ${jira('${4 * a ~/ 3}')} 곱은 ${jyo('$ans')}");
      case 1:
        final p = _p(r), t = pick(r, const [1, 2]);
        final x1 = p * t * t, y1 = 2 * p * t;
        return gFr(r, '포물선 ${paraT(p)} 위의 제1사분면의 점 P에서 초점까지의 거리가 ${x1 + p}일 때, 점 P에서의 접선의 기울기는?', Fr(1, t),
            [fi(t), Fr(1, 2 * t), Fr(2, t), Fr(p, t), fi(2 * t)],
            '정의로 P의 x좌표는 ${x1 + p} − $p = $x1, y좌표는 ${jyo('$y1')} 접선 ${y1}y = ${2 * p}(x + $x1)의 기울기는 {${2 * p}/$y1} = ${jyo(Fr(1, t).text)}',
            positive: true);
      default:
        final (a, b2, c) = pick(r, _hypA);
        final ans = Fr(2 * b2, a);
        return gFr(r, '쌍곡선 ${hypT(a * a, b2)}의 한 초점을 지나고 x축에 수직인 직선이 쌍곡선과 만나는 두 점 사이의 거리는?', ans,
            [Fr(b2, a), Fr(2 * a, 1), Fr(2 * b2, c), ans * fi(2), Fr(4 * b2, a)],
            'x = ${jyo('$c')} 쌍곡선에 넣으면 ${Fr(c * c, a * a).text} − 1 = {y²/$b2}에서 y² = ${Fr(b2 * b2, a * a).text}, y = ±${jyo(Fr(b2, a).text)} '
            '두 점 사이의 거리는 2 × ${Fr(b2, a).text} = ${jyo(ans.text)}', positive: true);
    }
  },
  speed: (r, i) {
    switch (i % 3) {
      case 0:
        final (a2, b2, c) = pick(r, _ellPool);
        return gInt(r, '타원 ${ellT(a2, b2)}의 한 초점의 좌표가 (c, 0)일 때, 양수 c의 값은?', c, [], '$a2 − $b2 = ${c * c}, c = ${jyo('$c')}');
      case 1:
        final (a2, b2, c) = pick(r, _hypPool);
        return gInt(r, '쌍곡선 ${hypT(a2, b2)}의 한 초점의 좌표가 (c, 0)일 때, 양수 c의 값은?', c, [], '$a2 + $b2 = ${c * c}, c = ${jyo('$c')}');
      default:
        final p = _p(r);
        return gInt(r, '포물선 ${paraT(p)}의 초점의 x좌표는?', p, [], '4p = ${4 * p}, p = ${jyo('$p')}');
    }
  },
);

/// 고3 「기하」 1단원 「이차곡선」.
final ElemUnit unitH3Conic = ElemUnit(
  id: 'h3-conic',
  grade: 12,
  term: 2,
  title: '이차곡선',
  achievementCodes: _codesAll,
  trees: [_h3Conic1, _h3Conic2, _h3Conic3, _h3Conic4],
  applied: _h3ConicApplied,
);
