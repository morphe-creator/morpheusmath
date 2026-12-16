/// 초6 「원의 둘레와 넓이」(대단원 `g6-circle`, 저장 기준 `초6-원-01`) 심화 사다리 Lv 2~4 문제 생성기.
///
/// 원주율은 기본 단원과 같이 3.14로 쓰고, 문제마다 첫 문장에 「원주율은 3.14이다.」를 밝힌다.
/// 원주 = 지름 × 3.14, 원의 넓이 = 반지름 × 반지름 × 3.14. 답은 자연수 또는 끝자리 0이 없는 유한소수이고 검증식을 함께 낸다.
/// 그림에는 주어진 길이와 '?'만 쓰고 보조선(점선)은 그리지 않는다.
/// - Lv 2 응용: 원주 · 넓이로 반지름 · 지름 역산, 굴러간 거리와 바퀴 수, 정사각형 안의 원, 넓이 · 원주의 차
/// - Lv 3 심화: 반원 · 사분원(부채꼴) · 도넛 모양의 둘레와 넓이, 정사각형과 원, 트랙과 창문 모양
/// - Lv 4 최상위: 겹친 원 · 정사각형 안의 색칠한 부분, 원을 묶은 끈의 길이, 두 바퀴의 회전수 차, 트랙 바깥쪽
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/data/advanced/elem_adv_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/data/advanced/g6_circle_guides.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_upper_kit.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_advanced.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const _pi = '원주율은 3.14이다. ';

/// v × 3.14 (v 는 자연수) → 100배 정수.
int _p(int v) => v * 314;

/// 100배 정수 값을 답으로(정수면 advNum, 아니면 advDec).
ElemAdvancedItem _ans(String prompt, int v100, String Function(String) expl, List<String> Function(String) facts,
    {ElemFigure? figure, int places = 2}) {
  var a = v100, b = places;
  while (b > 0 && a % 10 == 0) {
    a ~/= 10;
    b--;
  }
  final s = dq(a, b);
  return b == 0 ? advNum(prompt, a, expl(s), facts(s), figure: figure) : advDec(prompt, a, b, expl(s), facts(s), figure: figure);
}

String _d(int v100) => dq(v100, 2);

/// 원 그림(반지름 · 지름 이름표).
ElemCircleFigure _circle({String r = '', String d = ''}) => ElemCircleFigure(radiusLabel: r, diameterLabel: d);

/// 정사각형(한 변 [s]) 안에 [n]×[n]개 꼭 맞는 원.
ElemGeoFigure _squareCircles(int s, int n, {String label = ''}) {
  final rr = s / (2 * n);
  return ElemGeoFigure(
    points: [
      ('a', 0, 0), ('b', s.toDouble(), 0), ('c', s.toDouble(), s.toDouble()), ('d', 0, s.toDouble()),
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++) ('o$y$x', rr * (2 * x + 1), rr * (2 * y + 1)),
    ],
    polygon: const ['a', 'b', 'c', 'd'],
    circles: [for (var y = 0; y < n; y++) for (var x = 0; x < n; x++) ('o$y$x', rr)],
    sideLabels: [if (label.isNotEmpty) ('a', 'b', label)],
  );
}

/// 직사각형 안에 한 줄로 꼭 맞는 원 [n]개(반지름 [r]).
ElemGeoFigure _rowCircles(int r, int n, {String label = ''}) => ElemGeoFigure(
      points: [
        ('a', 0, 0), ('b', 2.0 * r * n, 0), ('c', 2.0 * r * n, 2.0 * r), ('d', 0, 2.0 * r),
        for (var x = 0; x < n; x++) ('o$x', r * (2.0 * x + 1), r.toDouble()),
      ],
      polygon: const ['a', 'b', 'c', 'd'],
      circles: [for (var x = 0; x < n; x++) ('o$x', r.toDouble())],
      sideLabels: [if (label.isNotEmpty) ('d', 'a', label)],
    );

