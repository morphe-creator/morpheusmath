/// 왼쪽 칠판: [LeftState] 를 코드로 그린다(곡선 · 점 · 세로/가로선 · 음영). 그림 파일을 쓰지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'math_expr.dart';
import 'math_script_model.dart';
import 'math_text.dart';

/// 그릴 때 쓰는 보이는 범위.
class GraphView {
  const GraphView(this.xMin, this.xMax, this.yMin, this.yMax);
  final double xMin, xMax, yMin, yMax;
}

GraphView resolveGraphView(LeftState s) {
  final x0 = s.xMin ?? -3, x1 = s.xMax ?? 3;
  double? y0 = s.yMin, y1 = s.yMax;
  if (y0 == null || y1 == null) {
    final ctx = s.context;
    var lo = 0.0, hi = 0.0;
    var any = false;
    for (final c in s.curves) {
      for (var i = 0; i <= 120; i++) {
        final v = c.expr.eval(x0 + (x1 - x0) * i / 120, ctx);
        if (v.isFinite && v.abs() < 1e6) {
          lo = math.min(lo, v);
          hi = math.max(hi, v);
          any = true;
        }
      }
    }
    for (final p in s.points) {
      lo = math.min(lo, p.y);
      hi = math.max(hi, p.y);
      any = true;
    }
    if (!any) {
      lo = -(x1 - x0) / 2;
      hi = (x1 - x0) / 2;
    }
    final cap = (x1 - x0) * 1.2;
    if (hi - lo > cap) hi = lo + cap;
    final pad = (hi - lo) * 0.14 + 1e-6;
    y0 ??= lo - pad;
    y1 ??= hi + pad;
  }
  return GraphView(x0, x1, y0, y1);
}

