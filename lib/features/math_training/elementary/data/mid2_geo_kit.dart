/// 중2 도형 단원(사각형의 성질 · 도형의 닮음) 공용 좌표 도구.
///
/// 그림은 실제 좌표로 만든다. 표시한 각 · 길이 · 평행 · 중점이 실제 모양과 맞는지 테스트가 직접 잰다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

typedef GeoPt = (double, double);

const double geoDeg = pi / 180;

double _r3(double v) => (v * 1000).round() / 1000;

GeoPt gAdd(GeoPt p, GeoPt q) => (p.$1 + q.$1, p.$2 + q.$2);
GeoPt gSub(GeoPt p, GeoPt q) => (p.$1 - q.$1, p.$2 - q.$2);
GeoPt gMul(GeoPt p, num k) => (p.$1 * k, p.$2 * k);
GeoPt gLerp(GeoPt p, GeoPt q, num t) => (p.$1 + (q.$1 - p.$1) * t, p.$2 + (q.$2 - p.$2) * t);
GeoPt gMid(GeoPt p, GeoPt q) => gLerp(p, q, 0.5);
GeoPt gPolar(num len, num deg) => (len * cos(deg * geoDeg), len * sin(deg * geoDeg));
double gDist(GeoPt p, GeoPt q) => sqrt(pow(p.$1 - q.$1, 2) + pow(p.$2 - q.$2, 2));

/// 두 직선 p + t·u, q + s·w 의 교점.
GeoPt gMeet(GeoPt p, GeoPt u, GeoPt q, GeoPt w) {
  final det = u.$1 * -w.$2 + u.$2 * w.$1;
  final t = ((q.$1 - p.$1) * -w.$2 + (q.$2 - p.$2) * w.$1) / det;
  return (p.$1 + t * u.$1, p.$2 + t * u.$2);
}

/// 밑변 B(0, 0)–C([base], 0) 위에 ∠B = [b]°, ∠C = [c]° 인 삼각형의 꼭짓점 A.
GeoPt gApex(num b, num c, {num base = 10}) => gMeet((0, 0), gPolar(1, b), (base.toDouble(), 0), gPolar(1, 180 - c));

/// 세 변의 길이로 만든 삼각형의 A (B 원점, C 는 (a, 0)).
GeoPt gApexBySides(num a, num b, num c) {
  final x = (c * c + a * a - b * b) / (2 * a);
  return (x.toDouble(), sqrt(c * c - x * x));
}

/// 글에 나오지 않는 그림 모양 값([lo]~[hi])을 글의 수 [seed] 로 정한다. 같은 글이면 같은 그림이다.
int geoShape(int seed, int lo, int hi) => lo + (seed.abs() * 7) % (hi - lo + 1);

/// 그림 만들기: 점 이름 → 좌표와 표시들(두 글자 · 세 글자 이름으로 적는다).
ElemGeoFigure geoFig(
  Map<String, GeoPt> pts, {
  String poly = '',
  List<String> seg = const [],
  List<String> dash = const [],
  List<(String, int)> tick = const [],
  List<(String, String)> side = const [],
  List<(String, String)> ang = const [],
  List<String> right = const [],
  List<(String, double)> circle = const [],
  List<String> dot = const [],
}) =>
    ElemGeoFigure(
      points: [for (final e in pts.entries) (e.key, _r3(e.value.$1), _r3(e.value.$2))],
      polygon: poly.split('').where((s) => s.isNotEmpty).toList(),
      segments: [for (final s in seg) (s[0], s[1])],
      dashed: [for (final s in dash) (s[0], s[1])],
      ticks: [for (final (s, n) in tick) (s[0], s[1], n)],
      sideLabels: [for (final (s, l) in side) (s[0], s[1], l)],
      angles: [for (final (s, l) in ang) (s[0], s[1], s[2], l)],
      rightAngles: [for (final s in right) (s[0], s[1], s[2])],
      circles: [for (final (n, rad) in circle) (n, _r3(rad))],
      dots: dot,
    );
