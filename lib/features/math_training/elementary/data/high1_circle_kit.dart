/// 고1 「원의 방정식」 단원 공용 도구: 원의 표준형 · 일반형 글, 원을 그린 좌표평면 그림, 원 위의 정수 점.
///
/// 표기 규칙(직선 단원 [high1_line_kit]과 같음)
/// - 기호는 실제 유니코드(² √ ≤ ≥ ≠ − π)를 쓰고 `^`는 쓰지 않는다.
/// - 분수는 학습소 수식 글의 쌓은 분수 `{분자/분모}`로만 쓴다(맨 `/`는 쓰지 않는다). 근호는 `√{…}`.
/// - 분수가 답인 문항은 문제 끝에 「(기약분수로)」를 붙인다.
/// - 문제 · 보기는 `~다.` · `~은?` 꼴, 풀이는 해요체.
/// - 문제 그림에는 문제 글에 주어진 원 · 직선 · 점만 그린다(중심에서 직선에 내린 수선 · 접선 같은 풀이 단서는 넣지 않는다).
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

export 'package:morpheusmath/features/math_training/elementary/data/high1_line_kit.dart';

/// (x − a)² 글: a = 0이면 x², a < 0이면 (x + |a|)².
String sqTerm(int a, [String v = 'x']) => a == 0 ? '$v²' : '(${xm(a, v)})²';

/// 원의 표준형 (x − a)² + (y − b)² = k 글.
String circStd(int a, int b, int k) => '${sqTerm(a)} + ${sqTerm(b, 'y')} = $k';

/// 뒤에 붙는 항: + 3x, − y, 0이면 빈 글.
String plusTerm(int k, String v) => k == 0 ? '' : (k > 0 ? ' + ${coefOf(k, v)}' : ' − ${coefOf(-k, v)}');

/// 원의 일반형 x² + y² + Ax + By + C = 0 글.
/// m에 대한 이차방정식 am² + bm + c = 0 글(m²의 계수가 양수가 되게 부호를 맞춘다).
String mQuad(int a, int b, int c) {
  if (a < 0) return mQuad(-a, -b, -c);
  return '${coefOf(a, 'm')}²${plusTerm(b, 'm')}${tail(c)} = 0';
}

/// (v − a) 묶음 글. a = 0이면 괄호 없이 v.
String parK(int a, [String v = 'k']) => a == 0 ? v : '(${xm(a, v)})';

/// (v − a)(v − b) 인수분해 글. 0인 근이 있으면 그 인수 v를 앞에 쓴다: k(k − 5).
String factK(int a, int b, [String v = 'k']) => b == 0 ? '${parK(b, v)}${parK(a, v)}' : '${parK(a, v)}${parK(b, v)}';

/// (v − a)² 글. a = 0이면 v².
String sqK(int a, [String v = 'k']) => a == 0 ? '$v²' : '(${xm(a, v)})²';

/// ax + by + c = 0 글을 x의 계수(없으면 y의 계수)가 양수인 꼴로.
String gen3n(int a, int b, int c) => (a < 0 || (a == 0 && b < 0)) ? gen3(-a, -b, -c) : gen3(a, b, c);

/// 기울기 m인 직선 y = mx + v를 일반형으로: m > 0이면 mx − y + v = 0, m < 0이면 |m|x + y − v = 0.
String mxLine(int m, String v) => m > 0 ? '${coefOf(m, 'x')} − y + $v = 0' : '${coefOf(-m, 'x')} + y − $v = 0';

String circGen(int a, int b, int c) => 'x² + y²${plusTerm(a, 'x')}${plusTerm(b, 'y')}${tail(c)} = 0';

/// 중심 (a, b), 반지름의 제곱 k인 원의 일반형 계수 (A, B, C).
(int, int, int) genOf(int a, int b, int k) => (-2 * a, -2 * b, a * a + b * b - k);

/// 직선 ax + by + c = 0의 왼쪽 글(= 0 없이).
String lhs3(int a, int b, int c) => gen3(a, b, c).replaceAll(' = 0', '');

/// 길이 제곱이 [len2]인 정수 벡터들(부호 · 순서 섞음). 없으면 빈 목록.
List<(int, int)> vecsOfLen2(int len2) {
  final out = <(int, int)>[];
  final m = sqrt(len2).floor();
  for (var x = -m; x <= m; x++) {
    for (var y = -m; y <= m; y++) {
      if (x * x + y * y == len2) out.add((x, y));
    }
  }
  return out;
}

/// 정수 점이 넉넉히 있는 반지름의 제곱.
const List<int> kRich2 = [5, 10, 13, 25];

/// 원 위의 정수 점이 되는 (반지름의 제곱, 벡터) 하나. x · y 성분이 모두 0이 아니다.
(int, int, int) richVec(Random r, {List<int> pool = kRich2}) {
  final k = pick(r, pool);
  final vs = [for (final v in vecsOfLen2(k)) if (v.$1 != 0 && v.$2 != 0) v];
  final (x, y) = pick(r, vs);
  return (k, x, y);
}

/// 원을 그린 좌표평면 그림: 문제 글에 주어진 원 · 직선 · 점만 넣는다.
/// [lines]는 직선 ax + by + c = 0의 (a, b, c)로 받아 y = mx + n 또는 x = k 로 그린다.
ElemPlaneFigure circleFig({
  List<(int, int, int)> circles = const [],
  List<(int, int, int)> lines = const [],
  List<(String, int, int)> points = const [],
  int range = 6,
}) {
  var need = range;
  for (final (a, b, k) in circles) {
    final rr = sqrt(k).ceil();
    need = max(need, max(a.abs(), b.abs()) + rr + 1);
  }
  for (final (_, x, y) in points) {
    need = max(need, max(x.abs(), y.abs()) + 1);
  }
  final ls = <(double, double)>[];
  final vs = <double>[];
  for (final (a, b, c) in lines) {
    if (b == 0) {
      vs.add(-c / a);
    } else {
      ls.add((-a / b, -c / b));
    }
  }
  return ElemPlaneFigure(
    range: min(need, 10),
    points: points,
    lines: ls,
    verticals: vs,
    circles: [for (final (a, b, k) in circles) (a.toDouble(), b.toDouble(), sqrt(k))],
  );
}
