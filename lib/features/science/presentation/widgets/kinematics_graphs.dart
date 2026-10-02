import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 위치-시간 · 속도-시간 — 같은 시간 축. v(t)=v0+at, x(t)=v0 t + ½ a t².
class KinematicsGraphPair extends StatelessWidget {
  const KinematicsGraphPair({
    super.key,
    required this.acceleration,
    required this.timeS,
    required this.maxTimeS,
    this.initialVelocity = 0,
    this.enlarge = false,
    this.vertical = false,
    this.finished = false,
  });

  final double acceleration;
  final double timeS;
  final double maxTimeS;
  final double initialVelocity;
  final bool enlarge;
  final bool vertical;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    final vt = _GraphCard(
      title: '속도-시간  v-t',
      subtitle: '기울기 = 가속도   넓이 = 이동거리',
      enlarge: enlarge,
      child: KinematicsGraph(
        kind: KinematicsGraphKind.velocity,
        acceleration: acceleration,
        timeS: timeS,
        maxTimeS: maxTimeS,
        initialVelocity: initialVelocity,
        finished: finished,
      ),
    );
    final st = _GraphCard(
      title: '위치-시간  s-t',
      subtitle: '접선 기울기 = 속도',
      enlarge: enlarge,
      child: KinematicsGraph(
        kind: KinematicsGraphKind.position,
        acceleration: acceleration,
        timeS: timeS,
        maxTimeS: maxTimeS,
        initialVelocity: initialVelocity,
        finished: finished,
      ),
    );
    if (vertical) {
      return Column(
        children: [
          Expanded(child: vt),
          const SizedBox(height: 8),
          Expanded(child: st),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: st),
        const SizedBox(width: 6),
        Expanded(child: vt),
      ],
    );
  }
}

