/// 좌표평면 그림([ElemPlaneFigure]) 위에 고1 함수 곡선(유리함수 · 무리함수 · 누운 포물선), 고2 지수함수 · 로그함수 · 삼각함수와
/// 고2 극한 · 연속 그래프의 선분(끝점의 속이 찬 점 · 속이 빈 점)을 그린다.
///
/// 곡선은 눈금 범위(−r ~ r) 안만 그리고, 점근선(점선)과 무리함수 시작점은
/// [ElemPlaneCurve] 에서 켰을 때만 그린다(문제 그림이 풀이 단서를 미리 보여 주지 않게).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const List<Color> _pens = [Color(0xFF3F7CC4), Color(0xFFE28A1A), Color(0xFF3E8A5A)];
const Color _asymptote = Color(0xFF8A7B66);
const Color _start = Color(0xFFD84343);

/// [p] 는 좌표 → 화면 위치, [r] 은 눈금 범위, [shift] 는 먼저 그린 직선 · 포물선 수(색이 겹치지 않게).
void paintElemPlaneCurves(Canvas canvas, List<ElemPlaneCurve> cs, Offset Function(num x, num y) p, int r, {int shift = 0}) {
  final lim = r + 0.3;
  for (var i = 0; i < cs.length; i++) {
    final c = cs[i];
    final pen = Paint()
      ..color = _pens[(i + shift) % _pens.length]
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path();
    var on = false;
    void add(double x, double y) {
      if (x.abs() > lim || y.abs() > lim) {
        on = false;
        return;
      }
      final o = p(x, y);
      if (on) {
        path.lineTo(o.dx, o.dy);
      } else {
        path.moveTo(o.dx, o.dy);
        on = true;
      }
    }

    switch (c.kind) {
      case ElemPlaneCurveKind.rational:
        if (c.asymptotes) _dashAsymptotes(canvas, c, p, r);
        // 점근선 x = p 를 사이에 두고 두 가지를 따로 그린다.
        const n = 360;
        for (final side in const [-1, 1]) {
          on = false;
          final from = side < 0 ? -lim.toDouble() : c.p + 1e-3;
          final to = side < 0 ? c.p - 1e-3 : lim.toDouble();
          if (from >= to) continue;
          for (var j = 0; j <= n; j++) {
            // 점근선 가까이에서 촘촘하게(제곱 간격).
            final t = j / n;
            final x = side < 0 ? to - (to - from) * t * t : from + (to - from) * t * t;
            add(x, c.k / (x - c.p) + c.q);
          }
        }
      case ElemPlaneCurveKind.root:
        // u = √(k(x − p)) 를 고르게 잡아 시작점 근처도 매끄럽게 그린다.
        if (c.k == 0) break;
        const n = 240;
        final uMax = math.sqrt(c.k.abs() * (2 * lim + c.p.abs()));
        for (var j = 0; j <= n; j++) {
          final u = uMax * j / n;
          add(c.p + u * u / c.k, c.sign * u + c.q);
        }
        if (c.startDot && c.p.abs() <= r && c.q.abs() <= r) {
          canvas.drawCircle(p(c.p, c.q), 5.5, Paint()..color = _start);
        }
      case ElemPlaneCurveKind.sideways:
        const n = 240;
        for (var j = 0; j <= n; j++) {
          final y = -lim + 2 * lim * j / n;
          add(c.k * (y - c.q) * (y - c.q) + c.p, y);
        }
      case ElemPlaneCurveKind.segment:
        // 선분과 두 끝 점(속이 찬 점 = 함숫값, 속이 빈 점 = 빠진 점). 빈 점은 선 위에 덮어 그린다.
        if (c.p != c.x2 || c.q != c.y2) {
          canvas.drawLine(p(c.p, c.q), p(c.x2, c.y2), pen..strokeCap = StrokeCap.round);
        }
        _segmentDot(canvas, p(c.p, c.q), c.startMark, pen.color);
        _segmentDot(canvas, p(c.x2, c.y2), c.endMark, pen.color);
        continue;
      case ElemPlaneCurveKind.exp:
        // 지수함수 y = k^{x − p} + q: 점근선 y = q(켤 때만 점선).
        if (c.k <= 0 || c.k == 1) break;
        if (c.asymptotes && c.q.abs() <= r) _dashLine(canvas, p, r, y: c.q);
        const n = 360;
        for (var j = 0; j <= n; j++) {
          final x = -lim + 2 * lim * j / n;
          add(x, math.pow(c.k, x - c.p) + c.q);
        }
      case ElemPlaneCurveKind.log:
        // 로그함수 y = log_{k}(x − p) + q: 점근선 x = p(켤 때만 점선). 점근선 가까이는 촘촘하게(제곱 간격).
        if (c.k <= 0 || c.k == 1) break;
        if (c.asymptotes && c.p.abs() <= r) _dashLine(canvas, p, r, x: c.p);
        const n = 360;
        final from = c.p + 1e-4, to = lim.toDouble();
        if (from >= to) break;
        for (var j = 0; j <= n; j++) {
          final t = j / n;
          final x = from + (to - from) * t * t;
          add(x, math.log(x - c.p) / math.log(c.k) + c.q);
        }
      case ElemPlaneCurveKind.trig:
        // 삼각함수 y = a·f(bθ + c) + d, θ = x·π/2. tan 은 점근선(cos = 0)에서 끊어 그린다.
        const n = 720;
        double? prev;
        for (var j = 0; j <= n; j++) {
          final x = -lim + 2 * lim * j / n;
          final y = c.at(x);
          if (y == null) {
            on = false;
            prev = null;
            continue;
          }
          if (c.startMark == 2 && prev != null && (y - prev).abs() > 2 * lim) on = false;
          add(x, y);
          prev = y;
        }
        if (c.startMark == 2 && c.asymptotes && c.p != 0) {
          // bθ + c = π/2 + kπ 인 θ, 곧 x = (π/2 + kπ − c)·2/(bπ).
          for (var kk = -12; kk <= 12; kk++) {
            final x = (math.pi / 2 + kk * math.pi - c.x2) * 2 / (c.p * math.pi);
            if (x.abs() <= r) _dashLine(canvas, p, r, x: x);
          }
        }
    }
    canvas.drawPath(path, pen);
  }
}

