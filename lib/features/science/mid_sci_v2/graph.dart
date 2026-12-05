import 'dart:math' show sqrt;

import 'package:flutter/material.dart';
import 'common.dart';

typedef PlotMap = Offset Function(double t, double v);
typedef Layer = void Function(Canvas c, Rect plot, PlotMap m);

Widget at(Offset p, Widget child, {Alignment a = Alignment.center}) => Positioned(
      left: p.dx,
      top: p.dy,
      child: FractionalTranslation(translation: Offset(-(a.x + 1) / 2, -(a.y + 1) / 2), child: child),
    );

Widget tag(String s, Color c, {double size = 18, bool solid = false}) => Container(
      padding: EdgeInsets.symmetric(horizontal: u(9), vertical: u(4)),
      decoration: BoxDecoration(
        color: solid ? c : Colors.white.withValues(alpha: .92),
        borderRadius: BorderRadius.circular(u(10)),
        border: Border.all(color: c, width: 1.6),
      ),
      child: MT(s, size: size, color: solid ? Colors.white : c, weight: FontWeight.w800, height: 1.25, align: TextAlign.center),
    );

class PlotArea extends StatelessWidget {
  const PlotArea({
    super.key,
    required this.tMax,
    required this.vMax,
    this.tStep = 1,
    this.vStep = 1,
    this.grid = false,
    this.tTicks,
    this.vTicks,
    this.layers = const [],
    this.overlays,
    this.vTitle = 'v (m/s)',
    this.tTitle = 't (s)',
  });
  final double tMax, vMax, tStep, vStep;
  final bool grid;
  final List<double>? tTicks, vTicks; // null = 눈금 자동
  final List<Layer> layers;
  final List<Widget> Function(PlotMap m, Rect plot)? overlays;
  final String vTitle, tTitle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (ctx, box) {
      final plot = Rect.fromLTRB(u(54), u(40), box.maxWidth - u(34), box.maxHeight - u(60)); // 아래: 눈금 숫자 + 가로축 제목 두 줄
      Offset m(double t, double v) => Offset(plot.left + t / tMax * plot.width, plot.bottom - v / vMax * plot.height);
      final tt = tTicks ?? [for (var x = 0.0; x <= tMax + 1e-9; x += tStep) x];
      final vt = vTicks ?? [for (var x = 0.0; x <= vMax + 1e-9; x += vStep) x];
      return Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
          child: CustomPaint(painter: _PlotPainter(plot, m, tMax, vMax, tStep, vStep, grid, tt, vt, layers, vTitle, tTitle)),
        ),
        ...?overlays?.call(m, plot),
      ]);
    });
  }
}

class _PlotPainter extends CustomPainter {
  _PlotPainter(this.plot, this.m, this.tMax, this.vMax, this.tStep, this.vStep, this.grid, this.tt, this.vt, this.layers, this.vTitle, this.tTitle);
  final Rect plot;
  final PlotMap m;
  final double tMax, vMax, tStep, vStep;
  final bool grid;
  final List<double> tt, vt;
  final List<Layer> layers;
  final String vTitle, tTitle;

  void _text(Canvas c, String s, Offset p, {double size = 17, Color color = kGrey, Alignment a = Alignment.center, FontWeight w = FontWeight.w700}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: sciText(size: u(size), color: color, weight: w)),
      textDirection: TextDirection.ltr,
    )..layout();
    c.drawPaint(Paint()..color = Colors.transparent);
    tp.paint(c, p - Offset(tp.width * (a.x + 1) / 2, tp.height * (a.y + 1) / 2));
  }

  @override
  void paint(Canvas c, Size size) {
    // 배경 판
    if (grid) {
      final gp = Paint()
        ..color = const Color(0xFFE6DFDA)
        ..strokeWidth = 1.2;
      for (var x = 0.0; x <= tMax + 1e-9; x += tStep) {
        c.drawLine(m(x, 0), m(x, vMax), gp);
      }
      for (var y = 0.0; y <= vMax + 1e-9; y += vStep) {
        c.drawLine(m(0, y), m(tMax, y), gp);
      }
    }
    for (final l in layers) {
      l(c, plot, m);
    }
    // 축
    final ax = Paint()
      ..color = kInk
      ..strokeWidth = u(2.4)
      ..strokeCap = StrokeCap.round;
    final xEnd = Offset(plot.right + u(14), plot.bottom), yEnd = Offset(plot.left, plot.top - u(14));
    c.drawLine(Offset(plot.left, plot.bottom), xEnd, ax);
    c.drawLine(Offset(plot.left, plot.bottom), yEnd, ax);
    final ah = u(8);
    c.drawLine(xEnd, xEnd + Offset(-ah, -ah * .6), ax);
    c.drawLine(xEnd, xEnd + Offset(-ah, ah * .6), ax);
    c.drawLine(yEnd, yEnd + Offset(-ah * .6, ah), ax);
    c.drawLine(yEnd, yEnd + Offset(ah * .6, ah), ax);
    final tk = Paint()
      ..color = kInk
      ..strokeWidth = u(2);
    for (final x in tt) {
      c.drawLine(m(x, 0), m(x, 0) + Offset(0, u(6)), tk);
      if (x == 0) continue;
      _text(c, _fmt(x), m(x, 0) + Offset(0, u(9)), a: Alignment.topCenter, size: 16);
    }
    for (final y in vt) {
      c.drawLine(m(0, y), m(0, y) + Offset(-u(6), 0), tk);
      if (y == 0) continue;
      _text(c, _fmt(y), m(0, y) + Offset(-u(10), 0), a: Alignment.centerRight, size: 16);
    }
    _text(c, '0', m(0, 0) + Offset(-u(10), u(8)), a: Alignment.topRight, size: 16);
    _text(c, vTitle, Offset(plot.left + u(10), plot.top - u(30)), a: Alignment.centerLeft, size: 17, color: kInk, w: FontWeight.w800);
    _text(c, tTitle, Offset(plot.right + u(14), plot.bottom + u(46)), a: Alignment.centerRight, size: 17, color: kInk, w: FontWeight.w800);
  }

  String _fmt(double x) => x == x.roundToDouble() ? x.toInt().toString() : x.toString();

  @override
  bool shouldRepaint(covariant CustomPainter old) => true;
}

