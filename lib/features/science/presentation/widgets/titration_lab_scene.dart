import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/neutralization.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class TitrationParticle {
  TitrationParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.ion,
    this.fresh = false,
  });

  double x;
  double y;
  double vx;
  double vy;
  SolutionIon ion;
  bool fresh;
  bool dying = false;
  double fade = 1;
  double age = 0;

  Color get color => switch (ion) {
        SolutionIon.hydrogen => const Color(0xFFFF6E6E),
        SolutionIon.hydroxide => const Color(0xFF64B5F6),
        SolutionIon.sodium => const Color(0xFFFFD54F),
        SolutionIon.chloride => const Color(0xFF81C784),
        SolutionIon.acetic => const Color(0xFFFFCC80),
        SolutionIon.acetate => const Color(0xFFFFB74D),
        SolutionIon.ammonia => const Color(0xFF80CBC4),
        SolutionIon.ammonium => const Color(0xFFBA68C8),
      };

  String get mark => switch (ion) {
        SolutionIon.hydrogen => 'H⁺',
        SolutionIon.hydroxide => 'OH⁻',
        SolutionIon.sodium => 'Na⁺',
        SolutionIon.chloride => 'Cl⁻',
        SolutionIon.acetic => 'HA',
        SolutionIon.acetate => 'Ac⁻',
        SolutionIon.ammonia => 'NH₃',
        SolutionIon.ammonium => 'NH₄⁺',
      };

  double get radius => switch (ion) {
        SolutionIon.hydrogen => 3.1,
        SolutionIon.hydroxide => 4.3,
        SolutionIon.sodium => 3.7,
        SolutionIon.chloride => 3.9,
        SolutionIon.acetic => 4.4,
        SolutionIon.acetate => 4.0,
        SolutionIon.ammonia => 4.2,
        SolutionIon.ammonium => 3.8,
      };

  String get tinyMark => switch (ion) {
        SolutionIon.hydrogen ||
        SolutionIon.sodium ||
        SolutionIon.ammonium =>
          '+',
        SolutionIon.hydroxide ||
        SolutionIon.chloride ||
        SolutionIon.acetate =>
          '−',
        _ => '',
      };
}

/// 왼쪽 비커·뷰렛, 오른쪽은 방울이 액면에 닿은 뒤의 느린 반응 확대.
class TitrationLabScene extends StatelessWidget {
  const TitrationLabScene({
    super.key,
    required this.run,
    required this.particles,
  });

