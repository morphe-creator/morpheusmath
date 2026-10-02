import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/projectile_motion.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class ProjectileLabGraphs extends StatelessWidget {
  const ProjectileLabGraphs({super.key, required this.run});

  final ProjectileRun run;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _card(
            context,
            title: '수평속력  vx-t',
            caption:
                'vx = ${ProjectileMotion.format(run.vxLaunch)} m/s  ·  일정',
            kind: _Kind.vx,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _card(
            context,
            title: '연직속력  vy-t',
            caption:
                'vy₀ = ${ProjectileMotion.format(run.vyLaunch)} m/s  ·  지금 ${ProjectileMotion.format(run.vy)} m/s',
            kind: _Kind.vy,
          ),
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context, {
    required String title,
    required String caption,
    required _Kind kind,
  }) {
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
              style: LabChrome.titleStyle(context).copyWith(fontSize: 14),
            ),
            Text(
              caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LabChrome.hintStyle(context),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: CustomPaint(
                painter: _VelocityGraphPainter(run: run, kind: kind),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Kind { vx, vy }

class _VelocityGraphPainter extends CustomPainter {
  _VelocityGraphPainter({required this.run, required this.kind});

  final ProjectileRun run;
  final _Kind kind;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    const padL = 40.0;
    const padB = 18.0;
    final plot = Rect.fromLTWH(
      padL,
      8,
      size.width - padL - 8,
      size.height - padB - 8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plot, const Radius.circular(6)),
      Paint()..color = LabChrome.navy.withValues(alpha: 0.4),
    );

    final tMax = math.max(run.flight, 0.8);
    final vx = run.vxLaunch;
    final vy0 = run.vyLaunch;
    final vyEnd = ProjectileMotion.vyAt(
      run.flight,
      speed: run.speed,
      angleDeg: run.angleDeg,
    );
    final vMax = kind == _Kind.vx
        ? math.max(vx.abs() * 1.25, 2.0)
        : math.max(vy0.abs(), vyEnd.abs()) * 1.2 + 2;
    final vMin = kind == _Kind.vx ? 0.0 : -vMax;

    Offset map(double t, double v) {
      final px = plot.left + (t / tMax).clamp(0.0, 1.0) * plot.width;
      final frac = ((v - vMin) / (vMax - vMin)).clamp(0.0, 1.0);
      final py = plot.bottom - frac * plot.height;
      return Offset(px, py);
    }

    final grid = Paint()
      ..color = LabChrome.cream.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (var i = 1; i <= 3; i++) {
      final y = plot.bottom - plot.height * i / 4;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
    }

    final zero = map(0, 0);
    if (kind == _Kind.vy && zero.dy > plot.top && zero.dy < plot.bottom) {
      canvas.drawLine(
        Offset(plot.left, zero.dy),
        Offset(plot.right, zero.dy),
        Paint()
          ..color = LabChrome.cream.withValues(alpha: 0.28)
          ..strokeWidth = 1,
      );
    }

    final live = kind == _Kind.vx
        ? const Color(0xFFFFB74D)
        : const Color(0xFF80CBC4);

    final ghost = Path();
    const n = 48;
    for (var i = 0; i <= n; i++) {
      final tt = tMax * i / n;
      final vv = kind == _Kind.vx
          ? vx
          : ProjectileMotion.vyAt(
              tt.clamp(0.0, math.max(run.flight, 0.01)),
              speed: run.speed,
              angleDeg: run.angleDeg,
            );
      final o = map(tt, vv);
      if (i == 0) {
        ghost.moveTo(o.dx, o.dy);
      } else {
        ghost.lineTo(o.dx, o.dy);
      }
    }
    canvas.drawPath(
      ghost,
      Paint()
        ..color = live.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    final samples = run.samples;
    if (samples.length >= 2) {
      final path = Path();
      for (var i = 0; i < samples.length; i++) {
        final v = kind == _Kind.vx ? samples[i].vx : samples[i].vy;
        final o = map(samples[i].t, v);
        if (i == 0) {
          path.moveTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = live
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeJoin = StrokeJoin.round,
      );
    }

    final nowT = run.t.clamp(0.0, tMax);
    final nowV = kind == _Kind.vx ? run.vx : run.vy;
    canvas.drawLine(
      Offset(map(nowT, 0).dx, plot.top),
      Offset(map(nowT, 0).dx, plot.bottom),
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.22)
        ..strokeWidth = 1,
    );
    final now = map(nowT, nowV);
    canvas.drawCircle(now, 5.2, Paint()..color = live);
    canvas.drawCircle(
      now,
      5.2,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    _text(
      canvas,
      kind == _Kind.vx ? 'vx (m/s)' : 'vy (m/s)',
      Offset(4, plot.top),
      color: live,
    );
    _text(canvas, 't (s)', Offset(plot.right - 28, plot.bottom + 2));
  }

  void _text(Canvas canvas, String s, Offset o, {Color? color}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: color ?? const Color(0xB3FFF6E4),
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _VelocityGraphPainter oldDelegate) => true;
}