class _GraphCard extends StatelessWidget {
  const _GraphCard({
    required this.title,
    required this.subtitle,
    required this.child,
    this.enlarge = false,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool enlarge;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.cream,
                fontSize: enlarge ? 16.0 : 15.0,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.cream.withValues(alpha: 0.7),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

enum KinematicsGraphKind { position, velocity }

class KinematicsGraph extends StatelessWidget {
  const KinematicsGraph({
    super.key,
    required this.kind,
    required this.acceleration,
    required this.timeS,
    required this.maxTimeS,
    this.initialVelocity = 0,
    this.finished = false,
  });

  final KinematicsGraphKind kind;
  final double acceleration;
  final double timeS;
  final double maxTimeS;
  final double initialVelocity;
  final bool finished;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _KinematicsGraphPainter(
        kind: kind,
        acceleration: acceleration,
        timeS: timeS,
        maxTimeS: maxTimeS,
        initialVelocity: initialVelocity,
        finished: finished,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _KinematicsGraphPainter extends CustomPainter {
  _KinematicsGraphPainter({
    required this.kind,
    required this.acceleration,
    required this.timeS,
    required this.maxTimeS,
    required this.initialVelocity,
    required this.finished,
  });

  final KinematicsGraphKind kind;
  final double acceleration;
  final double timeS;
  final double maxTimeS;
  final double initialVelocity;
  final bool finished;

  double _yAt(double t) {
    return kind == KinematicsGraphKind.position
        ? CartKinematics.position(
            acceleration: acceleration,
            timeS: t,
            initialVelocity: initialVelocity,
          )
        : CartKinematics.velocity(
            acceleration: acceleration,
            timeS: t,
            initialVelocity: initialVelocity,
          );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    const padL = 36.0;
    const padB = 22.0;
    const padT = 10.0;
    const padR = 12.0;
    final plot = Rect.fromLTWH(
      padL,
      padT,
      size.width - padL - padR,
      size.height - padT - padB,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    final tMax = maxTimeS <= 0 ? 5.0 : maxTimeS;
    final yAtEnd = _yAt(tMax);
    final yAtStart = _yAt(0);
    final yMaxRaw = [yAtEnd, yAtStart, 0.0].reduce((a, b) => a > b ? a : b);
    final yMinRaw = [yAtEnd, yAtStart, 0.0].reduce((a, b) => a < b ? a : b);
    var yMax = yMaxRaw.abs() < 1e-6 && yMinRaw.abs() < 1e-6
        ? 1.0
        : (yMaxRaw == 0 ? 1.0 : yMaxRaw * 1.18);
    var yMin = yMinRaw < 0 ? yMinRaw * 1.12 : 0.0;
    if (yMax - yMin < 1e-6) yMax = yMin + 1;

    Offset map(double t, double y) {
      final px = plot.left + (t / tMax) * plot.width;
      final py = plot.bottom - ((y - yMin) / (yMax - yMin)) * plot.height;
      return Offset(px, py);
    }

    _drawGridAndTicks(canvas, plot, tMax, yMin, yMax, map);

    final axis = Paint()
      ..color = LabChrome.cream.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.right, plot.bottom),
      axis,
    );
    canvas.drawLine(
      Offset(plot.left, plot.bottom),
      Offset(plot.left, plot.top),
      axis,
    );

    _label(
      canvas,
      't (s)',
      Offset(plot.right - 28, plot.bottom + 6),
      size: 11,
    );
    _label(
      canvas,
      kind == KinematicsGraphKind.position ? 's (m)' : 'v (m/s)',
      Offset(4, plot.top - 2),
      size: 11,
    );

    final liveT = timeS.clamp(0.0, tMax);
    if (kind == KinematicsGraphKind.velocity) {
      _drawVelocityArea(canvas, plot, map, liveT, tMax);
    }

    final path = Path();
    const steps = 64;
    final drawUntil = liveT <= 0 ? 0.0 : liveT;
    if (drawUntil > 0) {
      final n = math.max(2, (steps * drawUntil / tMax).ceil());
      for (var i = 0; i <= n; i++) {
        final t = drawUntil * i / n;
        final p = map(t, _yAt(t));
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeJoin = StrokeJoin.round
          ..color = kind == KinematicsGraphKind.position
              ? const Color(0xFF80CBC4)
              : const Color(0xFFFFCC80)
          ..shader = ui.Gradient.linear(
            plot.topLeft,
            plot.topRight,
            kind == KinematicsGraphKind.position
                ? const [Color(0xFF80CBC4), Color(0xFF4DB6AC)]
                : const [Color(0xFFFFCC80), Color(0xFFFFB74D)],
          ),
      );
    }

    if (liveT > 1e-6) {
      if (kind == KinematicsGraphKind.velocity) {
        _drawSlopeTriangle(canvas, map, liveT, tMax);
      } else {
        _drawTangent(canvas, plot, map, liveT);
      }
    }

    final liveY = _yAt(liveT);
    final live = map(liveT, liveY);
    canvas.drawCircle(live, 4, Paint()..color = const Color(0xFFFFF59D));
    canvas.drawCircle(
      live,
      4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = LabChrome.navy,
    );
  }

  void _drawGridAndTicks(
    Canvas canvas,
    Rect plot,
    double tMax,
    double yMin,
    double yMax,
    Offset Function(double, double) map,
  ) {
    final tTicks = _niceTicks(0, tMax);
    final yTicks = _niceTicks(yMin, yMax);
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (final t in tTicks) {
      if (t <= 0) continue;
      final x = map(t, yMin).dx;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);
      _label(
        canvas,
        CartKinematics.formatNumber(t, maxDecimals: 1),
        Offset(x - 8, plot.bottom + 4),
        size: 10,
      );
    }
    _label(canvas, '0', Offset(plot.left - 2, plot.bottom + 4), size: 10);
    for (final y in yTicks) {
      final p = map(0, y);
      if ((y - yMin).abs() > 1e-9) {
        canvas.drawLine(Offset(plot.left, p.dy), Offset(plot.right, p.dy), grid);
      }
      _label(
        canvas,
        CartKinematics.formatNumber(y, maxDecimals: 1),
        Offset(4, p.dy - 6),
        size: 10,
      );
    }
  }

  void _drawVelocityArea(
    Canvas canvas,
    Rect plot,
    Offset Function(double, double) map,
    double liveT,
    double tMax,
  ) {
    if (liveT <= 1e-6) return;
    final area = Path()..moveTo(map(0, 0).dx, map(0, 0).dy);
    const n = 32;
    for (var i = 0; i <= n; i++) {
      final t = liveT * i / n;
      final p = map(t, _yAt(t));
      area.lineTo(p.dx, p.dy);
    }
    area.lineTo(map(liveT, 0).dx, map(liveT, 0).dy);
    area.close();
    canvas.drawPath(
      area,
      Paint()
        ..color = const Color(0xFFFFB74D).withValues(alpha: finished ? 0.38 : 0.22),
    );
    final s = CartKinematics.position(
      acceleration: acceleration,
      timeS: liveT,
      initialVelocity: initialVelocity,
    );
    final mid = map(liveT * 0.45, _yAt(liveT * 0.45) * 0.45);
    _badge(
      canvas,
      '이동거리  ${CartKinematics.formatNumber(s)} m',
      Offset(mid.dx.clamp(plot.left + 8, plot.right - 90), mid.dy),
    );
  }

  void _drawSlopeTriangle(
    Canvas canvas,
    Offset Function(double, double) map,
    double liveT,
    double tMax,
  ) {
    final t1 = 0.0;
    final t2 = liveT;
    if (t2 - t1 < 0.12) return;
    final v1 = _yAt(t1);
    final v2 = _yAt(t2);
    final p1 = map(t1, v1);
    final p2 = map(t2, v2);
    final corner = Offset(p2.dx, p1.dy);
    final line = Paint()
      ..color = const Color(0xFFE57373)
      ..strokeWidth = 1.4;
    canvas.drawLine(p1, corner, line);
    canvas.drawLine(corner, p2, line);
    final dv = v2 - v1;
    final dt = t2 - t1;
    final aTxt = CartKinematics.formatNumber(acceleration, maxDecimals: 2);
    _badge(
      canvas,
      'Δv/Δt = ${CartKinematics.formatNumber(dv, maxDecimals: 1)}/${CartKinematics.formatNumber(dt, maxDecimals: 1)} = $aTxt m/s²',
      Offset(p1.dx + 10, (p1.dy + p2.dy) / 2 - 18),
    );
    _label(
      canvas,
      '기울기 = 가속도',
      Offset(p1.dx + 10, (p1.dy + p2.dy) / 2 + 2),
      size: 11,
      color: const Color(0xFFFFCDD2),
    );
  }

  void _drawTangent(
    Canvas canvas,
    Rect plot,
    Offset Function(double, double) map,
    double liveT,
  ) {
    final v = CartKinematics.velocity(
      acceleration: acceleration,
      timeS: liveT,
      initialVelocity: initialVelocity,
    );
    final s = _yAt(liveT);
    final span = math.max(0.7, maxTimeS * 0.18);
    final tA = (liveT - span).clamp(0.0, maxTimeS);
    final tB = (liveT + span).clamp(0.0, maxTimeS);
    final sA = s + v * (tA - liveT);
    final sB = s + v * (tB - liveT);
    final a = map(tA, sA);
    final b = map(tB, sB);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFF80DEEA)
        ..strokeWidth = 1.6,
    );
    final p = map(liveT, s);
    _badge(
      canvas,
      '접선 v = ${CartKinematics.formatNumber(v)} m/s',
      Offset((p.dx + 8).clamp(plot.left, plot.right - 110), p.dy - 22),
    );
  }

  void _badge(Canvas canvas, String text, Offset at) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF1B2A4A),
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(at.dx, at.dy, tp.width + 10, tp.height + 5),
      const Radius.circular(5),
    );
    canvas.drawRRect(r, Paint()..color = LabChrome.cream.withValues(alpha: 0.92));
    tp.paint(canvas, Offset(at.dx + 5, at.dy + 2));
  }

  void _label(
    Canvas canvas,
    String text,
    Offset at, {
    double size = 10,
    Color color = const Color(0xFFF4E8C8),
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withValues(alpha: 0.88),
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  List<double> _niceTicks(double min, double max) {
    final span = (max - min).abs();
    if (span < 1e-9) return [min, max];
    final raw = span / 4;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final residual = raw / mag;
    final step = residual <= 1
        ? mag
        : residual <= 2
            ? 2 * mag
            : residual <= 5
                ? 5 * mag
                : 10 * mag;
    final start = (min / step).floor() * step;
    final ticks = <double>[];
    for (var v = start; v <= max + step * 0.01; v += step) {
      if (v >= min - step * 0.01) ticks.add(double.parse(v.toStringAsFixed(6)));
    }
    if (ticks.isEmpty) return [min, max];
    return ticks;
  }

  @override
  bool shouldRepaint(covariant _KinematicsGraphPainter oldDelegate) {
    return oldDelegate.kind != kind ||
        oldDelegate.acceleration != acceleration ||
        oldDelegate.timeS != timeS ||
        oldDelegate.maxTimeS != maxTimeS ||
        oldDelegate.initialVelocity != initialVelocity ||
        oldDelegate.finished != finished;
  }
}
