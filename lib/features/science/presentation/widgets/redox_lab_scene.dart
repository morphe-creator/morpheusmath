import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/metal_redox.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class RedoxParticle {
  RedoxParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.metal,
    this.fromStrip = false,
  });

  double x;
  double y;
  double vx;
  double vy;
  LabMetal metal;
  bool fromStrip;
  bool dying = false;
  double fade = 1;
  double age = 0;

  /// -1이면 자유 이동. 0~1이면 표면에서 전자를 받고 붙는 중.
  double handoff = -1;
  /// -1이면 아님. 0~1이면 표면에 닿았다가 튕겨 나감.
  double bounce = -1;
  /// -1이면 아님. 0~1이면 조각에서 용액으로 천천히 나감.
  double leaving = -1;
  double anchorX = 0.5;
  double anchorY = 0.5;
  double contactU = 0;
  double contactSide = 1;
  bool stuck = false;
  bool released = false;
  bool armed = false;

  LabMetalSpec get spec => LabMetalSpec.of(metal);

  bool get exchanging => handoff >= 0 && handoff < 1 && !fromStrip;
}

class RedoxSpark {
  RedoxSpark(this.x, this.y, this.life, {this.reject = false});
  double x;
  double y;
  double life;
  bool reject;
}

/// 왼쪽 비커, 오른쪽은 조각 표면의 느린 자리바꿈 확대.
class RedoxLabScene extends StatelessWidget {
  const RedoxLabScene({
    super.key,
    required this.run,
    required this.particles,
    required this.sparks,
  });