/// 곡선 위 조건이 참인 x 구간 목록(경계는 이분법으로 다듬는다).
List<(double, double)> shadeRuns(ShadeSpec sh, LeftState s, GraphView v) {
  if (sh.cond == null) {
    return [(math.max(sh.lo!, v.xMin), math.min(sh.hi!, v.xMax))];
  }
  final ctx = s.context;
  bool ok(double x) {
    try {
      return sh.cond!.holds(x, ctx);
    } on ExprError {
      return false;
    }
  }

  const n = 360;
  final runs = <(double, double)>[];
  double? start;
  var prevX = v.xMin;
  var prev = ok(prevX);
  if (prev) start = prevX;
  double edge(double a, double b, bool aOk) {
    var lo = a, hi = b;
    for (var i = 0; i < 24; i++) {
      final mid = (lo + hi) / 2;
      if (ok(mid) == aOk) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return (lo + hi) / 2;
  }

  for (var i = 1; i <= n; i++) {
    final x = v.xMin + (v.xMax - v.xMin) * i / n;
    final cur = ok(x);
    if (cur != prev) {
      final e = edge(prevX, x, prev);
      if (cur) {
        start = e;
      } else {
        runs.add((start!, e));
        start = null;
      }
    }
    prev = cur;
    prevX = x;
  }
  if (prev && start != null) runs.add((start, v.xMax));
  return runs;
}

class LeftGraphPainter extends CustomPainter {
  LeftGraphPainter(this.state);
  final LeftState state;

  static const _ink = Color(0xFF37474F);

  Color _c(int? argb, Color fallback) => argb == null ? fallback : Color(argb);

  @override
  void paint(Canvas canvas, Size size) {
    final s = state;
    final v = resolveGraphView(s);
    const padL = 28.0, padR = 16.0, padT = 14.0, padB = 22.0;
    final plot = Rect.fromLTRB(padL, padT, size.width - padR, size.height - padB);
    if (plot.width <= 10 || plot.height <= 10) return;
    double px(double x) => plot.left + (x - v.xMin) / (v.xMax - v.xMin) * plot.width;
    double py(double y) => plot.bottom - (y - v.yMin) / (v.yMax - v.yMin) * plot.height;

    canvas.save();
    canvas.clipRect(plot.inflate(2));

    // 음영
    for (final sh in s.shades) {
      final col = _c(sh.color, const Color(0xFFE53935));
      for (final (a, b) in shadeRuns(sh, s, v)) {
        final r = Rect.fromLTRB(px(a), plot.top, px(b), plot.bottom);
        canvas.drawRect(r, Paint()..color = col.withValues(alpha: 0.22));
        if (sh.label != null && r.width > 24) {
          _text(canvas, mathToPlain(sh.label!), Offset(r.left + 4, plot.top + 3), 12, col);
        }
      }
    }

    // 격자 · 눈금
    final grid = Paint()
      ..color = const Color(0x14000000)
      ..strokeWidth = 1;
    final xs = _niceStep(v.xMax - v.xMin), ys = _niceStep(v.yMax - v.yMin);
    for (var t = (v.xMin / xs).ceil() * xs; t <= v.xMax + 1e-9; t += xs) {
      canvas.drawLine(Offset(px(t), plot.top), Offset(px(t), plot.bottom), grid);
    }
    for (var t = (v.yMin / ys).ceil() * ys; t <= v.yMax + 1e-9; t += ys) {
      canvas.drawLine(Offset(plot.left, py(t)), Offset(plot.right, py(t)), grid);
    }
    canvas.restore();

    // 축
    final axis = Paint()
      ..color = _ink
      ..strokeWidth = 1.4;
    final ay = (v.yMin <= 0 && v.yMax >= 0) ? py(0) : plot.bottom;
    final ax = (v.xMin <= 0 && v.xMax >= 0) ? px(0) : plot.left;
    canvas.drawLine(Offset(plot.left, ay), Offset(plot.right, ay), axis);
    canvas.drawLine(Offset(ax, plot.bottom), Offset(ax, plot.top), axis);
    _arrow(canvas, Offset(plot.right, ay), const Offset(1, 0), axis);
    _arrow(canvas, Offset(ax, plot.top), const Offset(0, -1), axis);
    for (var t = (v.xMin / xs).ceil() * xs; t <= v.xMax + 1e-9; t += xs) {
      if (t.abs() < 1e-9) continue;
      canvas.drawLine(Offset(px(t), ay - 3), Offset(px(t), ay + 3), axis);
      _text(canvas, _fmt(t), Offset(px(t), ay + 4), 10, _ink, center: true);
    }
    for (var t = (v.yMin / ys).ceil() * ys; t <= v.yMax + 1e-9; t += ys) {
      if (t.abs() < 1e-9) continue;
      canvas.drawLine(Offset(ax - 3, py(t)), Offset(ax + 3, py(t)), axis);
      _text(canvas, _fmt(t), Offset(ax - 5, py(t) - 6), 10, _ink, right: true);
    }
    _text(canvas, 'O', Offset(ax - 5, ay + 2), 10, _ink, right: true);

    canvas.save();
    canvas.clipRect(plot.inflate(2));

    // 세로 · 가로선
    for (final m in s.marks) {
      final col = _c(m.color, const Color(0xFFF57C00));
      final p = Paint()
        ..color = col
        ..strokeWidth = m.dashed ? 1.6 : 3.2
        ..style = PaintingStyle.stroke;
      final a = m.vertical ? Offset(px(m.value), plot.top) : Offset(plot.left, py(m.value));
      final b = m.vertical ? Offset(px(m.value), plot.bottom) : Offset(plot.right, py(m.value));
      if (m.dashed) {
        _dashed(canvas, a, b, p);
      } else {
        canvas.drawLine(a, b, p..color = col.withValues(alpha: 0.55));
      }
      if (m.label != null) {
        _text(canvas, mathToPlain(m.label!),
            m.vertical ? a + const Offset(3, 2) : a + const Offset(4, -14), 12, col);
      }
    }

    // 곡선
    final ctx = s.context;
    const palette = [Color(0xFF1E88E5), Color(0xFF43A047), Color(0xFF8E24AA), Color(0xFFFB8C00)];
    for (var ci = 0; ci < s.curves.length; ci++) {
      final c = s.curves[ci];
      final col = _c(c.color, palette[ci % palette.length]);
      final paint = Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = c.bold ? 3.6 : 2.2
        ..strokeJoin = StrokeJoin.round;
      final path = Path();
      var pen = false;
      Offset? last;
      const n = 260;
      for (var i = 0; i <= n; i++) {
        final x = v.xMin + (v.xMax - v.xMin) * i / n;
        double y;
        try {
          y = c.expr.eval(x, ctx);
        } on ExprError {
          y = double.nan;
        }
        if (!y.isFinite || y.abs() > 1e5) {
          pen = false;
          continue;
        }
        final o = Offset(px(x), py(y));
        if (pen) {
          path.lineTo(o.dx, o.dy);
        } else {
          path.moveTo(o.dx, o.dy);
          pen = true;
        }
        last = o;
      }
      if (c.dashed) {
        for (final m in path.computeMetrics()) {
          var d = 0.0;
          while (d < m.length) {
            canvas.drawPath(m.extractPath(d, math.min(d + 7, m.length)), paint);
            d += 12;
          }
        }
      } else {
        canvas.drawPath(path, paint);
      }
      if (c.label != null && last != null) {
        final at = Offset(math.min(last.dx, plot.right - 70), math.max(plot.top, last.dy - 16));
        _text(canvas, mathToPlain(c.label!), at, 12, col);
      }
    }

    // 점
    for (final p in s.points) {
      final col = _c(p.color, const Color(0xFFD81B60));
      final o = Offset(px(p.x), py(p.y));
      canvas.drawCircle(o, 5.5, Paint()..color = Colors.white);
      canvas.drawCircle(o, 4.2, Paint()..color = col);
      if (p.label != null) {
        _text(canvas, mathToPlain(p.label!), o + const Offset(7, -17), 12, col);
      }
    }
    canvas.restore();
  }

  double _niceStep(double span) {
    final raw = span / 6;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in [1.0, 2.0, 5.0, 10.0]) {
      if (raw <= m * mag) return m * mag;
    }
    return 10 * mag;
  }

  String _fmt(double t) {
    if ((t - t.roundToDouble()).abs() < 1e-9) return t.round().toString();
    return t.toStringAsFixed(1);
  }

  void _arrow(Canvas c, Offset tip, Offset dir, Paint p) {
    final n = Offset(-dir.dy, dir.dx);
    final a = tip - dir * 7 + n * 3.5, b = tip - dir * 7 - n * 3.5;
    c.drawLine(tip, a, p);
    c.drawLine(tip, b, p);
  }

  void _dashed(Canvas c, Offset a, Offset b, Paint p) {
    final len = (b - a).distance;
    final dir = (b - a) / len;
    for (var d = 0.0; d < len; d += 10) {
      c.drawLine(a + dir * d, a + dir * math.min(d + 5, len), p);
    }
  }

  void _text(Canvas c, String t, Offset at, double size, Color col,
      {bool center = false, bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: t,
          style: TextStyle(
              fontSize: size, color: col, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    var o = at;
    if (center) o = Offset(at.dx - tp.width / 2, at.dy);
    if (right) o = Offset(at.dx - tp.width, at.dy);
    tp.paint(c, o);
  }

  @override
  bool shouldRepaint(covariant LeftGraphPainter old) => !identical(old.state, state);
}

/// 왼쪽 칠판 위젯: 그래프(있으면) + 그림 번호 자리표시 + 설명줄. 상태가 바뀌면 살짝 바뀌어 보인다.
class LeftGraphPanel extends StatelessWidget {
  const LeftGraphPanel({super.key, required this.state});
  final LeftState state;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD7CCC8)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(identityHashCode(state)),
                  child: _body(),
                ),
              ),
            ),
            if (state.caption != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: MathText(
                  state.caption!,
                  key: const ValueKey('ms-caption'),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF5D4037)),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (state.hasGraph) {
      return Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              key: const ValueKey('ms-graph'),
              painter: LeftGraphPainter(state),
            ),
          ),
          if (state.imageId != null)
            Positioned(
              right: 4,
              top: 2,
              child: Text('그림 ${state.imageId}',
                  style: const TextStyle(fontSize: 11, color: Colors.black45)),
            ),
        ],
      );
    }
    if (state.imageId != null) {
      return Center(
        child: Container(
          key: const ValueKey('ms-image-placeholder'),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('그림 ${state.imageId}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
      );
    }
    return const Center(
      child: Icon(Icons.draw_outlined, size: 36, color: Colors.black26),
    );
  }
}