/// 중심이 같은 두 원(도넛 모양). 반지름 이름표.
ElemGeoFigure _donut(int big, int small, {String bigLabel = '', String smallLabel = ''}) => ElemGeoFigure(
      points: [('o', 0, 0), ('p', big.toDouble(), 0), ('q', 0, small.toDouble())],
      circles: [('o', big.toDouble()), ('o', small.toDouble())],
      segments: [if (bigLabel.isNotEmpty) ('o', 'p'), if (smallLabel.isNotEmpty) ('o', 'q')],
      sideLabels: [if (bigLabel.isNotEmpty) ('o', 'p', bigLabel), if (smallLabel.isNotEmpty) ('o', 'q', smallLabel)],
      dots: const ['o'],
    );

/// 원 [n]개(2 · 3 · 4)가 맞닿게 놓고 바깥을 끈으로 두른 모양: 원과 곧은 끈 부분.
ElemGeoFigure _band(int n, double r) {
  final centers = switch (n) {
    2 => [(0.0, 0.0), (2 * r, 0.0)],
    3 => [(0.0, 0.0), (2 * r, 0.0), (r, r * sqrt(3))],
    _ => [(0.0, 0.0), (2 * r, 0.0), (2 * r, 2 * r), (0.0, 2 * r)],
  };
  final cx = centers.map((c) => c.$1).reduce((a, b) => a + b) / n, cy = centers.map((c) => c.$2).reduce((a, b) => a + b) / n;
  final pts = <(String, double, double)>[for (var k = 0; k < n; k++) ('o$k', centers[k].$1, centers[k].$2)];
  final segs = <(String, String)>[];
  final m = n == 2 ? 1 : n;
  for (var k = 0; k < m; k++) {
    final (x1, y1) = centers[k];
    final (x2, y2) = centers[(k + 1) % n];
    final dx = x2 - x1, dy = y2 - y1, len = sqrt(dx * dx + dy * dy);
    var nx = dy / len, ny = -dx / len;
    if ((x1 + nx - cx) * nx + (y1 + ny - cy) * ny < 0) {
      nx = -nx;
      ny = -ny;
    }
    pts.add(('s$k', x1 + nx * r, y1 + ny * r));
    pts.add(('t$k', x2 + nx * r, y2 + ny * r));
    segs.add(('s$k', 't$k'));
    if (n == 2) {
      pts.add(('u$k', x1 - nx * r, y1 - ny * r));
      pts.add(('v$k', x2 - nx * r, y2 - ny * r));
      segs.add(('u$k', 'v$k'));
    }
  }
  return ElemGeoFigure(points: pts, segments: segs, circles: [for (var k = 0; k < n; k++) ('o$k', r)]);
}