  final RedoxRun run;
  final List<RedoxParticle> particles;
  final List<RedoxSpark> sparks;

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
              painter: _RedoxPainter(
                run: run,
                particles: particles,
                sparks: sparks,
              ),
              child: const SizedBox.expand(),
            ),
            Positioned(
              left: 8,
              top: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _badge(context),
                  const SizedBox(height: 6),
                  _legend(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(BuildContext context) {
    final reacts = run.reacts;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xCC12182C),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (reacts ? const Color(0xFF81C784) : LabChrome.cream)
              .withValues(alpha: 0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
        child: Text(
          reacts ? '자리바꿈' : '반응 없음',
          style: TextStyle(
            color: reacts ? const Color(0xFFA5D6A7) : LabChrome.creamSoft,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _legend(BuildContext context) {
    final ion = run.ionSpec;
    final solid = run.solidSpec;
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
            _legendRow(ion.ionColor, '${ion.ionLabel} 용액'),
            if (run.reacts)
              _legendRow(solid.ionColor, '${solid.ionLabel} 녹아 나옴'),
            if (run.grains.isNotEmpty)
              _legendRow(ion.depositColor, '${ion.nameKo} 석출'),
          ],
        ),
      ),
    );
  }

  Widget _legendRow(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: LabChrome.creamSoft,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}

class _RedoxPainter extends CustomPainter {
  _RedoxPainter({
    required this.run,
    required this.particles,
    required this.sparks,
  });

  final RedoxRun run;
  final List<RedoxParticle> particles;
  final List<RedoxSpark> sparks;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    final layout = _RedoxLayout(size);
    final focusY = _focusY();

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.86, size.width, size.height * 0.14),
      Paint()..color = const Color(0xFF2A2430).withValues(alpha: 0.85),
    );

    _paintBeaker(canvas, layout);
    _paintSolution(canvas, layout);
    _paintStrip(canvas, layout);
    _paintParticles(canvas, layout);
    _paintElectrons(canvas, layout, focusY, zoom: false);
    _paintSparks(canvas, layout);
    _paintLabels(canvas, layout);
    if (layout.showMagnifier) {
      _paintSurfaceFrame(canvas, layout, focusY);
      _paintMagnifier(canvas, layout, focusY);
    }
  }

  double _focusY() {
    for (final p in particles) {
      if (p.exchanging) return p.anchorY;
    }
    for (final p in particles) {
      if (p.leaving >= 0 && p.leaving < 1) return p.anchorY;
    }
    for (final p in particles) {
      if (p.bounce >= 0 && p.bounce < 1) return p.anchorY;
    }
    return 0.5;
  }

  void _paintBeaker(Canvas canvas, _RedoxLayout layout) {
    final b = layout.beaker;
    final path = Path()
      ..moveTo(b.left, b.top)
      ..lineTo(b.left, b.bottom - 12)
      ..quadraticBezierTo(b.left, b.bottom, b.left + 12, b.bottom)
      ..lineTo(b.right - 12, b.bottom)
      ..quadraticBezierTo(b.right, b.bottom, b.right, b.bottom - 12)
      ..lineTo(b.right, b.top);
    canvas.drawPath(
      path,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintSolution(Canvas canvas, _RedoxLayout layout) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(layout.liquid, const Radius.circular(8)),
      Paint()..color = const Color(0x334FC3F7),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(layout.liquid, const Radius.circular(8)),
      Paint()..color = run.solutionTint,
    );
  }

  void _paintStrip(Canvas canvas, _RedoxLayout layout) {
    final s = layout.strip;
    final coreW = math.max(10.0, s.width * run.stripLeft);
    final core = Rect.fromCenter(
      center: s.center,
      width: coreW,
      height: s.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(core, const Radius.circular(4)),
      Paint()..color = run.solidSpec.metalColor,
    );
    final shell = run.grains.fold<double>(0, (m, g) => math.max(m, g.grow));
    if (shell > 0.22 && run.deposit > 0.02) {
      final eased = _easeOut(shell);
      canvas.drawRRect(
        RRect.fromRectAndRadius(core, const Radius.circular(4)),
        Paint()
          ..color = run.ionSpec.depositColor.withValues(
            alpha: (0.16 + 0.5 * run.deposit) * eased,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.4 + 2.2 * run.deposit) * eased,
      );
    }
    _paintGrains(canvas, core, zoom: 1);
  }

  void _paintGrains(Canvas canvas, Rect core, {required double zoom}) {
    final dendritic = run.ionSpec.dendritic;
    final paint = Paint()..color = run.ionSpec.depositColor;
    for (final g in run.grains) {
      final eased = _easeOut(g.grow);
      if (eased < 0.04) continue;
      final y = core.center.dy + g.u * (core.height / 2 - 6);
      final span = (1.5 + g.size * 4.6) * eased * (zoom > 1.2 ? 1.15 : 1.0);
      final x = core.center.dx + g.side * (core.width / 2 + span * 0.32);
      if (dendritic) {
        final tip = Offset(x + g.side * span, y + g.u * 1.6 * eased);
        canvas.drawLine(
          Offset(x, y),
          tip,
          Paint()
            ..color = run.ionSpec.depositColor.withValues(alpha: 0.35 + 0.65 * eased)
            ..strokeWidth = (1.1 + g.size * eased) * (zoom > 1.2 ? 1.25 : 1)
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(tip, (1.1 + g.size * 0.55) * eased, paint);
      } else {
        canvas.drawCircle(
          Offset(x, y),
          (1.15 + g.size * 1.35) * eased * (zoom > 1.2 ? 1.2 : 1),
          paint,
        );
      }
    }
  }

  void _paintParticles(Canvas canvas, _RedoxLayout layout) {
    final box = layout.liquid.deflate(8);
    if (box.width < 4 || box.height < 4) return;
    for (final p in particles) {
      if (p.fade <= 0.02) continue;
      final o = Offset(
        box.left + p.x.clamp(0.0, 1.0) * box.width,
        box.top + p.y.clamp(0.0, 1.0) * box.height,
      );
      _paintIon(canvas, p, o, (p.fromStrip ? 5.6 : 5.1) * (0.55 + 0.45 * p.fade));
    }
  }

  void _paintIon(Canvas canvas, RedoxParticle p, Offset o, double r) {
    final fill = p.dying
        ? Color.lerp(Colors.white, p.spec.ionColor, p.fade)!.withValues(alpha: p.fade)
        : p.spec.ionColor.withValues(alpha: 0.72 + 0.28 * p.fade);
    final sp = math.sqrt(p.vx * p.vx + p.vy * p.vy);
    if (sp > 0.08 && !p.dying && p.handoff < 0 && p.leaving < 0) {
      final ux = p.vx / sp;
      final uy = p.vy / sp;
      canvas.drawLine(
        o,
        o.translate(-ux * (8 + sp * 12), -uy * (8 + sp * 12)),
        Paint()
          ..color = fill.withValues(alpha: 0.28 * p.fade)
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(o, r, Paint()..color = fill);
    canvas.drawCircle(
      o,
      r,
      Paint()
        ..color = _ionStroke(p.spec.ionColor).withValues(alpha: 0.7 * p.fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = p.fromStrip ? 1.5 : 1.05,
    );
    if (p.fade > 0.45 && r > 3.4) {
      final mark = p.spec.charge >= 3
          ? '3+'
          : (p.spec.charge == 1 ? '+' : '2+');
      final tp = TextPainter(
        text: TextSpan(
          text: mark,
          style: TextStyle(
            color: _ionStroke(p.spec.ionColor).withValues(alpha: 0.95 * p.fade),
            fontSize: p.spec.charge >= 3 ? 7 : 8,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, o.translate(-tp.width / 2, -tp.height / 2));
    }
  }

  void _paintElectrons(
    Canvas canvas,
    _RedoxLayout layout,
    double focusY, {
    required bool zoom,
  }) {
    if (!run.reacts) return;
    final charge = run.ionSpec.charge;
    for (final p in particles) {
      if (!p.exchanging || p.handoff > 0.46) continue;
      final end = zoom
          ? layout.zoomParticleOffset(p.x, p.y, focusY)
          : layout.world(p.x, p.y);
      final start = zoom
          ? layout.zoomParticleOffset(
              0.5 + p.contactSide * 0.03,
              p.anchorY,
              focusY,
            )
          : layout.world(0.5 + p.contactSide * 0.04, p.anchorY);
      for (var i = 0; i < charge; i++) {
        final a = 0.02 + i * 0.07;
        final b = 0.26 + i * 0.05;
        if (p.handoff < a || p.handoff > b + 0.05) continue;
        final u = ((p.handoff - a) / (b - a)).clamp(0.0, 1.0);
        final e = _easeInOut(u);
        final pos = Offset(
          start.dx + (end.dx - start.dx) * e,
          start.dy + (end.dy - start.dy) * e,
        );
        final fade = u < 0.12 ? u / 0.12 : (1 - (u - 0.85).clamp(0.0, 1.0) / 0.15);
        final r = (zoom ? 3.1 : 1.7) * (0.7 + 0.3 * fade);
        canvas.drawCircle(
          pos,
          r + 1.4,
          Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.22 * fade),
        );
        canvas.drawCircle(
          pos,
          r,
          Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.92 * fade),
        );
        canvas.drawCircle(
          pos,
          r * 0.42,
          Paint()..color = Colors.white.withValues(alpha: 0.9 * fade),
        );
      }
    }
  }

  void _paintSparks(Canvas canvas, _RedoxLayout layout) {
    final box = layout.liquid.deflate(8);
    for (final s in sparks) {
      final o = Offset(
        box.left + s.x * box.width,
        box.top + s.y * box.height,
      );
      final color = s.reject
          ? const Color(0xFFB0BEC5).withValues(alpha: 0.45 * s.life)
          : const Color(0xFFFFF59D).withValues(alpha: 0.55 * s.life);
      canvas.drawCircle(o, (s.reject ? 4.2 : 5.5) * s.life, Paint()..color = color);
    }
  }

  void _paintLabels(Canvas canvas, _RedoxLayout layout) {
    final b = layout.beaker;
    _text(
      canvas,
      '${run.solidSpec.nameKo} 조각  ${run.solidSpec.symbol}',
      Offset(b.left + 6, b.bottom + 6),
      run.solidSpec.metalColor,
    );
    _text(
      canvas,
      '용액  ${run.ionSpec.ionLabel}',
      Offset(b.left + 6, layout.liquid.top - 16),
      run.ionSpec.ionColor,
    );
    if (run.grains.isNotEmpty) {
      _text(
        canvas,
        '${run.ionSpec.nameKo} 석출',
        Offset(b.left + 6, math.min(layout.liquid.top - 2, b.bottom - 4)),
        run.ionSpec.depositColor,
      );
    }
  }

  void _paintSurfaceFrame(Canvas canvas, _RedoxLayout layout, double focusY) {
    final zone = layout.surfaceZone(focusY);
    _dashedRect(
      canvas,
      zone.inflate(3),
      LabChrome.cream.withValues(alpha: 0.32),
    );
    final mag = layout.magnifierCenter;
    final r = layout.magnifierRadius;
    final wedge = Path()
      ..moveTo(zone.right, zone.top + 3)
      ..lineTo(mag.dx - r * 0.78, mag.dy - r * 0.42)
      ..lineTo(mag.dx - r * 0.78, mag.dy + r * 0.42)
      ..lineTo(zone.right, zone.bottom - 3)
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

  void _paintMagnifier(Canvas canvas, _RedoxLayout layout, double focusY) {
    final mag = layout.magnifierCenter;
    final radius = layout.magnifierRadius;
    final lens = Rect.fromCircle(center: mag, radius: radius);
    final reacting = run.running && run.reacts;

    canvas.drawCircle(
      mag.translate(2.5, 3.5),
      radius,
      Paint()..color = const Color(0x66000000),
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(lens));
    _paintZoomInterior(canvas, layout, lens, focusY);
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
        ..color = (reacting ? const Color(0xFFFFE082) : LabChrome.cream)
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

    final caption = TextPainter(
      text: TextSpan(
        text: _magnifierCaption(),
        style: const TextStyle(
          color: LabChrome.creamSoft,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final capY = mag.dy + radius + 6;
    final y = capY + caption.height > layout.size.height - 4
        ? mag.dy - radius - caption.height - 4
        : capY;
    caption.paint(canvas, Offset(mag.dx - caption.width / 2, y));
  }

  String _magnifierCaption() {
    if (run.running && run.reacts) return '표면 · 느린 자리바꿈';
    if (run.running && !run.reacts) return '반응 없음';
    return '조각 표면';
  }

  void _paintZoomInterior(
    Canvas canvas,
    _RedoxLayout layout,
    Rect lens,
    double focusY,
  ) {
    final mag = layout.magnifierCenter;
    final radius = layout.magnifierRadius;
    canvas.drawRect(lens, Paint()..color = const Color(0xFF14202A));

    final tint = run.solutionTint;
    final wash = tint.a < 0.02
        ? const Color(0x334FC3F7)
        : tint.withValues(alpha: (0.22 + tint.a).clamp(0.18, 0.5));
    canvas.drawRect(lens.inflate(4), Paint()..color = wash);

    final plate = Rect.fromCenter(
      center: mag,
      width: radius * 0.30,
      height: radius * 1.72,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plate, const Radius.circular(5)),
      Paint()..color = run.solidSpec.metalColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(plate.deflate(2.2), const Radius.circular(4)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    final surfaceY = layout.zoomSurfaceY;
    canvas.drawLine(
      Offset(mag.dx - radius * 0.92, surfaceY),
      Offset(mag.dx + radius * 0.92, surfaceY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..strokeWidth = 1,
    );

    _paintZoomGrains(canvas, layout, focusY, plate);
    _paintZoomParticles(canvas, layout, mag, radius, focusY);
    _paintElectrons(canvas, layout, focusY, zoom: true);
  }

  void _paintZoomGrains(
    Canvas canvas,
    _RedoxLayout layout,
    double focusY,
    Rect plate,
  ) {
    final dendritic = run.ionSpec.dendritic;
    final paint = Paint()..color = run.ionSpec.depositColor;
    for (final g in run.grains) {
      final eased = _easeOut(g.grow);
      if (eased < 0.03) continue;
      final ny = (0.5 + g.u * 0.28).clamp(0.08, 0.92);
      final nx = 0.5 + g.side * 0.102;
      final z = layout.zoomParticleOffset(nx, ny, focusY);
      if ((z - layout.magnifierCenter).distance > layout.magnifierRadius + 8) {
        continue;
      }
      final span = (3.2 + g.size * 9.0) * eased;
      final tipX = z.dx + g.side * span * 0.55;
      if (dendritic) {
        canvas.drawLine(
          Offset(z.dx - g.side * 2, z.dy),
          Offset(tipX, z.dy + g.u * 2.2 * eased),
          Paint()
            ..color = run.ionSpec.depositColor.withValues(alpha: 0.4 + 0.6 * eased)
            ..strokeWidth = 1.6 + 2.2 * eased
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(Offset(tipX, z.dy), 1.6 + 2.4 * eased, paint);
      } else {
        canvas.drawCircle(Offset(z.dx + g.side * 2.2 * eased, z.dy), span * 0.42, paint);
      }
    }
    if (run.grains.isEmpty) {
      canvas.drawLine(
        Offset(plate.left, plate.top + 6),
        Offset(plate.left, plate.bottom - 6),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.12)
          ..strokeWidth = 1,
      );
    }
  }

  void _paintZoomParticles(
    Canvas canvas,
    _RedoxLayout layout,
    Offset mag,
    double radius,
    double focusY,
  ) {
    final s = layout.zoomScale;
    for (final p in particles) {
      if (p.fade <= 0.02) continue;
      final near = (p.x - 0.5).abs() < 0.34 ||
          p.exchanging ||
          p.bounce >= 0 ||
          (p.leaving >= 0 && p.leaving < 1);
      if (!near) continue;
      final z = layout.zoomParticleOffset(p.x, p.y, focusY);
      if ((z - mag).distance > radius + 6) continue;
      final zr = ((p.fromStrip ? 5.4 : 5.0) * s * 0.62 * (0.7 + 0.3 * p.fade))
          .clamp(7.0, 16.0);
      final color = p.dying
          ? Color.lerp(Colors.white, p.spec.ionColor, p.fade)!
              .withValues(alpha: p.fade)
          : p.spec.ionColor.withValues(alpha: 0.78 + 0.22 * p.fade);
      canvas.drawCircle(z, zr, Paint()..color = color);
      canvas.drawCircle(
        z,
        zr,
        Paint()
          ..color = _ionStroke(p.spec.ionColor).withValues(alpha: 0.75 * p.fade)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      if (p.fade > 0.4) {
        final tp = TextPainter(
          text: TextSpan(
            text: p.spec.ionLabel,
            style: TextStyle(
              color: _ionStroke(p.spec.ionColor).withValues(alpha: 0.95 * p.fade),
              fontSize: (zr * 0.62).clamp(8.0, 11.0),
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

  Color _ionStroke(Color fill) {
    return fill.computeLuminance() > 0.55
        ? const Color(0xFF37474F)
        : Colors.white;
  }

  void _text(Canvas canvas, String text, Offset o, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _RedoxPainter oldDelegate) => true;
}

double _easeOut(double t) {
  final u = t.clamp(0.0, 1.0);
  final inv = 1 - u;
  return 1 - inv * inv * inv;
}

double _easeInOut(double t) {
  final u = t.clamp(0.0, 1.0);
  if (u < 0.5) return 4 * u * u * u;
  final v = -2 * u + 2;
  return 1 - (v * v * v) / 2;
}

/// 왼쪽 실험대, 오른쪽은 조각 표면의 느린 자리바꿈 확대 원.
class _RedoxLayout {
  _RedoxLayout(this.size);

  final Size size;

  Rect get beaker {
    final benchW = size.width * 0.56;
    final w = math.min(benchW * 0.78, 210.0);
    final h = size.height * 0.56;
    final left = math.max(8.0, (benchW - w) * 0.22);
    final top = size.height * 0.18;
    return Rect.fromLTWH(left, top, w, h);
  }

  Rect get liquid {
    final b = beaker;
    return Rect.fromLTRB(
      b.left + 7,
      b.top + b.height * 0.20,
      b.right - 7,
      b.bottom - 7,
    );
  }

  Rect get strip {
    final l = liquid;
    return Rect.fromCenter(
      center: Offset(l.center.dx, l.center.dy),
      width: l.width * 0.16,
      height: l.height * 0.72,
    );
  }

  Offset get magnifierCenter {
    final leftBound = math.max(beaker.right + 16, size.width * 0.58);
    final rightBound = size.width - 12;
    return Offset((leftBound + rightBound) / 2, size.height * 0.46);
  }

  double get magnifierRadius {
    final leftBound = math.max(beaker.right + 16, size.width * 0.58);
    final rightBound = size.width - 12;
    final availW = ((rightBound - leftBound) / 2) - 2;
    final availH = size.height * 0.34;
    return math.min(availW, availH).clamp(34.0, 128.0);
  }

  bool get showMagnifier => size.width >= 230 && magnifierRadius >= 38;

  double get zoomScale => (magnifierRadius / 48).clamp(2.0, 3.4);

  /// 확대 원 안에서 지금 보는 표면 높이. 전자가 이 줄에서 이온으로 간다.
  double get zoomSurfaceY => magnifierCenter.dy;

  Rect surfaceZone(double focusY) {
    final s = strip;
    final box = liquid.deflate(8);
    final y = box.top + focusY.clamp(0.12, 0.88) * box.height;
    final h = math.min(s.height * 0.34, 46.0);
    return Rect.fromCenter(
      center: Offset(s.center.dx, y.clamp(s.top + h / 2, s.bottom - h / 2)),
      width: s.width + 10,
      height: h,
    );
  }

  Offset world(double nx, double ny) {
    final box = liquid.deflate(8);
    return Offset(
      box.left + nx.clamp(0.0, 1.0) * box.width,
      box.top + ny.clamp(0.0, 1.0) * box.height,
    );
  }

  /// 조각 근처 이온을 확대 원 안에 크게 옮긴다.
  Offset zoomParticleOffset(double nx, double ny, [double focusY = 0.5]) {
    final mag = magnifierCenter;
    final r = magnifierRadius;
    final x = mag.dx + (nx - 0.5) * r * 2.85;
    final y = mag.dy + (ny - focusY) * r * 2.55;
    return Offset(x, y);
  }
}
