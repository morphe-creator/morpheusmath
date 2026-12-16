/// 좌표평면 그림([ElemPlaneFigure]) 위에 이차함수 그래프(포물선)를 그린다(중3).
///
/// 곡선은 눈금 범위(−r ~ r) 안만 그리고, 꼭짓점 · 축(점선) · x절편 · y절편은
/// [ElemParabola] 에 이름표가 있을 때만 그린다. 이름표는 곡선 안쪽을 피해 바깥쪽에 단다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const Color _curve = Color(0xFF3F7CC4);
const Color _curve2 = Color(0xFFE28A1A);
const Color _axisLine = Color(0xFF3E8A5A);
const Color _vertex = Color(0xFFD84343);
const Color _vertexInk = Color(0xFF9A2A1A);
const Color _cross = Color(0xFF6A4FB0);

void _label(Canvas c, String s, Offset at, Color color, {double size = 13, Alignment anchor = Alignment.center}) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w800)),
    textDirection: TextDirection.ltr,
  )..layout();
  final o = Offset(at.dx - tp.width * (anchor.x + 1) / 2, at.dy - tp.height * (anchor.y + 1) / 2);
  final bg = Paint()..color = const Color(0xE6FFFDF8);
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - 2, o.dy, tp.width + 4, tp.height), const Radius.circular(3)), bg);
  tp.paint(c, o);
}

/// [p] 는 좌표 → 화면 위치, [r] 은 눈금 범위, [shift] 는 먼저 그린 직선 수(직선과 색이 겹치지 않게).
void paintElemParabolas(Canvas canvas, List<ElemParabola> ps, Offset Function(num x, num y) p, int r, {int shift = 0}) {
  for (var k = 0; k < ps.length; k++) {
    final f = ps[k];
    final pen = Paint()
      ..color = (k + shift).isEven ? _curve : _curve2
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path();
    var on = false;
    const n = 240;
    for (var i = 0; i <= n; i++) {
      final x = -r + 2 * r * i / n;
      final y = f.at(x);
      if (y.abs() > r + 0.3) {
        on = false;
        continue;
      }
      final o = p(x, y);
      if (on) {
        path.lineTo(o.dx, o.dy);
      } else {
        path.moveTo(o.dx, o.dy);
        on = true;
      }
    }
    canvas.drawPath(path, pen);
    final up = f.a > 0; // 아래로 볼록: 곡선은 꼭짓점 위쪽에 있다.
    if (f.axisLabel != null && f.p.abs() <= r) {
      final dash = Paint()
        ..color = _axisLine
        ..strokeWidth = 2;
      for (var y = -r.toDouble(); y < r; y += 0.5) {
        canvas.drawLine(p(f.p, y), p(f.p, math.min(y + 0.28, r.toDouble())), dash);
      }
      // 축 이름표: 곡선이 열린 쪽 끝(아래로 볼록이면 위쪽 끝).
      _label(canvas, f.axisLabel!, p(f.p + 0.15, up ? r - 0.35 : -r + 0.35), _axisLine, anchor: Alignment.centerLeft);
    }
    if (f.vertexLabel != null) {
      canvas.drawCircle(p(f.p, f.q), 5.5, Paint()..color = _vertex);
      if (f.vertexLabel!.isNotEmpty) {
        _label(canvas, f.vertexLabel!, p(f.p, f.q + (up ? -0.6 : 0.6)), _vertexInk, size: 14);
      }
    }
    final xs = f.xIntercepts;
    if (f.xIntLabels.isNotEmpty) {
      for (var i = 0; i < xs.length && i < f.xIntLabels.length; i++) {
        final x = xs[i];
        if (x.abs() > r) continue;
        canvas.drawCircle(p(x, 0), 5, Paint()..color = _cross);
        if (f.xIntLabels[i].isEmpty) continue;
        // 두 근 사이 아래(위)는 곡선이 지나니 바깥쪽 · 곡선이 없는 쪽에 단다.
        final out = xs.length == 1 ? 0.0 : (x < f.p ? -1.0 : 1.0);
        final dy = f.q < 0 || (f.q == 0 && !up) ? -0.55 : 0.55;
        _label(canvas, f.xIntLabels[i], p(x + out * 0.35, dy), _cross,
            anchor: out < 0 ? Alignment.centerRight : (out > 0 ? Alignment.centerLeft : Alignment.center));
      }
    }
    if (f.yIntLabel != null) {
      final c = f.at(0);
      if (c.abs() <= r) {
        canvas.drawCircle(p(0, c), 5, Paint()..color = _cross);
        if (f.yIntLabel!.isNotEmpty) {
          // 축의 반대쪽(곡선이 덜 지나는 쪽)에 단다.
          final right = f.p < 0;
          _label(canvas, f.yIntLabel!, p(right ? 0.3 : -0.3, c), _cross, anchor: right ? Alignment.centerLeft : Alignment.centerRight);
        }
      }
    }
  }
}