ElemAdvancedItem g6CircleLv2(Random r, int i) {
  switch (i % 10) {
    case 0:
      final rr = rnd(r, 2, 30);
      return advNum('$_pi원주가 ${_d(_p(2 * rr))}cm인 원의 반지름은 몇 cm인지 구하시오.', rr,
          '지름은 ${_d(_p(2 * rr))} ÷ 3.14 = ${2 * rr}cm이니 반지름은 ${2 * rr} ÷ 2 = ${rr}cm예요.', ['${_d(_p(2 * rr))} ÷ 3.14 ÷ 2 = $rr'],
          figure: _circle(r: '?'));
    case 1:
      final rr = rnd(r, 2, 20);
      return advNum('$_pi넓이가 ${_d(_p(rr * rr))}cm²인 원의 지름은 몇 cm인지 구하시오.', 2 * rr,
          '반지름 × 반지름 = ${_d(_p(rr * rr))} ÷ 3.14 = ${yeyo('${rr * rr}')}. $rr × $rr = ${rr * rr}이니 반지름은 ${rr}cm, 지름은 ${2 * rr}cm예요.',
          ['${_d(_p(rr * rr))} ÷ 3.14 = $rr × $rr', '$rr × 2 = ${2 * rr}'],
          figure: _circle(d: '?'));
    case 2:
      final d = rnd(r, 3, 12) * 5, n = rnd(r, 3, 20);
      return _ans('$_pi지름이 ${d}cm인 바퀴를 $n바퀴 굴렸다. 바퀴가 굴러간 거리는 몇 cm인지 구하시오.', _p(d * n),
          (s) => '한 바퀴에 원주만큼, $d × 3.14 = ${_d(_p(d))}cm 굴러가요. $n바퀴면 ${_d(_p(d))} × $n = ${s}cm예요.',
          (s) => ['$d × 3.14 × $n = $s'],
          figure: _circle(d: '${d}cm'));
    case 3:
      final d = rnd(r, 4, 20) * 5, n = rnd(r, 5, 40);
      return advNum('$_pi지름이 ${d}cm인 굴렁쇠를 굴렸더니 ${_d(_p(d * n))}cm를 굴러갔다. 굴렁쇠는 몇 바퀴 굴렀는지 구하시오.', n,
          '한 바퀴에 $d × 3.14 = ${_d(_p(d))}cm 굴러가요. ${_d(_p(d * n))} ÷ ${_d(_p(d))} = $n바퀴예요.', ['${_d(_p(d * n))} ÷ ($d × 3.14) = $n'],
          figure: _circle(d: '${d}cm'));
    case 4:
      final rr = rnd(r, 2, 20);
      return _ans('$_pi원주가 ${_d(_p(2 * rr))}cm인 원의 넓이는 몇 cm²인지 구하시오.', _p(rr * rr),
          (s) => '지름은 ${_d(_p(2 * rr))} ÷ 3.14 = ${2 * rr}cm, 반지름은 ${rr}cm예요. 넓이는 $rr × $rr × 3.14 = ${s}cm²예요.',
          (s) => ['(${_d(_p(2 * rr))} ÷ 3.14 ÷ 2) × (${_d(_p(2 * rr))} ÷ 3.14 ÷ 2) × 3.14 = $s'],
          figure: _circle());
    case 5:
      final a = rnd(r, 3, 15), b = rnd(r, 3, 15) * 2, c = rnd(r, 6, 30);
      final circ = {'가': _p(2 * a), '나': _p(b), '다': c * 100};
      if (circ.values.toSet().length < 3) return g6CircleLv2(r, i + 10);
      final best = circ.entries.reduce((x, y) => x.value >= y.value ? x : y).key;
      return advChoice(r, '$_pi원 가는 반지름이 ${a}cm, 원 나는 지름이 ${b}cm, 원 다는 원주가 ${c}cm이다. 원주가 가장 긴 원을 고르시오.', best, const ['가', '나', '다'],
          '원주를 구하면 가는 ${_d(circ['가']!)}cm, 나는 ${_d(circ['나']!)}cm, 다는 ${c}cm예요. 가장 긴 원은 ${yeyo(best)}.',
          ['${a * 2} × 3.14 = ${_d(circ['가']!)}', '$b × 3.14 = ${_d(circ['나']!)}']);
    case 6:
      final s = rnd(r, 4, 30);
      return _ans('$_pi한 변이 ${s}cm인 정사각형 안에 꼭 맞게 그린 가장 큰 원의 원주는 몇 cm인지 구하시오.', _p(s),
          (v) => '가장 큰 원의 지름은 정사각형의 한 변과 같은 ${s}cm예요. 원주는 $s × 3.14 = ${v}cm예요.', (v) => ['$s × 3.14 = $v'],
          figure: _squareCircles(s, 1, label: '${s}cm'));
    case 7:
      final rr = rnd(r, 2, 15), k = rnd(r, 2, 6);
      return advNum('$_pi반지름이 ${rr}cm인 원과 반지름을 $k배로 늘인 원이 있다. 늘인 원의 넓이는 처음 원의 넓이의 몇 배인지 구하시오.', k * k,
          '늘인 원의 반지름은 ${rr * k}cm예요. 넓이는 (${rr * k} × ${rr * k} × 3.14) ÷ ($rr × $rr × 3.14) = $k × $k = ${k * k}배예요.',
          ['${rr * k} × ${rr * k} × 3.14 ÷ ($rr × $rr × 3.14) = ${k * k}']);
    case 8:
      final a = rnd(r, 4, 20), b = rnd(r, 2, a - 1);
      return _ans('$_pi반지름이 ${a}cm인 원과 반지름이 ${b}cm인 원의 넓이의 차는 몇 cm²인지 구하시오.', _p(a * a - b * b),
          (s) => '$a × $a × 3.14 − $b × $b × 3.14 = (${a * a} − ${b * b}) × 3.14 = ${s}cm²예요.', (s) => ['$a × $a × 3.14 − $b × $b × 3.14 = $s']);
    default:
      final m = rnd(r, 20, 80), n = rnd(r, 2, 5);
      return _ans('$_pi지름이 ${m}m인 원 모양 호수의 둘레를 따라 $n바퀴 걸었다. 걸은 거리는 모두 몇 m인지 구하시오.', _p(m * n),
          (s) => '호수의 둘레는 $m × 3.14 = ${_d(_p(m))}m예요. $n바퀴면 ${_d(_p(m))} × $n = ${s}m예요.', (s) => ['$m × 3.14 × $n = $s'],
          figure: _circle(d: '${m}m'));
  }
}

