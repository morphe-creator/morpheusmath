/// 고2 「미분」 단원 공용 도구: 도함수 기호, 다항식 미분 · 값, 극값이 정수인 삼차 · 사차함수, 접선 글, 도함수 그래프(포물선) 그림.
///
/// 표기 규칙(고2 「함수의 극한과 연속」 [high2_limit_kit]과 같음)
/// - 도함수는 f′(x), 미분계수는 f′(a)로 쓴다(′는 프라임 기호). 극한 기호는 `lim_{h→0}` · `lim_{x→a}`.
/// - 기호는 실제 유니코드(² ³ ⁴ √ ≤ ≥ ≠ − →)를 쓰고 `^`는 쓰지 않는다.
/// - 분수는 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다). 근호는 `√{…}`.
/// - 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체. 「평균변화율」 · 「y값」 · 「다항함수」처럼 교과서 용어만 쓴다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high2_limit_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high2_limit_kit.dart';

/// 프라임 기호.
const String kPrime = '′';

/// f′(a) 글: dAt(2) → f′(2), dAt(−1, 'g') → g′(−1).
String dAt(int a, [String f = 'f']) => '$f$kPrime(${numText(a)})';

/// f(a) 글.
String vAt(int a, [String f = 'f']) => '$f(${numText(a)})';

/// 다항식(내림차순 계수)의 도함수 계수.
List<int> polyD(List<int> c) {
  final n = c.length - 1;
  if (n == 0) return [0];
  return [for (var i = 0; i < n; i++) c[i] * (n - i)];
}

/// 두 다항식의 합(내림차순 계수, 길이를 맞춘다).
List<int> polyAdd(List<int> a, List<int> b) {
  final n = max(a.length, b.length);
  final pa = [for (var i = 0; i < n - a.length; i++) 0, ...a];
  final pb = [for (var i = 0; i < n - b.length; i++) 0, ...b];
  return [for (var i = 0; i < n; i++) pa[i] + pb[i]];
}

/// 극값을 x = p, x = q에서 갖는 삼차함수 2x³ − 3(p + q)x² + 6pqx + k (도함수 6(x − p)(x − q)).
List<int> cubicPQ(int p, int q, [int k = 0]) => [2, -3 * (p + q), 6 * p * q, k];

/// x = 0, p, q에서 도함수가 0인 사차함수 3x⁴ − 4(p + q)x³ + 6pqx² + k (도함수 12x(x − p)(x − q)).
List<int> quarticPQ(int p, int q, [int k = 0]) => [3, -4 * (p + q), 6 * p * q, 0, k];

/// 「f(x) = …」 글.
String fDef(List<int> c, [String f = 'f']) => '$f(x) = ${poly(c)}';

/// 「y = …」 곡선 글.
String yDef(List<int> c) => 'y = ${poly(c)}';

/// 접선의 방정식 y = mx + n 글.
String tanLine(int m, int n) => yLineI(m, n);

/// 도함수 y = f′(x) = s(x − r1)(x − r2)의 그래프 그림(포물선, 이름표 없음).
ElemPlaneFigure derivFigure(int s, int r1, int r2, {int range = 5}) => ElemPlaneFigure(
      range: range,
      parabolas: [ElemParabola(s.toDouble(), (r1 + r2) / 2, -s * (r1 - r2) * (r1 - r2) / 4)],
    );

/// 서로 다른 정수 두 개(작은 것부터).
(int, int) twoDistinct(Random r, int lo, int hi) {
  final v = pickDistinct(r, 2, lo, hi);
  return (v[0], v[1]);
}

/// 곱의 꼴 글 (x + a)(x² + b) 같은 두 괄호식.
String prodText(List<int> u, List<int> v) => '${paren(poly(u))}${paren(poly(v))}';