// ───────────────────────── 그래프 레이어 도우미 ─────────────────────────
Layer fillPoly(List<(double, double)> pts, Color fill, {Color? stroke, double sw = 2.4}) => (c, p, m) {
      final path = Path()..moveTo(m(pts[0].$1, pts[0].$2).dx, m(pts[0].$1, pts[0].$2).dy);
      for (final q in pts.skip(1)) {
        final o = m(q.$1, q.$2);
        path.lineTo(o.dx, o.dy);
      }
      path.close();
      c.drawPath(path, Paint()..color = fill);
      if (stroke != null) {
        c.drawPath(
            path,
            Paint()
              ..color = stroke
              ..style = PaintingStyle.stroke
              ..strokeWidth = u(sw)
              ..strokeJoin = StrokeJoin.round);
      }
    };

/// 단조 3차 에르미트(Fritsch–Carlson) 기울기: 점을 그대로 지나고, 점 사이에서 넘치거나(오버슈트) 거꾸로 꺾이지 않는다.
/// 이웃 두 구간의 기울기 부호가 다르면(봉우리 · 골) 그 점의 기울기는 0, 평평한 구간은 평평하게 남는다.
List<double> monotoneSlopes(List<(double, double)> pts) {
  final n = pts.length;
  if (n < 2) return List.filled(n, 0);
  final d = [for (var i = 0; i < n - 1; i++) (pts[i + 1].$2 - pts[i].$2) / (pts[i + 1].$1 - pts[i].$1)];
  final m = List<double>.filled(n, 0);
  m[0] = d.first;
  m[n - 1] = d.last;
  for (var i = 1; i < n - 1; i++) {
    m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2;
  }
  for (var i = 0; i < n - 1; i++) {
    if (d[i] == 0) {
      m[i] = 0;
      m[i + 1] = 0;
      continue;
    }
    final a = m[i] / d[i], b = m[i + 1] / d[i];
    final r = a * a + b * b;
    if (r > 9) {
      final t = 3 / sqrt(r);
      m[i] = t * a * d[i];
      m[i + 1] = t * b * d[i];
    }
  }
  return m;
}

/// [pts] 를 지나는 경로. [smooth] 면 점 사이를 3차 베지어(단조 에르미트)로 잇는다(좌표 변환 [m] 은 1차라 조절점도 그대로 옮겨진다).
Path plotPath(List<(double, double)> pts, PlotMap m, {bool smooth = false}) {
  final path = Path();
  if (pts.isEmpty) return path;
  final o0 = m(pts[0].$1, pts[0].$2);
  path.moveTo(o0.dx, o0.dy);
  final sl = smooth && pts.length > 2 ? monotoneSlopes(pts) : null;
  for (var i = 1; i < pts.length; i++) {
    final o = m(pts[i].$1, pts[i].$2);
    if (sl == null) {
      path.lineTo(o.dx, o.dy);
      continue;
    }
    final (x0, y0) = pts[i - 1];
    final (x1, y1) = pts[i];
    final h = (x1 - x0) / 3;
    final c1 = m(x0 + h, y0 + sl[i - 1] * h), c2 = m(x1 - h, y1 - sl[i] * h);
    path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, o.dx, o.dy);
  }
  return path;
}

Layer strokeLine(List<(double, double)> pts, Color color, {double w = 3.4, bool dashed = false, bool smooth = false}) => (c, p, m) {
      final path = plotPath(pts, m, smooth: smooth);
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = u(w)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      if (!dashed) {
        c.drawPath(path, paint);
      } else {
        for (final mt in path.computeMetrics()) {
          var d = 0.0;
          while (d < mt.length) {
            c.drawPath(mt.extractPath(d, d + u(9)), paint);
            d += u(16);
          }
        }
      }
    };

Layer dotsLayer(List<(double, double)> pts, Color color, {double r = 6}) => (c, p, m) {
      for (final q in pts) {
        c.drawCircle(m(q.$1, q.$2), u(r + 2), Paint()..color = Colors.white);
        c.drawCircle(m(q.$1, q.$2), u(r), Paint()..color = color);
      }
    };

/// 치수선(양쪽 화살표 + 끝막대)
Layer dimLine((double, double) a, (double, double) b, Color color, {double w = 2.6}) => (c, p, m) {
      final o1 = m(a.$1, a.$2), o2 = m(b.$1, b.$2);
      final paint = Paint()
        ..color = color
        ..strokeWidth = u(w)
        ..strokeCap = StrokeCap.round;
      c.drawLine(o1, o2, paint);
      final d = (o2 - o1);
      final n = d / d.distance;
      final perp = Offset(-n.dy, n.dx);
      final k = u(8);
      for (final (o, sgn) in [(o1, 1.0), (o2, -1.0)]) {
        c.drawLine(o, o + n * (k * sgn) + perp * (k * .55), paint);
        c.drawLine(o, o + n * (k * sgn) - perp * (k * .55), paint);
        c.drawLine(o + perp * (k * .9), o - perp * (k * .9), paint);
      }
    };

/// 점선 보조선 (해설 그림에서만 사용)
Layer dashedSeg((double, double) a, (double, double) b, Color color, {double w = 2.2}) => strokeLine([a, b], color, w: w, dashed: true);