ElemAdvancedItem g6CircleLv3(Random r, int i) {
  switch (i % 10) {
    case 0:
      final d = rnd(r, 2, 20) * 2;
      return _ans('$_pi지름이 ${d}cm인 반원의 둘레는 몇 cm인지 구하시오.', _p(d) ~/ 2 + d * 100,
          (s) => '반원의 둘레는 (곡선 부분) + (지름)이에요. $d × 3.14 ÷ 2 + $d = ${_d(_p(d) ~/ 2)} + $d = ${s}cm예요.', (s) => ['$d × 3.14 ÷ 2 + $d = $s']);
    case 1:
      final rr = rnd(r, 2, 20) * 2;
      return _ans('$_pi반지름이 ${rr}cm인 반원의 넓이는 몇 cm²인지 구하시오.', _p(rr * rr) ~/ 2,
          (s) => '원의 넓이의 반이에요. $rr × $rr × 3.14 ÷ 2 = ${s}cm²예요.', (s) => ['$rr × $rr × 3.14 ÷ 2 = $s']);
    case 2:
      final rr = rnd(r, 1, 16) * 2;
      return _ans('$_pi반지름이 ${rr}cm이고 중심각이 90°인 부채꼴(원의 4분의 1)의 둘레는 몇 cm인지 구하시오.', _p(2 * rr) ~/ 4 + 2 * rr * 100,
          (s) => '곡선 부분은 원주의 4분의 1인 ${rr * 2} × 3.14 ÷ 4 = ${_d(_p(2 * rr) ~/ 4)}cm이고, 반지름 두 개를 더해요. ${_d(_p(2 * rr) ~/ 4)} + ${rr * 2} = ${s}cm예요.',
          (s) => ['${rr * 2} × 3.14 ÷ 4 + $rr × 2 = $s']);
    case 3:
      final rr = rnd(r, 1, 16) * 2;
      return _ans('$_pi반지름이 ${rr}cm이고 중심각이 90°인 부채꼴(원의 4분의 1)의 넓이는 몇 cm²인지 구하시오.', _p(rr * rr) ~/ 4,
          (s) => '원의 넓이의 4분의 1이에요. $rr × $rr × 3.14 ÷ 4 = ${s}cm²예요.', (s) => ['$rr × $rr × 3.14 ÷ 4 = $s']);
    case 4:
      final a = rnd(r, 5, 25), b = rnd(r, 2, a - 2);
      return _ans('$_pi그림과 같이 반지름이 ${a}cm인 원과 ${b}cm인 원을 중심이 같게 그렸다. 두 원 사이의 도넛 모양의 넓이는 몇 cm²인지 구하시오.', _p(a * a - b * b),
          (s) => '큰 원의 넓이에서 작은 원의 넓이를 빼요. $a × $a × 3.14 − $b × $b × 3.14 = ${s}cm²예요.', (s) => ['$a × $a × 3.14 − $b × $b × 3.14 = $s'],
          figure: _donut(a, b, bigLabel: '${a}cm', smallLabel: '${b}cm'));
    case 5:
      final a = rnd(r, 5, 25), b = rnd(r, 2, a - 2);
      return _ans('$_pi그림과 같이 반지름이 ${a}cm인 원과 ${b}cm인 원을 중심이 같게 그려 도넛 모양을 만들었다. 도넛 모양의 둘레(안쪽과 바깥쪽 둘레의 합)는 몇 cm인지 구하시오.', _p(2 * a + 2 * b),
          (s) => '바깥 원주 ${a * 2} × 3.14 = ${_d(_p(2 * a))}cm와 안쪽 원주 ${b * 2} × 3.14 = ${_d(_p(2 * b))}cm를 더하면 ${s}cm예요.',
          (s) => ['${a * 2} × 3.14 + ${b * 2} × 3.14 = $s'],
          figure: _donut(a, b, bigLabel: '${a}cm', smallLabel: '${b}cm'));
    case 6:
      final s = rnd(r, 2, 20) * 2;
      final rr = s ~/ 2;
      return _ans('$_pi그림과 같이 한 변이 ${s}cm인 정사각형 안에 꼭 맞는 원을 그렸다. 정사각형에서 원을 뺀 부분의 넓이는 몇 cm²인지 구하시오.', s * s * 100 - _p(rr * rr),
          (v) => '원의 반지름은 ${rr}cm예요. $s × $s − $rr × $rr × 3.14 = ${s * s} − ${_d(_p(rr * rr))} = ${v}cm²예요.', (v) => ['$s × $s − $rr × $rr × 3.14 = $v'],
          figure: _squareCircles(s, 1, label: '${s}cm'));
    case 7:
      final rr = rnd(r, 2, 15);
      return _ans('$_pi반지름이 ${rr}cm인 원 안에 네 꼭짓점이 원 위에 있는 정사각형을 그렸다. 원에서 정사각형을 뺀 부분의 넓이는 몇 cm²인지 구하시오.', _p(rr * rr) - 2 * rr * rr * 100,
          (v) => '정사각형의 대각선은 원의 지름 ${2 * rr}cm이니 넓이는 ${2 * rr} × ${2 * rr} ÷ 2 = ${2 * rr * rr}cm²예요. $rr × $rr × 3.14 − ${2 * rr * rr} = ${v}cm²예요.',
          (v) => ['$rr × $rr × 3.14 − ${2 * rr} × ${2 * rr} ÷ 2 = $v'],
          figure: ElemGeoFigure(
            points: [('o', 0, 0), ('a', rr.toDouble(), 0), ('b', 0, rr.toDouble()), ('c', -rr.toDouble(), 0), ('d', 0, -rr.toDouble())],
            polygon: const ['a', 'b', 'c', 'd'],
            circles: [('o', rr.toDouble())],
            segments: const [('o', 'a')],
            sideLabels: [('o', 'a', '${rr}cm')],
            dots: const ['o'],
          ));
    case 8:
      final w = rnd(r, 2, 10) * 2, h = rnd(r, 3, 15);
      return _ans('$_pi가로 ${w}cm, 세로 ${h}cm인 직사각형의 윗변에 지름이 ${w}cm인 반원을 붙여 창문 모양을 만들었다. 창문 모양의 넓이는 몇 cm²인지 구하시오.', w * h * 100 + _p((w ~/ 2) * (w ~/ 2)) ~/ 2,
          (s) => '직사각형 $w × $h = ${w * h}cm²와 반원 ${w ~/ 2} × ${w ~/ 2} × 3.14 ÷ 2 = ${_d(_p((w ~/ 2) * (w ~/ 2)) ~/ 2)}cm²를 더하면 ${s}cm²예요.',
          (s) => ['$w × $h + ${w ~/ 2} × ${w ~/ 2} × 3.14 ÷ 2 = $s']);
    default:
      final l = rnd(r, 30, 100), d = rnd(r, 20, 60);
      return _ans('$_pi운동장 트랙은 길이가 ${l}m인 곧은 길 두 개의 양 끝에 지름이 ${d}m인 반원을 붙인 모양이다. 이 트랙의 둘레는 몇 m인지 구하시오.', l * 200 + _p(d),
          (s) => '반원 두 개를 합치면 지름 ${d}m인 원 하나예요. $l × 2 + $d × 3.14 = ${l * 2} + ${_d(_p(d))} = ${s}m예요.', (s) => ['$l × 2 + $d × 3.14 = $s']);
  }
}

