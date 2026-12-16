/// 중3 통계 그림: 산점도([ElemScatterFigure]) · 상자그림([ElemBoxPlotFigure]).
///
/// 다른 그림과 같은 색 · 글자 크기를 쓰고, 값은 그림 좌표로 그대로 옮긴다(눈금과 점이 실제 수와 맞는다).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const Color _ink = Color(0xFF2A241C);
const Color _soft = Color(0xFF8A7B66);
const Color _line = Color(0xFFD4C4A8);
const Color _blue = Color(0xFF3F7CC4);
const Color _fillBlue = Color(0xFFBFD7F2);
const Color _orange = Color(0xFFF0A030);
const Color _fillOrange = Color(0xFFFFE4C2);
const Color _red = Color(0xFFD84343);

/// 통계 그림. 해당하지 않으면 null.
Widget? elemStatFigure(ElemFigure f) => switch (f) {
      ElemScatterFigure() => SizedBox(width: 360, height: 340, child: CustomPaint(painter: _ScatterPainter(f))),
      ElemBoxPlotFigure() => SizedBox(width: 400, height: 70.0 + 96 * math.max(1, f.boxes.length), child: CustomPaint(painter: _BoxPlotPainter(f))),
      _ => null,
    };

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

Paint _fill(Color c) => Paint()..color = c;

void _text(Canvas canvas, String s, Offset center, {double size = 15, Color color = _ink, bool bold = false, bool alignLeft = false}) {
  if (s.isEmpty) return;
  final tp = TextPainter(
    text: TextSpan(text: s, style: TextStyle(fontSize: size, color: color, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, center - Offset(alignLeft ? 0 : tp.width / 2, tp.height / 2));
}

void _dashed(Canvas canvas, Offset a, Offset b, Paint p) {
  final d = b - a;
  final len = d.distance;
  if (len == 0) return;
  final u = d / len;
  for (var t = 0.0; t < len; t += 14) {
    canvas.drawLine(a + u * t, a + u * math.min(t + 8, len), p);
  }
}

/// 음수 눈금 글은 − 로 적는다.
String _n(int v) => v < 0 ? '−${-v}' : '$v';

class _ScatterPainter extends CustomPainter {
  _ScatterPainter(this.f);

  final ElemScatterFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    const left = 58.0, bottom = 50.0, top = 30.0, right = 22.0;
    final w = s.width - left - right, h = s.height - top - bottom;
    final xs = math.max(1, f.xMax - f.xMin), ys = math.max(1, f.yMax - f.yMin);
    Offset at(num x, num y) => Offset(left + w * (x - f.xMin) / xs, top + h * (1 - (y - f.yMin) / ys));
    final xTicks = [for (var v = f.xMin; v <= f.xMax; v += math.max(1, f.xStep)) v];
    final yTicks = [for (var v = f.yMin; v <= f.yMax; v += math.max(1, f.yStep)) v];
    for (final (i, v) in xTicks.indexed) {
      canvas.drawLine(at(v, f.yMin), at(v, f.yMax), _stroke(_line, 1));
      if (xTicks.length <= 11 || i.isEven) _text(canvas, _n(v), at(v, f.yMin) + const Offset(0, 14));
    }
    for (final (i, v) in yTicks.indexed) {
      canvas.drawLine(at(f.xMin, v), at(f.xMax, v), _stroke(_line, 1));
      if (yTicks.length <= 11 || i.isEven) _text(canvas, _n(v), at(f.xMin, v) - const Offset(20, 0));
    }
    canvas.drawLine(at(f.xMin, f.yMin), at(f.xMax, f.yMin), _stroke(_ink, 2.2));
    canvas.drawLine(at(f.xMin, f.yMin), at(f.xMin, f.yMax), _stroke(_ink, 2.2));
    if (f.diagonal) {
      final lo = math.max(f.xMin, f.yMin), hi = math.min(f.xMax, f.yMax);
      if (hi > lo) _dashed(canvas, at(lo, lo), at(hi, hi), _stroke(_red, 2));
    }
    for (final (x, y) in f.points) {
      canvas.drawCircle(at(x, y), 6.5, _fill(_blue));
      canvas.drawCircle(at(x, y), 6.5, _stroke(Colors.white, 1.5));
    }
    _text(canvas, f.xLabel, Offset(left + w / 2, s.height - 14), size: 14, color: _soft, bold: true);
    _text(canvas, f.yLabel, const Offset(6, 12), size: 14, color: _soft, bold: true, alignLeft: true);
  }

  @override
  bool shouldRepaint(covariant _ScatterPainter old) => old.f != f;
}

class _BoxPlotPainter extends CustomPainter {
  _BoxPlotPainter(this.f);

  final ElemBoxPlotFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    final named = f.boxes.any((b) => b.$1.isNotEmpty);
    final left = named ? 74.0 : 26.0;
    const right = 26.0, bottom = 46.0;
    final w = s.width - left - right;
    final span = math.max(1, f.max - f.min);
    double xOf(num v) => left + w * (v - f.min) / span;
    final axisY = s.height - bottom;
    final ticks = [for (var v = f.min; v <= f.max; v += math.max(1, f.step)) v];
    for (final (i, v) in ticks.indexed) {
      canvas.drawLine(Offset(xOf(v), 14), Offset(xOf(v), axisY), _stroke(_line, 1));
      canvas.drawLine(Offset(xOf(v), axisY), Offset(xOf(v), axisY + 6), _stroke(_ink, 1.6));
      if (ticks.length <= 11 || i.isEven) _text(canvas, _n(v), Offset(xOf(v), axisY + 18));
    }
    canvas.drawLine(Offset(left, axisY), Offset(s.width - right, axisY), _stroke(_ink, 2.2));
    if (f.unit.isNotEmpty) _text(canvas, '(${f.unit})', Offset(s.width - right, axisY + 36), size: 13, color: _soft);
    for (final (i, b) in f.boxes.indexed) {
      final (name, mn, q1, md, q3, mx) = b;
      final cy = 52.0 + 96 * i;
      final color = i.isEven ? _blue : _orange;
      final fill = i.isEven ? _fillBlue : _fillOrange;
      const half = 18.0;
      canvas.drawLine(Offset(xOf(mn), cy), Offset(xOf(q1), cy), _stroke(_ink, 2));
      canvas.drawLine(Offset(xOf(q3), cy), Offset(xOf(mx), cy), _stroke(_ink, 2));
      for (final v in [mn, mx]) {
        canvas.drawLine(Offset(xOf(v), cy - 10), Offset(xOf(v), cy + 10), _stroke(_ink, 2));
      }
      final box = Rect.fromLTRB(xOf(q1), cy - half, xOf(q3), cy + half);
      canvas.drawRect(box, _fill(fill));
      canvas.drawRect(box, _stroke(color, 2.4));
      canvas.drawLine(Offset(xOf(md), cy - half), Offset(xOf(md), cy + half), _stroke(_red, 3));
      if (named) _text(canvas, name, Offset(left / 2 - 2, cy), size: 15, bold: true);
      if (f.values) {
        for (final v in [mn, md, mx]) {
          _text(canvas, _n(v), Offset(xOf(v), cy - half - 12), size: 13, color: v == md ? _red : _ink, bold: true);
        }
        for (final v in [q1, q3]) {
          _text(canvas, _n(v), Offset(xOf(v), cy + half + 12), size: 13, color: color, bold: true);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BoxPlotPainter old) => old.f != f;
}
