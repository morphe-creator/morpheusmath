import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/free_fall_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

/// 한 축 vt 그래프 카드. 축에 숫자. 재생헤드 = 슬로우 시각.
class FreeFallAxisGraph extends StatelessWidget {
  const FreeFallAxisGraph({
    super.key,
    required this.run,
    required this.kind,
    required this.playheadT,
  });

  final FreeFallRun run;
  final FreeFallGraphKind kind;
  final double playheadT;

  @override
  Widget build(BuildContext context) {
    final air = run.airOn;
    final title = kind == FreeFallGraphKind.vx ? '수평 속력  vx-t' : '연직 속력  vy-t';
    final caption = kind == FreeFallGraphKind.vx
        ? (air ? '수평 속력은 거의 일정 · 부딪치면 바뀐다' : '은설 +, 흑설 − · 부딪치면 바뀐다')
        : (air ? '공기저항이 증가를 방해' : '중력으로 빨라짐  (기울기 ≈ g)');
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
        child: Column(
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LabChrome.cream,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LabChrome.cream.withValues(alpha: 0.78),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Expanded(
              child: FreeFallLiveGraph(
                run: run,
                kind: kind,
                playheadT: playheadT,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum FreeFallGraphKind { vx, vy }

class FreeFallLiveGraph extends StatelessWidget {
  const FreeFallLiveGraph({
    super.key,
    required this.run,
    required this.kind,
    required this.playheadT,
  });

  final FreeFallRun run;
  final FreeFallGraphKind kind;
  final double playheadT;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FallGraphPainter(
        run: run,
        kind: kind,
        stamp: run.t,
        playheadT: playheadT,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _FallGraphPainter extends CustomPainter {
  _FallGraphPainter({
    required this.run,
    required this.kind,
    required this.stamp,
    required this.playheadT,
  });

  final FreeFallRun run;
  final FreeFallGraphKind kind;
  final double stamp;
  final double playheadT;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    const padL = 36.0;
    const padB = 20.0;
    const padT = 8.0;
    const padR = 10.0;
    final plot = Rect.fromLTWH(
      padL,
      padT,
      size.width - padL - padR,
      size.height - padT - padB,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    final tMax = math.max(
      1.2,
      run.samples.isNotEmpty
          ? math.max(run.recordedT, 1.2)
          : math.max(run.t, run.vacuumHeuk) * 1.15,
    );
    var yMax = 1.0;
    var yMin = 0.0;
    for (final s in run.samples) {
      if (kind == FreeFallGraphKind.vx) {
        yMax = math.max(yMax, s.heukVx);
        yMax = math.max(yMax, s.eunVx);
        yMin = math.min(yMin, s.heukVx);
        yMin = math.min(yMin, s.eunVx);
      } else {
        yMax = math.max(yMax, s.eunVy);
        yMax = math.max(yMax, s.heukVy);
      }
    }
    if (kind == FreeFallGraphKind.vx) {
      yMax = math.max(yMax, run.eunV0x) * 1.2;
      yMin = math.min(yMin, -run.heukV0x) * 1.2;
      if (yMax < 1) yMax = 1;
      if (yMin > -1) yMin = -1;
    } else {
      yMax = yMax * 1.18;
      if (!run.airOn) {
        yMax = math.max(yMax, FreeFallMotion.g * tMax * 0.85);
      }
      if (yMax < 1) yMax = 1;
    }

    Offset map(double t, double y) {
      final px = plot.left + (t / tMax) * plot.width;
      final py = plot.bottom - ((y - yMin) / (yMax - yMin)) * plot.height;
      return Offset(px, py);
    }

    _grid(canvas, plot, tMax, yMin, yMax, map);

    final axis = Paint()
      ..color = LabChrome.cream.withValues(alpha: 0.75)
      ..strokeWidth = 1.3;
    canvas.drawLine(Offset(plot.left, plot.bottom), Offset(plot.right, plot.bottom), axis);
    canvas.drawLine(Offset(plot.left, plot.bottom), Offset(plot.left, plot.top), axis);

    _label(canvas, 't (s)', Offset(plot.right - 28, plot.bottom + 5), 10);
    _label(
      canvas,
      kind == FreeFallGraphKind.vx ? 'vx (m/s)' : 'vy (m/s)',
      Offset(2, plot.top - 1),
      10,
    );

    if (kind == FreeFallGraphKind.vx) {
      _series(canvas, map, (s) => s.heukVx, const Color(0xFFFFB74D));
      _series(canvas, map, (s) => s.eunVx, const Color(0xFF80CBC4));
    } else {
      _series(canvas, map, (s) => s.eunVy, const Color(0xFF80CBC4));
      _series(canvas, map, (s) => s.heukVy, const Color(0xFFFFB74D));
      if (run.airOn && run.dragC > 0) {
        final vtE = FreeFallMotion.terminalSpeed(
          massKg: run.eunMassKg,
          dragC: run.dragC,
        );
        if (vtE.isFinite && vtE <= yMax * 1.05) {
          final y = map(0, vtE).dy;
          canvas.drawLine(
            Offset(plot.left, y),
            Offset(plot.right, y),
            Paint()
              ..color = const Color(0x6680CBC4)
              ..strokeWidth = 1
              ..style = PaintingStyle.stroke,
          );
          _label(canvas, '종단', Offset(plot.right - 28, y - 11), 9);
        }
      }
    }

    _playhead(canvas, plot, map, yMin, yMax, tMax);
  }

  void _playhead(
    Canvas canvas,
    Rect plot,
    Offset Function(double, double) map,
    double yMin,
    double yMax,
    double tMax,
  ) {
    if (run.samples.isEmpty) return;
    final t = playheadT.clamp(0.0, tMax);
    final x = map(t, yMin).dx;
    canvas.drawLine(
      Offset(x, plot.top),
      Offset(x, plot.bottom),
      Paint()
        ..color = const Color(0xFFFFF59D)
        ..strokeWidth = 1.5,
    );
    final s = run.sampleAt(t);
    void dot(double y, Color c) {
      canvas.drawCircle(map(t, y), 3.8, Paint()..color = c);
    }

    if (kind == FreeFallGraphKind.vx) {
      dot(s.eunVx, const Color(0xFF80CBC4));
      dot(s.heukVx, const Color(0xFFFFB74D));
    } else {
      dot(s.eunVy, const Color(0xFF80CBC4));
      dot(s.heukVy, const Color(0xFFFFB74D));
    }
  }

  void _series(
    Canvas canvas,
    Offset Function(double, double) map,
    double Function(FreeFallSample) yOf,
    Color color,
  ) {
    if (run.samples.isEmpty) return;
    final path = Path();
    for (var i = 0; i < run.samples.length; i++) {
      final s = run.samples[i];
      final p = map(s.t, yOf(s));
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
        ..strokeWidth = 2.3
        ..strokeJoin = StrokeJoin.round
        ..color = color
        ..shader = ui.Gradient.linear(
          Offset.zero,
          const Offset(120, 0),
          [color.withValues(alpha: 0.75), color],
        ),
    );
  }

  void _grid(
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
        FreeFallMotion.formatNumber(t, maxDecimals: 1),
        Offset(x - 8, plot.bottom + 3),
        10,
      );
    }
    _label(canvas, '0', Offset(plot.left - 2, plot.bottom + 3), 10);
    for (final y in yTicks) {
      final p = map(0, y);
      if ((y - yMin).abs() > 1e-9) {
        canvas.drawLine(Offset(plot.left, p.dy), Offset(plot.right, p.dy), grid);
      }
      _label(
        canvas,
        FreeFallMotion.formatNumber(y, maxDecimals: 1),
        Offset(4, p.dy - 6),
        10,
      );
    }
  }

  List<double> _niceTicks(double min, double max) {
    final span = (max - min).abs();
    if (span < 1e-9) return [min];
    final raw = span / 4;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    var step = mag;
    final err = raw / mag;
    if (err > 7.5) {
      step = 10 * mag;
    } else if (err > 3.5) {
      step = 5 * mag;
    } else if (err > 1.5) {
      step = 2 * mag;
    }
    final ticks = <double>[];
    var v = (min / step).floor() * step;
    if (v < min - 1e-9) v += step;
    while (v <= max + step * 0.01) {
      ticks.add(double.parse(v.toStringAsFixed(6)));
      v += step;
    }
    return ticks;
  }

  void _label(Canvas canvas, String text, Offset o, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: LabChrome.cream.withValues(alpha: 0.85),
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _FallGraphPainter oldDelegate) {
    return oldDelegate.stamp != stamp ||
        oldDelegate.kind != kind ||
        oldDelegate.playheadT != playheadT;
  }
}