ElemAdvancedItem g6CircleLv4(Random r, int i) {
  switch (i % 10) {
    case 0:
      final rr = rnd(r, 2, 12);
      return _ans('$_pi그림과 같이 반지름이 ${2 * rr}cm인 큰 원 안에 지름이 큰 원의 반지름과 같은 작은 원 두 개를 큰 원의 지름 위에 맞닿게 그렸다. 큰 원에서 작은 원 두 개를 뺀 부분의 넓이는 몇 cm²인지 구하시오.', _p(2 * rr * rr),
          (s) => '작은 원의 반지름은 ${rr}cm예요. ${2 * rr} × ${2 * rr} × 3.14 − $rr × $rr × 3.14 × 2 = (${4 * rr * rr} − ${2 * rr * rr}) × 3.14 = ${s}cm²예요.',
          (s) => ['${2 * rr} × ${2 * rr} × 3.14 − $rr × $rr × 3.14 × 2 = $s'],
          figure: ElemGeoFigure(
            points: [('o', 0, 0), ('p', 0, 2.0 * rr), ('m', -rr.toDouble(), 0), ('n', rr.toDouble(), 0)],
            circles: [('o', 2.0 * rr), ('m', rr.toDouble()), ('n', rr.toDouble())],
            segments: const [('o', 'p')],
            sideLabels: [('o', 'p', '${2 * rr}cm')],
            dots: const ['o'],
          ));
    case 1:
      final rr = rnd(r, 2, 12);
      return _ans('$_pi그림과 같이 반지름이 ${2 * rr}cm인 큰 원 안에 지름이 큰 원의 반지름과 같은 작은 원 두 개를 큰 원의 지름 위에 맞닿게 그렸다. 큰 원 안에서 작은 원 두 개를 뺀 부분의 둘레(곡선의 길이의 합)는 몇 cm인지 구하시오.', _p(8 * rr),
          (s) => '큰 원주 ${4 * rr} × 3.14와 작은 원주 두 개 ${2 * rr} × 3.14 × 2를 더해요. (${4 * rr} + ${4 * rr}) × 3.14 = ${s}cm예요.',
          (s) => ['${4 * rr} × 3.14 + ${2 * rr} × 3.14 × 2 = $s'],
          figure: ElemGeoFigure(
            points: [('o', 0, 0), ('p', 0, 2.0 * rr), ('m', -rr.toDouble(), 0), ('n', rr.toDouble(), 0)],
            circles: [('o', 2.0 * rr), ('m', rr.toDouble()), ('n', rr.toDouble())],
            segments: const [('o', 'p')],
            sideLabels: [('o', 'p', '${2 * rr}cm')],
            dots: const ['o'],
          ));
    case 2:
      final rr = rnd(r, 1, 8);
      final s = 4 * rr;
      return _ans('$_pi그림과 같이 한 변이 ${s}cm인 정사각형 안에 크기가 같은 원 4개를 꼭 맞게 그렸다. 정사각형에서 원 4개를 뺀 부분의 넓이는 몇 cm²인지 구하시오.', s * s * 100 - _p(4 * rr * rr),
          (v) => '원의 지름은 $s ÷ 2 = ${2 * rr}cm, 반지름은 ${rr}cm예요. $s × $s − $rr × $rr × 3.14 × 4 = ${s * s} − ${_d(_p(4 * rr * rr))} = ${v}cm²예요.',
          (v) => ['$s × $s − $rr × $rr × 3.14 × 4 = $v'],
          figure: _squareCircles(s, 2, label: '${s}cm'));
    case 3:
      while (true) {
        final a = rnd(r, 2, 12) * 5, b = rnd(r, 3, 16) * 5, n = rnd(r, 1, 10);
        if (a >= b || n * a % (b - a) != 0 || n * b % (b - a) != 0) continue;
        final dd = n * a * b ~/ (b - a); // 거리 = dd × 3.14 (cm)
        final front = dd ~/ a, back = dd ~/ b;
        if (front > 200) continue;
        return _ans('$_pi앞바퀴의 지름이 ${a}cm, 뒷바퀴의 지름이 ${b}cm인 수레가 곧은 길을 굴러갔더니 앞바퀴가 뒷바퀴보다 $n바퀴 더 돌았다. 수레가 굴러간 거리는 몇 cm인지 구하시오.', _p(dd),
            (s) => '거리를 $a × 3.14로 나누면 앞바퀴, $b × 3.14로 나누면 뒷바퀴의 회전수예요. 앞바퀴 $front바퀴, 뒷바퀴 $back바퀴일 때 차가 $n이니 거리는 $a × 3.14 × $front = ${s}cm예요.',
            (s) => ['$s ÷ ($a × 3.14) − $s ÷ ($b × 3.14) = $n']);
      }
    case 4:
      final n = pick<int>(r, const [2, 3, 4]), rr = rnd(r, 2, 10);
      final shape = switch (n) { 2 => '두 원을 맞닿게 나란히', 3 => '세 원을 서로 맞닿게', _ => '네 원을 정사각형 모양으로 맞닿게' };
      return _ans('$_pi그림과 같이 반지름이 ${rr}cm인 $shape 놓고 바깥을 끈으로 팽팽하게 한 바퀴 둘렀다. 매듭은 생각하지 않을 때, 끈의 길이는 몇 cm인지 구하시오.', n * 2 * rr * 100 + _p(2 * rr),
          (s) => '곧은 부분은 지름 ${2 * rr}cm가 $n개로 ${n * 2 * rr}cm, 곡선 부분을 모두 합치면 원 하나의 원주 ${2 * rr} × 3.14 = ${_d(_p(2 * rr))}cm예요. 끈은 ${s}cm예요.',
          (s) => ['${2 * rr} × $n + ${2 * rr} × 3.14 = $s'],
          figure: _band(n, rr.toDouble()));
    case 5:
      final big = rnd(r, 2, 14) * 2;
      return _ans('$_pi그림과 같이 반지름이 ${big}cm인 원 안에 꼭 맞는 정사각형을 그리고, 그 정사각형 안에 꼭 맞는 원을 다시 그렸다. 큰 원과 작은 원의 넓이의 차는 몇 cm²인지 구하시오.', _p(big * big) ~/ 2,
          (s) => '정사각형의 넓이는 대각선 × 대각선 ÷ 2 = ${2 * big} × ${2 * big} ÷ 2 = ${2 * big * big}cm²예요. 작은 원의 반지름을 □라 하면 정사각형 넓이는 (□ × 2) × (□ × 2)이니 □ × □ = ${2 * big * big} ÷ 4 = ${yeyo('${big * big ~/ 2}')}. 차는 ($big × $big − ${big * big ~/ 2}) × 3.14 = ${s}cm²예요.',
          (s) => ['($big × $big − ${2 * big} × ${2 * big} ÷ 2 ÷ 4) × 3.14 = $s'],
          figure: ElemGeoFigure(
            points: [('o', 0, 0), ('a', big.toDouble(), 0), ('b', 0, big.toDouble()), ('c', -big.toDouble(), 0), ('d', 0, -big.toDouble())],
            polygon: const ['a', 'b', 'c', 'd'],
            circles: [('o', big.toDouble()), ('o', big / sqrt(2))],
            segments: const [('o', 'a')],
            sideLabels: [('o', 'a', '${big}cm')],
            dots: const ['o'],
          ));
    case 6:
      final d = rnd(r, 4, 16) * 5, n = rnd(r, 10, 60), t = rnd(r, 2, 10);
      return _ans('$_pi지름이 ${d}cm인 바퀴가 1분에 $n바퀴씩 일정하게 돈다. 이 바퀴가 $t분 동안 굴러간 거리는 몇 m인지 구하시오.', _p(d * n * t), places: 4,
          (s) => '1분에 $d × 3.14 × $n = ${_d(_p(d * n))}cm를 가요. $t분이면 ${_d(_p(d * n * t))}cm = ${s}m예요.',
          (s) => ['$d × 3.14 × $n × $t ÷ 100 = $s']);
    case 7:
      final rr = rnd(r, 3, 15), l = rnd(r, 3, 12) * 10;
      return _ans('$_pi반지름이 ${rr}cm인 두 바퀴의 중심 사이의 거리가 ${l}cm가 되게 놓고 두 바퀴에 벨트를 팽팽하게 걸었다. 벨트의 길이는 몇 cm인지 구하시오.', l * 200 + _p(2 * rr),
          (s) => '곧은 부분은 중심 사이의 거리와 같아 $l × 2 = ${l * 2}cm, 곡선 부분은 두 반원을 합친 원 하나의 원주 ${2 * rr} × 3.14 = ${_d(_p(2 * rr))}cm예요. 모두 ${s}cm예요.',
          (s) => ['$l × 2 + ${2 * rr} × 3.14 = $s'],
          figure: ElemGeoFigure(
            points: [('o', 0, 0), ('p', l.toDouble(), 0), ('a', 0, rr.toDouble()), ('b', l.toDouble(), rr.toDouble()), ('c', 0, -rr.toDouble()), ('d', l.toDouble(), -rr.toDouble())],
            circles: [('o', rr.toDouble()), ('p', rr.toDouble())],
            segments: const [('a', 'b'), ('c', 'd')],
            dots: const ['o', 'p'],
          ));
    case 8:
      final rr = rnd(r, 20, 60), w = rnd(r, 1, 9);
      return _ans('$_pi원 모양 트랙에서 안쪽 선의 반지름은 ${rr}m이고, 바깥쪽 선은 안쪽 선보다 반지름이 ${w}m 더 길다. 바깥쪽 선을 따라 한 바퀴 도는 거리는 안쪽 선을 따라 한 바퀴 도는 거리보다 몇 m 더 긴지 구하시오.', _p(2 * w),
          (s) => '(${rr + w} × 2 × 3.14) − ($rr × 2 × 3.14) = $w × 2 × 3.14 = ${s}m예요. 안쪽 반지름과 상관없이 늘어난 반지름만으로 정해져요.',
          (s) => ['${rr + w} × 2 × 3.14 − $rr × 2 × 3.14 = $s'],
          figure: _donut(rr + w, rr, smallLabel: '${rr}m'));
    default:
      final rr = rnd(r, 1, 8), n = rnd(r, 2, 5);
      return _ans('$_pi그림과 같이 직사각형 안에 반지름이 ${rr}cm인 원 $n개를 한 줄로 꼭 맞게 그렸다. 직사각형에서 원 $n개를 뺀 부분의 넓이는 몇 cm²인지 구하시오.', 2 * rr * 2 * rr * n * 100 - _p(rr * rr * n),
          (s) => '직사각형은 가로 ${2 * rr * n}cm, 세로 ${2 * rr}cm예요. ${2 * rr * n} × ${2 * rr} − $rr × $rr × 3.14 × $n = ${s}cm²예요.',
          (s) => ['${2 * rr * n} × ${2 * rr} − $rr × $rr × 3.14 × $n = $s'],
          figure: _rowCircles(rr, n));
  }
}