void _segmentDot(Canvas canvas, Offset at, int mark, Color color) {
  if (mark == 0) return;
  if (mark == 1) {
    canvas.drawCircle(at, 5.5, Paint()..color = color);
    return;
  }
  canvas.drawCircle(at, 5.5, Paint()..color = Colors.white);
  canvas.drawCircle(
    at,
    5.5,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2,
  );
}

/// 점근선 하나(x = [x] 세로 또는 y = [y] 가로)를 점선으로.
void _dashLine(Canvas canvas, Offset Function(num x, num y) p, int r, {double? x, double? y}) {
  final dash = Paint()
    ..color = _asymptote
    ..strokeWidth = 2;
  for (var v = -r.toDouble(); v < r; v += 0.5) {
    final w = math.min(v + 0.28, r.toDouble());
    if (x != null) canvas.drawLine(p(x, v), p(x, w), dash);
    if (y != null) canvas.drawLine(p(v, y), p(w, y), dash);
  }
}

void _dashAsymptotes(Canvas canvas, ElemPlaneCurve c, Offset Function(num x, num y) p, int r) {
  final dash = Paint()
    ..color = _asymptote
    ..strokeWidth = 2;
  if (c.p.abs() <= r) {
    for (var y = -r.toDouble(); y < r; y += 0.5) {
      canvas.drawLine(p(c.p, y), p(c.p, math.min(y + 0.28, r.toDouble())), dash);
    }
  }
  if (c.q.abs() <= r) {
    for (var x = -r.toDouble(); x < r; x += 0.5) {
      canvas.drawLine(p(x, c.q), p(math.min(x + 0.28, r.toDouble()), c.q), dash);
    }
  }
}
