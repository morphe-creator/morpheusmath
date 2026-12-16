/// 중3 이차함수 단원(m3-quadfn)과 심화 단원(m3-quadrel)이 함께 쓰는 도구: 함수식 표기, 좌표 표기, 포물선 그림.
///
/// 화면 표기는 `y = 2(x − 3)^{2} + 5` · `y = x^{2} − 4x + 3` · 점 `(3, −5)` 꼴이다(빼기는 −, 계수 1은 쓰지 않는다).
/// 그래프는 [ElemPlaneFigure.parabolas] 로 그린다. 그림의 이름표는 문제의 답을 미리 보여 주지 않는 것만 단다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/mid3_poly_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/mid3_root_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

/// 계수 앞머리: 1 → '', −1 → '−', 분수 n/d → {n/d}.
String lead(int n, [int d = 1]) {
  if (d == 1) return n == 1 ? '' : (n == -1 ? '−' : sgn(n));
  return '${n < 0 ? '−' : ''}{${n.abs()}/$d}';
}

/// a(x − p)^{2} + q (y = 는 붙이지 않는다). a = an/ad.
String vtx(int an, int p, int q, {int ad = 1}) {
  final sq = p == 0 ? 'x^{2}' : '(x ${p > 0 ? '−' : '+'} ${p.abs()})^{2}';
  final tail = q == 0 ? '' : ' ${q < 0 ? '−' : '+'} ${q.abs()}';
  return '${lead(an, ad)}$sq$tail';
}

/// y = a(x − p)^{2} + q.
String yv(int a, int p, int q, {int ad = 1}) => 'y = ${vtx(a, p, q, ad: ad)}';

/// y = ax^{2} + bx + c.
String ys(int a, int b, int c) => 'y = ${quad(a, b, c)}';

/// a(x − m)(x − n) (m < n 순서로, y = 는 붙이지 않는다).
String rootForm(int a, int m, int n) {
  String f(int r) => r == 0 ? 'x' : '(x ${r > 0 ? '−' : '+'} ${r.abs()})';
  final (u, w) = m <= n ? (m, n) : (n, m);
  final both = u == 0 || w == 0 ? (u == 0 ? 'x${f(w)}' : 'x${f(u)}') : '${f(u)}${f(w)}';
  return '${lead(a)}$both';
}

/// 점 (x, y).
String pt(int x, int y) => '(${sgn(x)}, ${sgn(y)})';

/// 0 이 아닌 정수(lo ~ hi 의 절댓값, 부호는 아무거나).
int nz(Random r, int lo, int hi) => (r.nextBool() ? 1 : -1) * (lo + r.nextInt(hi - lo + 1));

/// 그림 눈금 범위: 보여 줄 좌표가 모두 들어가게(5 ~ 8).
int rangeFor(Iterable<num> vs) {
  var m = 4.0;
  for (final v in vs) {
    m = max(m, v.abs().toDouble());
  }
  return min(8, max(5, (m + 1).ceil()));
}

/// 포물선 하나를 그린 좌표평면. 이름표가 null 이면 그 점 · 선을 그리지 않는다.
ElemPlaneFigure parabolaFig(double a, double p, double q,
    {String? vertex, String? axis, List<String> xInts = const [], String? yInt, List<(String, int, int)> points = const [], List<(double, double)> lines = const [], List<num> fit = const []}) {
  final c = a * p * p + q;
  final r = rangeFor([p, q, if (yInt != null) c, for (final (_, x, y) in points) ...[x, y], ...fit]);
  return ElemPlaneFigure(
    range: r,
    points: points,
    lines: lines,
    parabolas: [ElemParabola(a, p, q, vertexLabel: vertex, axisLabel: axis, xIntLabels: xInts, yIntLabel: yInt)],
  );
}

/// 보여 줄 좌표(꼭짓점, 이름표를 단 y절편, 점, [fit])가 모두 눈금 −8 ~ 8 안에 들 때만 그래프를 만든다. 아니면 null(그림 없이 낸다).
ElemPlaneFigure? graphIf(double a, double p, double q,
    {String? vertex, String? axis, List<String> xInts = const [], String? yInt, List<(String, int, int)> points = const [], List<(double, double)> lines = const [], List<num> fit = const []}) {
  final need = <num>[p, q, if (yInt != null) a * p * p + q, for (final (_, x, y) in points) ...[x, y], ...fit];
  if (need.any((v) => v.abs() > 8)) return null;
  return parabolaFig(a, p, q, vertex: vertex, axis: axis, xInts: xInts, yInt: yInt, points: points, lines: lines, fit: fit);
}

/// y = ax^{2} + bx + c 의 그래프(정수 계수, 이름표 없음 기본). 눈금 밖이면 null.
ElemPlaneFigure? graphOfStd(int a, int b, int c, {String? axis, List<(String, int, int)> points = const [], List<num> fit = const []}) {
  final p = -b / (2 * a), q = c - b * b / (4 * a);
  return graphIf(a.toDouble(), p, q, axis: axis, points: points, fit: fit);
}

/// 점 (x, y) 를 좌표 글 그대로 이름표로 다는 점.
(String, int, int) ptMark(int x, int y) => (pt(x, y), x, y);