final ElemAdvancedLadder g6CircleLadder = ElemAdvancedLadder(
  unitId: 'g6-circle',
  treeId: '초6-원-01',
  steps: [
    ElemAdvancedStep(
      level: ElemAdvancedLevel.applied,
      title: '원주 · 원의 넓이 기본 역산',
      summary: '원주와 넓이로 반지름 · 지름을 거꾸로 구하고, 굴러간 거리와 바퀴 수, 넓이의 차를 구해요(원주율 3.14).',
      typeTitles: const ['원주 · 넓이로 길이 찾기', '굴러간 거리 · 바퀴 수', '넓이 · 원주 비교'],
      seconds: 50,
      gen: g6CircleLv2,
      guideSource: g6CircleGuideLv2,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.deep,
      title: '반원 · 부채꼴 · 도넛 모양',
      summary: '반원과 사분원의 둘레는 곡선과 곧은 선을 함께 더하고, 도넛 모양과 정사각형 속 원은 큰 도형에서 작은 도형을 빼서 구해요.',
      typeTitles: const ['반원 · 부채꼴', '도넛 모양', '정사각형과 원 · 트랙'],
      seconds: 80,
      gen: g6CircleLv3,
      guideSource: g6CircleGuideLv3,
    ),
    ElemAdvancedStep(
      level: ElemAdvancedLevel.top,
      title: '색칠한 부분 · 끈과 바퀴',
      summary: '겹친 원과 정사각형 안의 색칠한 부분, 원을 두른 끈과 벨트의 길이, 두 바퀴의 회전수 차, 트랙 바깥쪽 거리를 해결해요.',
      typeTitles: const ['색칠한 부분의 넓이', '끈 · 벨트의 길이', '바퀴의 회전수'],
      seconds: 100,
      gen: g6CircleLv4,
      guideSource: g6CircleGuideLv4,
    ),
  ],
);