  final TitrationRun run;
  final List<TitrationParticle> particles;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _TitrationPainter(
                run: run,
                particles: particles,
              ),
              child: const SizedBox.expand(),
            ),
            Positioned(
              left: 8,
              top: 8,
              child: _legend(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legend(BuildContext context) {
    final items = <(Color, String)>[
      for (final ion in SolutionIon.values)
        if (run.particleTarget(ion) > 0 || run.mmolOf(ion) > 0.04)
          () {
            final sample = TitrationParticle(
              x: 0,
              y: 0,
              vx: 0,
              vy: 0,
              ion: ion,
            );
            return (sample.color, sample.mark);
          }(),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC12182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LabChrome.cream.withValues(alpha: 0.28)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: item.$1,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.$2,
                      style: TextStyle(
                        color: LabChrome.creamSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class TitrationTraceGraph extends StatelessWidget {
  const TitrationTraceGraph({
    super.key,
    required this.run,
  });

  final TitrationRun run;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '전기 전도도 · 온도',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: LabChrome.titleStyle(context).copyWith(fontSize: 14),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 88,
              child: CustomPaint(
                painter: _TracePainter(run: run),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TitrationPainter extends CustomPainter {
  _TitrationPainter({required this.run, required this.particles});

  final TitrationRun run;
  final List<TitrationParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    final layout = TitrationLabLayout(size, run);

    _paintBench(canvas, size);
    _paintBurette(canvas, layout);
    _paintBeaker(canvas, layout);
    _paintSolution(canvas, layout);
    _paintElectrodes(canvas, layout);
    _paintThermometer(canvas, layout);
    _paintDrop(canvas, layout);
    _paintParticles(canvas, layout);
    if (layout.showMagnifier) {
      _paintDropZoneFrame(canvas, layout);
      _paintMagnifier(canvas, layout);
    }
  }

  void _paintBench(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.86, size.width, size.height * 0.14),
      Paint()..color = const Color(0xFF2A2430).withValues(alpha: 0.85),
    );
  }

  void _paintBurette(Canvas canvas, TitrationLabLayout layout) {
    final r = layout.burette;
    final remain = (1 - run.addedMl / TitrationRun.buretteMl).clamp(0.0, 1.0);
    final fillTop = r.top + r.height * (1 - remain) * 0.72;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(r.left, fillTop, r.right, r.bottom - 10),
        const Radius.circular(3),
      ),
      Paint()
        ..color = run.acidInFlask
            ? const Color(0xFF90CAF9).withValues(alpha: 0.45)
            : const Color(0xFFFFAB91).withValues(alpha: 0.45),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(4)),
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    final tip = Offset(r.center.dx, layout.beaker.top - 4);
    canvas.drawLine(
      Offset(r.center.dx, r.bottom),
      tip,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.7)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: run.buretteFormula,
        style: const TextStyle(
          color: LabChrome.cream,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(r.left - 2, r.top - 14));
  }

  void _paintBeaker(Canvas canvas, TitrationLabLayout layout) {
    final b = layout.beaker;
    final path = Path()
      ..moveTo(b.left, b.top)
      ..lineTo(b.left, b.bottom - 10)
      ..quadraticBezierTo(b.left, b.bottom, b.left + 10, b.bottom)
      ..lineTo(b.right - 10, b.bottom)
      ..quadraticBezierTo(b.right, b.bottom, b.right, b.bottom - 10)
      ..lineTo(b.right, b.top);
    canvas.drawPath(
      path,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeJoin = StrokeJoin.round,
    );
    final label = TextPainter(
      text: TextSpan(
        text: run.flaskFormula,
        style: const TextStyle(
          color: LabChrome.creamSoft,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(b.left + 8, b.bottom + 4));
  }

  void _paintSolution(Canvas canvas, TitrationLabLayout layout) {
    final liquid = layout.liquid;
    final pink = run.indicatorPink;
    final warmth = ((run.temperatureC - 25) / 12).clamp(0.0, 1.0);
    var fill = Color.lerp(
      const Color(0xFF4FC3F7).withValues(alpha: 0.18),
      const Color(0xFFFF8A65).withValues(alpha: 0.22),
      warmth,
    )!;
    if (pink > 0) {
      fill = Color.lerp(
            fill,
            const Color(0xFFF48FB1).withValues(alpha: 0.38),
            pink,
          ) ??
          fill;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(liquid, const Radius.circular(6)),
      Paint()..color = fill,
    );
  }

  void _paintElectrodes(Canvas canvas, TitrationLabLayout layout) {
    final liquid = layout.liquid;
    final x1 = liquid.left + liquid.width * 0.18;
    final x2 = liquid.left + liquid.width * 0.30;
    final paint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x1, liquid.top - 18), Offset(x1, liquid.center.dy), paint);
    canvas.drawLine(Offset(x2, liquid.top - 18), Offset(x2, liquid.center.dy), paint);
    final spark = (run.conductivity / 18).clamp(0.08, 1.0);
    canvas.drawLine(
      Offset(x1, liquid.center.dy - 6),
      Offset(x2, liquid.center.dy + 6),
      Paint()
        ..color = const Color(0xFFFFF59D).withValues(alpha: 0.35 + 0.45 * spark)
        ..strokeWidth = 1.3,
    );
  }

  void _paintThermometer(Canvas canvas, TitrationLabLayout layout) {
    final liquid = layout.liquid;
    final x = liquid.right - 14;
    final top = liquid.top - 22;
    final bot = liquid.bottom - 8;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, (top + bot) / 2), width: 7, height: bot - top),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0x66FFFFFF),
    );
    final u = ((run.temperatureC - 20) / 18).clamp(0.08, 1.0);
    final mercuryTop = bot - (bot - top) * u;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(x - 2.2, mercuryTop, x + 2.2, bot),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFE53935),
    );
    canvas.drawCircle(Offset(x, bot + 3), 5.5, Paint()..color = const Color(0xFFE53935));
  }

  void _paintDrop(Canvas canvas, TitrationLabLayout layout) {
    final drop = layout.dropCenter;
    if (drop == null) return;
    canvas.drawOval(
      Rect.fromCenter(center: drop, width: 8, height: 11),
      Paint()..color = _dropColor.withValues(alpha: 0.85),
    );
  }

  Color get _dropColor => run.acidInFlask
      ? const Color(0xFF90CAF9)
      : const Color(0xFFFFAB91);

  Offset _particleWorld(TitrationParticle p, TitrationLabLayout layout) {
    final box = layout.liquid.deflate(8);
    return Offset(
      box.left + p.x.clamp(0.0, 1.0) * box.width,
      box.top + p.y.clamp(0.0, 1.0) * box.height,
    );
  }

  void _paintParticles(Canvas canvas, TitrationLabLayout layout) {
    final box = layout.liquid.deflate(8);
    if (box.width < 4 || box.height < 4) return;
    for (final p in particles) {
      if (p.fade <= 0.02) continue;
      final o = _particleWorld(p, layout);
      final r = p.radius * (0.55 + 0.45 * p.fade);
      final color = p.dying
          ? Color.lerp(Colors.white, p.color, p.fade)!.withValues(alpha: p.fade)
          : p.color.withValues(alpha: 0.55 + 0.45 * p.fade);
      canvas.drawCircle(o, r, Paint()..color = color);
      if (p.fade > 0.55 && r > 3 && p.tinyMark.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            text: p.tinyMark,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9 * p.fade),
              fontSize: 8,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, o.translate(-tp.width / 2, -tp.height / 2));
      }
    }
  }

  void _paintDropZoneFrame(Canvas canvas, TitrationLabLayout layout) {
    final zone = layout.dropZone;
    _dashedRect(
      canvas,
      zone.inflate(3),
      LabChrome.cream.withValues(alpha: 0.32),
    );
    final mag = layout.magnifierCenter;
    final r = layout.magnifierRadius;
    final wedge = Path()
      ..moveTo(zone.right, zone.top + 4)
      ..lineTo(mag.dx - r * 0.78, mag.dy - r * 0.42)
      ..lineTo(mag.dx - r * 0.78, mag.dy + r * 0.42)
      ..lineTo(zone.right, zone.bottom - 4)
      ..close();
    canvas.drawPath(
      wedge,
      Paint()..color = LabChrome.cream.withValues(alpha: 0.05),
    );
    canvas.drawPath(
      wedge,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _paintMagnifier(Canvas canvas, TitrationLabLayout layout) {
    final mag = layout.magnifierCenter;
    final radius = layout.magnifierRadius;
    final lens = Rect.fromCircle(center: mag, radius: radius);

    canvas.drawCircle(
      mag.translate(2.5, 3.5),
      radius,
      Paint()..color = const Color(0x66000000),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(lens));
    _paintZoomInterior(canvas, layout, lens);
    canvas.restore();

    canvas.drawCircle(
      mag,
      radius,
      Paint()
        ..color = const Color(0xFFC9B896)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.2,
    );
    canvas.drawCircle(
      mag,
      radius - 2.4,
      Paint()
        ..color = (run.dropPhase == TitrationDropPhase.reacting
                ? const Color(0xFFFFE082)
                : LabChrome.cream)
            .withValues(alpha: 0.88)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawArc(
      Rect.fromCircle(center: mag, radius: radius * 0.72),
      -math.pi * 0.92,
      math.pi * 0.38,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );

    final capY = mag.dy + radius + 6;
    final caption = TextPainter(
      text: TextSpan(
        text: run.dropPhase == TitrationDropPhase.reacting
            ? '떨어진 뒤 · 느린 반응'
            : run.dropPhase == TitrationDropPhase.falling
                ? '방울이 떨어진다'
                : '액면에 닿으면 반응',
        style: const TextStyle(
          color: LabChrome.creamSoft,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final y = capY + caption.height > layout.size.height - 4
        ? mag.dy - radius - caption.height - 4
        : capY;
    caption.paint(canvas, Offset(mag.dx - caption.width / 2, y));
  }

  void _paintZoomInterior(
    Canvas canvas,
    TitrationLabLayout layout,
    Rect lens,
  ) {
    final mag = layout.magnifierCenter;
    final radius = layout.magnifierRadius;
    canvas.drawRect(lens, Paint()..color = const Color(0xFF14202A));

    final surfaceY = layout.zoomSurfaceY;
    final liquidFill = Rect.fromLTRB(
      mag.dx - radius - 4,
      surfaceY,
      mag.dx + radius + 4,
      mag.dy + radius + 4,
    );
    final pink = run.indicatorPink;
    final warmth = ((run.temperatureC - 25) / 12).clamp(0.0, 1.0);
    var fill = Color.lerp(
      const Color(0xFF4FC3F7).withValues(alpha: 0.28),
      const Color(0xFFFF8A65).withValues(alpha: 0.30),
      warmth,
    )!;
    if (pink > 0) {
      fill = Color.lerp(
            fill,
            const Color(0xFFF48FB1).withValues(alpha: 0.42),
            pink,
          ) ??
          fill;
    }
    canvas.drawRect(liquidFill, Paint()..color = fill);
    canvas.drawLine(
      Offset(mag.dx - radius, surfaceY),
      Offset(mag.dx + radius, surfaceY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.38)
        ..strokeWidth = 1.6,
    );

    final tip = layout.zoomTip;
    canvas.drawLine(
      Offset(tip.dx, mag.dy - radius - 2),
      tip,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.7)
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(tip, 3.2, Paint()..color = LabChrome.cream.withValues(alpha: 0.8));

    _paintZoomRipple(canvas, layout);
    _paintZoomDrop(canvas, layout);
    _paintZoomLinks(canvas, layout, mag, radius);
    _paintZoomParticles(canvas, layout, mag, radius);
  }

  void _paintZoomRipple(Canvas canvas, TitrationLabLayout layout) {
    if (run.dropPhase != TitrationDropPhase.reacting) return;
    final u = run.reactAnim.clamp(0.0, 1.0);
    if (u > 0.55) return;
    final cx = layout.magnifierCenter.dx;
    final surfaceY = layout.zoomSurfaceY;
    for (var i = 0; i < 3; i++) {
      final grow = u * (18.0 + i * 10);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, surfaceY + 2),
          width: 10 + grow,
          height: 4 + grow * 0.22,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: (0.28 - i * 0.07) * (1 - u))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }
  }

  void _paintZoomDrop(Canvas canvas, TitrationLabLayout layout) {
    final z = layout.zoomDropOffset;
    if (z == null) return;
    final s = layout.zoomScale;
    final trailT = 1 - run.dropAnim;
    for (var i = 2; i >= 0; i--) {
      final back = trailT - i * 0.08;
      if (back < 0) continue;
      final ghost = layout.zoomDropAt(back.clamp(0.0, 1.0));
      canvas.drawOval(
        Rect.fromCenter(
          center: ghost,
          width: 7 * s * 0.42,
          height: 10 * s * 0.42,
        ),
        Paint()..color = _dropColor.withValues(alpha: 0.16 * (3 - i)),
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: z,
        width: 8 * s * 0.55,
        height: 12 * s * 0.55,
      ),
      Paint()..color = _dropColor.withValues(alpha: 0.92),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: z.translate(-s * 0.7, -s * 1.1),
        width: 3.2 * s * 0.35,
        height: 4.2 * s * 0.35,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
  }

  void _paintZoomLinks(
    Canvas canvas,
    TitrationLabLayout layout,
    Offset mag,
    double radius,
  ) {
    const reach = 0.10;
    for (var i = 0; i < particles.length; i++) {
      final a = particles[i];
      if (a.dying || a.fade < 0.2 || a.y > 0.55) continue;
      for (var j = i + 1; j < particles.length; j++) {
        final b = particles[j];
        if (b.dying || b.fade < 0.2 || b.y > 0.55) continue;
        if (!titrationPartners(a.ion, b.ion)) continue;
        final dx = b.x - a.x;
        final dy = b.y - a.y;
        final d = math.sqrt(dx * dx + dy * dy);
        if (d <= 0.004 || d > reach) continue;
        final za = layout.zoomParticleOffset(a.x, a.y);
        final zb = layout.zoomParticleOffset(b.x, b.y);
        if ((za - mag).distance > radius && (zb - mag).distance > radius) {
          continue;
        }
        final close = (1 - d / reach).clamp(0.0, 1.0);
        canvas.drawLine(
          za,
          zb,
          Paint()
            ..color = const Color(0xFFFFF59D).withValues(alpha: 0.15 + 0.45 * close)
            ..strokeWidth = 1.2 + 1.6 * close,
        );
      }
    }
  }

  void _paintZoomParticles(
    Canvas canvas,
    TitrationLabLayout layout,
    Offset mag,
    double radius,
  ) {
    final s = layout.zoomScale;
    for (final p in particles) {
      if (p.fade <= 0.02) continue;
      if (!p.fresh && p.y > 0.55) continue;
      final z = layout.zoomParticleOffset(p.x, p.y);
      if ((z - mag).distance > radius + 10) continue;
      final zr = (p.radius * s * 0.72).clamp(6.0, 16.0);
      if (p.dying) {
        final pop = zr * (1.15 + (1 - p.fade) * 1.9);
        canvas.drawCircle(
          z,
          pop,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.22 * p.fade)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.1,
        );
        canvas.drawCircle(
          z,
          zr * 0.35,
          Paint()..color = Colors.white.withValues(alpha: 0.55 * p.fade),
        );
      }
      final color = p.dying
          ? Color.lerp(Colors.white, p.color, p.fade)!.withValues(alpha: p.fade)
          : p.color.withValues(alpha: 0.62 + 0.38 * p.fade);
      canvas.drawCircle(z, zr, Paint()..color = color);
      if (p.fade > 0.42) {
        final tp = TextPainter(
          text: TextSpan(
            text: p.mark,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.95 * p.fade),
              fontSize: (zr * 0.72).clamp(8.0, 12.0),
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, z.translate(-tp.width / 2, -tp.height / 2));
      }
    }
  }

  void _dashedRect(Canvas canvas, Rect r, Color color) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const dash = 5.0;
    const gap = 3.4;
    void dashLine(Offset a, Offset b) {
      final len = (b - a).distance;
      if (len < 1) return;
      final dir = Offset((b.dx - a.dx) / len, (b.dy - a.dy) / len);
      var t = 0.0;
      var on = true;
      while (t < len) {
        final step = on ? dash : gap;
        final t1 = math.min(t + step, len);
        if (on) {
          canvas.drawLine(a + dir * t, a + dir * t1, paint);
        }
        t = t1;
        on = !on;
      }
    }

    dashLine(r.topLeft, r.topRight);
    dashLine(r.topRight, r.bottomRight);
    dashLine(r.bottomRight, r.bottomLeft);
    dashLine(r.bottomLeft, r.topLeft);
  }

  @override
  bool shouldRepaint(covariant _TitrationPainter oldDelegate) => true;
}

/// 왼쪽 실험대, 오른쪽은 액면에 닿은 뒤의 느린 반응 확대 원.
class TitrationLabLayout {
  TitrationLabLayout(this.size, this.run);

  final Size size;
  final TitrationRun run;

  Rect get burette {
    final w = math.min(22.0, size.width * 0.07);
    return Rect.fromCenter(
      center: Offset(beaker.center.dx, size.height * 0.16),
      width: w,
      height: size.height * 0.22,
    );
  }

  Rect get beaker {
    final benchW = size.width * 0.58;
    final w = math.min(benchW * 0.72, 200.0);
    final h = size.height * 0.46;
    final left = math.max(10.0, (benchW - w) * 0.42);
    final top = size.height * 0.40;
    return Rect.fromLTWH(left, top, w, h);
  }

  Rect get liquid {
    final b = beaker;
    final fill = (0.42 + 0.22 * (runFill)).clamp(0.40, 0.78);
    final top = b.bottom - b.height * fill;
    return Rect.fromLTRB(b.left + 6, top, b.right - 6, b.bottom - 6);
  }

  double get runFill {
    final u = (run.totalMl / (run.flaskMl + TitrationRun.buretteMl)).clamp(0.0, 1.0);
    return 0.46 + 0.28 * u;
  }

  /// 액면 닿는 자리. 떨어진 뒤 윗층에서 반응이 일어나는 칸.
  Rect get dropZone {
    final cx = burette.center.dx;
    final air = math.min(12.0, (liquid.top - burette.bottom).clamp(8.0, 28.0));
    final top = liquid.top - air;
    final bot = liquid.top + liquid.height * 0.30;
    final w = math.min(beaker.width * 0.50, 78.0);
    return Rect.fromLTRB(cx - w / 2, top, cx + w / 2, bot);
  }

  Offset get magnifierCenter {
    final leftBound = math.max(beaker.right + 16, size.width * 0.60);
    final rightBound = size.width - 12;
    return Offset((leftBound + rightBound) / 2, size.height * 0.44);
  }

  double get magnifierRadius {
    final leftBound = math.max(beaker.right + 16, size.width * 0.60);
    final rightBound = size.width - 12;
    final availW = ((rightBound - leftBound) / 2) - 2;
    final availH = size.height * 0.34;
    return math.min(availW, availH).clamp(36.0, 130.0);
  }

  Rect get magnifierRect =>
      Rect.fromCircle(center: magnifierCenter, radius: magnifierRadius);

  bool get showMagnifier => size.width >= 220 && magnifierRadius >= 40;

  double get zoomScale => (magnifierRadius / 48).clamp(2.0, 3.4);

  /// 확대 원 안에서 액면이 놓이는 높이. 위는 떨어지는 방울, 아래는 느린 반응.
  double get zoomSurfaceY => magnifierCenter.dy - magnifierRadius * 0.18;

  Offset get zoomTip => Offset(
        magnifierCenter.dx,
        magnifierCenter.dy - magnifierRadius * 0.82,
      );

  Offset zoomDropAt(double t) {
    final topY = magnifierCenter.dy - magnifierRadius * 0.74;
    final y = ui.lerpDouble(topY, zoomSurfaceY + 8, t.clamp(0.0, 1.0))!;
    return Offset(magnifierCenter.dx, y);
  }

  Offset? get zoomDropOffset {
    if (run.dropAnim <= 0.02) return null;
    return zoomDropAt(1 - run.dropAnim);
  }

  /// 액면 근처 이온을 확대 원 아래쪽에 크게 옮긴다.
  Offset zoomParticleOffset(double nx, double ny) {
    final mag = magnifierCenter;
    final r = magnifierRadius;
    final x = mag.dx + (nx - 0.5) * r * 1.52;
    final u = (ny / 0.40).clamp(0.0, 1.35);
    final y = zoomSurfaceY + 10 + u * (mag.dy + r - 14 - zoomSurfaceY);
    return Offset(x, y);
  }

  Offset? get dropCenter {
    if (run.dropAnim <= 0.02) return null;
    final t = 1 - run.dropAnim;
    final x = burette.center.dx;
    final y = ui.lerpDouble(burette.bottom + 4, liquid.top + 8, t)!;
    return Offset(x, y);
  }
}

class _TracePainter extends CustomPainter {
  _TracePainter({required this.run});

  final TitrationRun run;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    final box = Rect.fromLTWH(28, 4, size.width - 36, size.height - 18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(6)),
      Paint()..color = LabChrome.navy.withValues(alpha: 0.45),
    );

    final samples = run.samples;
    if (samples.length < 2) {
      _axis(canvas, size);
      return;
    }
    final maxX = math.max(TitrationRun.buretteMl, samples.last.addedMl);
    var maxK = 1.0;
    var maxT = TitrationRun.roomC + 1;
    for (final s in samples) {
      if (s.conductivity > maxK) maxK = s.conductivity;
      if (s.temperatureC > maxT) maxT = s.temperatureC;
    }
    maxK = math.max(maxK * 1.12, 4);
    maxT = math.max(maxT + 1.5, TitrationRun.roomC + 4);

    Offset kPt(TitrationSample s) {
      final x = box.left + (s.addedMl / maxX) * box.width;
      final y = box.bottom - (s.conductivity / maxK) * box.height;
      return Offset(x, y);
    }

    Offset tPt(TitrationSample s) {
      final x = box.left + (s.addedMl / maxX) * box.width;
      final u = ((s.temperatureC - TitrationRun.roomC) /
              (maxT - TitrationRun.roomC))
          .clamp(0.0, 1.0);
      final y = box.bottom - u * box.height;
      return Offset(x, y);
    }

    final kPath = Path()..moveTo(kPt(samples.first).dx, kPt(samples.first).dy);
    final tPath = Path()..moveTo(tPt(samples.first).dx, tPt(samples.first).dy);
    for (var i = 1; i < samples.length; i++) {
      kPath.lineTo(kPt(samples[i]).dx, kPt(samples[i]).dy);
      tPath.lineTo(tPt(samples[i]).dx, tPt(samples[i]).dy);
    }
    canvas.drawPath(
      kPath,
      Paint()
        ..color = const Color(0xFFFFF59D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawPath(
      tPath,
      Paint()
        ..color = const Color(0xFFFF8A65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final eqX = box.left + (run.equivalenceMl / maxX).clamp(0.0, 1.0) * box.width;
    canvas.drawLine(
      Offset(eqX, box.top),
      Offset(eqX, box.bottom),
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.35)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    _axis(canvas, size);
  }

  void _axis(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: const TextSpan(
        text: '넣는 양 →   노랑 전도도 · 주황 온도 · 점선 중화점',
        style: TextStyle(
          color: Color(0xB3FFF6E4),
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 8);
    tp.paint(canvas, Offset(8, size.height - tp.height));
  }

  @override
  bool shouldRepaint(covariant _TracePainter oldDelegate) => true;
}
