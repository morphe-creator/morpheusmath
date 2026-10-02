import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/electric_lab.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_actor.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class ElectricLabScene extends StatelessWidget {
  const ElectricLabScene({
    super.key,
    required this.run,
    this.pose = LabActorPose.idle,
  });

  final ElectricLabRun run;
  final LabActorPose pose;

  @override
  Widget build(BuildContext context) {
    // Closed-path circuit: no 흑설 actor — she sat awkwardly on the loop.
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _ElectricPainter(run: run),
              child: const SizedBox.expand(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElectricPainter extends CustomPainter {
  _ElectricPainter({required this.run});
  final ElectricLabRun run;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    switch (run.mode) {
      case ElectricMode.charge:
        _charge(canvas, size);
      case ElectricMode.circuit:
        _circuit(canvas, size);
      case ElectricMode.magnet:
        _magnet(canvas, size);
    }
  }

  void _label(Canvas canvas, String text, Offset o, {Color? color}) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color ?? LabChrome.creamSoft,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  Color _signColor(ChargeSign s) => switch (s) {
        ChargeSign.none => const Color(0xFF90A4AE),
        ChargeSign.plus => const Color(0xFFFF8A65),
        ChargeSign.minus => const Color(0xFF4FC3F7),
      };

  void _charge(Canvas canvas, Size size) {
    final cy = size.height * 0.48;
    final mid = size.width * 0.5;
    final span = size.width * 0.16 + run.gap * size.width * 0.42;
    _ball(canvas, Offset(mid - span, cy), run.left);
    _ball(canvas, Offset(mid + span, cy), run.right);
    final msg = !run.chargeUnlocked
        ? '대기 · 실험시작 전'
        : (run.repel
            ? '같은 부호 · 민다'
            : (run.attract
                ? (run.chargeContacted ? '접촉 후 평형 분배' : '다른 부호 · 당긴다')
                : '중성 · 힘 약함'));
    _label(canvas, msg, const Offset(16, 12));
    _label(
      canvas,
      'F = ${run.forceLabel}',
      const Offset(16, 30),
      color: const Color(0xFFFFE082),
    );
  }

  void _ball(Canvas canvas, Offset c, ChargeSign sign) {
    canvas.drawCircle(c, 28, Paint()..color = _signColor(sign).withValues(alpha: 0.85));
    final mark = switch (sign) {
      ChargeSign.none => '0',
      ChargeSign.plus => '+',
      ChargeSign.minus => '−',
    };
    _label(canvas, mark, c.translate(-6, -8), color: Colors.white);
  }

  Color get _wireColor => switch (run.wireKind) {
        WireKind.copper => const Color(0xFFE07A3D),
        WireKind.iron => const Color(0xFFB0BEC5),
        WireKind.nichrome => const Color(0xFF8D6E63),
      };

  void _circuit(Canvas canvas, Size size) {
    final box = Rect.fromLTWH(18, 38, size.width - 36, size.height - 64);
    if (box.width < 80 || box.height < 80) return;
    final l = box.left;
    final r = box.right;
    final t = box.top;
    final b = box.bottom;
    final midY = box.center.dy;
    final focus = run.circuitFocus;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(8, size.height - 22, size.width - 16, 14),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF4E342E).withValues(alpha: 0.55),
    );

    final wire = Paint()
      ..color = const Color(0xFFD7CCC8)
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawLine(Offset(l, midY - 20), Offset(l, t), wire);
    canvas.drawLine(Offset(l, t), Offset(r, t), wire);
    canvas.drawLine(Offset(r, t), Offset(r, midY - 22), wire);
    canvas.drawLine(Offset(r, midY + 22), Offset(r, b), wire);
    canvas.drawLine(Offset(l, b), Offset(l, midY + 20), wire);

    _sampleWire(canvas, Offset(l + 28, b), Offset(r - 28, b));
    _battery(canvas, Offset(l, midY), highlight: focus == CircuitFocus.voltage);
    _bulb(canvas, Offset(box.center.dx, t));
    _switch(canvas, Offset(r, midY), highlight: focus == CircuitFocus.path);
    _ammeter(canvas, Offset(l + box.width * 0.22, t));
    _voltmeter(canvas, Offset(l + 48, midY));

    if (run.closed && run.current > 0.02) {
      final path = Path()
        ..moveTo(l, midY)
        ..lineTo(l, t)
        ..lineTo(r, t)
        ..lineTo(r, b)
        ..lineTo(l, b)
        ..lineTo(l, midY);
      final metric = path.computeMetrics().first;
      final glow = 3.0 + run.current * 1.6;
      for (final p in run.flow) {
        final tan = metric.getTangentForOffset(metric.length * p.u);
        if (tan == null) continue;
        canvas.drawCircle(
          tan.position,
          glow,
          Paint()..color = const Color(0xFF4FC3F7).withValues(alpha: 0.9),
        );
      }
    }

    _label(
      canvas,
      run.closed
          ? '전류 ${run.currentLabel}  ·  전구 ${run.bulbFeel}'
          : '스위치 꺼짐  ·  전류 0 A',
      const Offset(12, 8),
    );
  }

  void _sampleWire(Canvas canvas, Offset a, Offset b) {
    final focus = run.circuitFocus == CircuitFocus.resistance;
    final u = ((run.wireLength - ElectricLabRun.lengthMin) /
            (ElectricLabRun.lengthMax - ElectricLabRun.lengthMin))
        .clamp(0.0, 1.0);
    final sag = 10.0 + u * 36;
    final turns = 3 + (u * 7).round();
    final stroke = 2.4 + run.wireArea * 5.2;
    final paint = Paint()
      ..color = _wireColor
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    if (focus) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(a.dx - 10, a.dy - sag - 14, b.dx + 10, a.dy + 16),
          const Radius.circular(8),
        ),
        Paint()..color = _wireColor.withValues(alpha: 0.16),
      );
    }
    final path = Path()..moveTo(a.dx, a.dy);
    final span = b.dx - a.dx;
    for (var i = 0; i < turns; i++) {
      final t1 = (i + 0.5) / turns;
      final t2 = (i + 1) / turns;
      path.lineTo(a.dx + span * t1, a.dy + sag);
      path.lineTo(a.dx + span * t2, a.dy);
    }
    canvas.drawPath(path, paint);
    canvas.drawLine(Offset(a.dx - 18, a.dy), a, paint);
    canvas.drawLine(b, Offset(b.dx + 18, b.dy), paint);
    _label(
      canvas,
      '도선 · ${run.wireKindKo}',
      Offset((a.dx + b.dx) / 2 - 36, a.dy + sag + 6),
      color: _wireColor,
    );
  }

  void _ammeter(Canvas canvas, Offset c) {
    canvas.drawCircle(c, 16, Paint()..color = const Color(0xFF1B2A4A));
    canvas.drawCircle(
      c,
      16,
      Paint()
        ..color = const Color(0xFF80CBC4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    _label(canvas, 'A', c.translate(-6, -9), color: const Color(0xFF80CBC4));
    _label(
      canvas,
      run.currentLabel,
      c.translate(-18, 18),
      color: const Color(0xFF80CBC4),
    );
  }

  void _voltmeter(Canvas canvas, Offset c) {
    canvas.drawCircle(c, 16, Paint()..color = const Color(0xFF1B2A4A));
    canvas.drawCircle(
      c,
      16,
      Paint()
        ..color = const Color(0xFFFFD54F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    _label(canvas, 'V', c.translate(-6, -9), color: const Color(0xFFFFD54F));
    _label(
      canvas,
      run.voltageLabel,
      c.translate(-18, 18),
      color: const Color(0xFFFFD54F),
    );
  }

  void _battery(Canvas canvas, Offset c, {required bool highlight}) {
    final u = ((run.voltage - ElectricLabRun.voltMin) /
            (ElectricLabRun.voltMax - ElectricLabRun.voltMin))
        .clamp(0.0, 1.0);
    if (highlight) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: 52, height: 70 + u * 16),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFFFFD54F).withValues(alpha: 0.16),
      );
    }
    final cells = 1 + (u * 2).round();
    final h = 12.0 + u * 10;
    var x = c.dx - 8;
    for (var i = 0; i < cells; i++) {
      final thick = i == cells - 1;
      canvas.drawLine(
        Offset(x, c.dy - (thick ? h : h * 0.62)),
        Offset(x, c.dy + (thick ? h : h * 0.62)),
        Paint()
          ..color = const Color(0xFFFFD54F)
          ..strokeWidth = thick ? 5.0 : 2.4,
      );
      x += thick ? 9 : 7;
    }
    _label(canvas, '전지', Offset(c.dx - 16, c.dy + 28), color: const Color(0xFFFFD54F));
  }

  void _bulb(Canvas canvas, Offset o) {
    final glow = run.closed ? run.brightness : 0.0;
    canvas.drawCircle(
      o,
      28,
      Paint()..color = const Color(0xFFFFF176).withValues(alpha: 0.14 + 0.55 * glow),
    );
    canvas.drawCircle(
      o,
      18,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF455A64),
          const Color(0xFFFFF176),
          glow,
        )!,
    );
    // Filament hint so the bulb stays visible even when dim.
    canvas.drawLine(
      o.translate(-5, -2),
      o.translate(5, -2),
      Paint()
        ..color = Color.lerp(const Color(0xFF90A4AE), const Color(0xFFFFF59D), glow)!
        ..strokeWidth = 1.6,
    );
    canvas.drawRect(
      Rect.fromCenter(center: o.translate(0, 20), width: 12, height: 10),
      Paint()..color = const Color(0xFF90A4AE),
    );
    _label(
      canvas,
      '전구 · ${run.bulbFeel}',
      o.translate(-28, 28),
      color: const Color(0xFF4FC3F7),
    );
  }

  void _switch(Canvas canvas, Offset c, {required bool highlight}) {
    if (highlight) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: c, width: 46, height: 78),
          const Radius.circular(8),
        ),
        Paint()..color = LabChrome.teal.withValues(alpha: 0.16),
      );
    }
    canvas.drawCircle(
      Offset(c.dx, c.dy - 18),
      6,
      Paint()..color = LabChrome.creamSoft,
    );
    canvas.drawCircle(
      Offset(c.dx, c.dy + 18),
      6,
      Paint()..color = LabChrome.creamSoft,
    );
    final lever = Paint()
      ..color = run.closed ? LabChrome.teal : const Color(0xFFFF8A65)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    if (run.closed) {
      canvas.drawLine(
        Offset(c.dx, c.dy - 18),
        Offset(c.dx, c.dy + 18),
        lever,
      );
    } else {
      canvas.drawLine(
        Offset(c.dx, c.dy + 18),
        Offset(c.dx + 20, c.dy - 12),
        lever,
      );
    }
    _label(
      canvas,
      run.closed ? '스위치 켜짐' : '스위치 꺼짐',
      Offset(c.dx - 38, c.dy + 32),
      color: run.closed ? LabChrome.teal : const Color(0xFFFF8A65),
    );
  }

  void _magnet(Canvas canvas, Size size) {
    if (run.induction == InductionKind.drop) {
      _dropMagnet(canvas, size);
    } else {
      _spinMagnet(canvas, size);
    }
  }

  void _coil(Canvas canvas, Offset c, {required double w, required double h}) {
    final glow = run.inducedI.abs().clamp(0.0, 1.6) / 1.6;
    for (var i = 0; i < 7; i++) {
      final y = c.dy - h / 2 + 8 + i * ((h - 16) / 6);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(c.dx, y), width: w, height: 13),
        Paint()
          ..color = Color.lerp(
            const Color(0xFFFFB74D),
            const Color(0xFF80DEEA),
            glow,
          )!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
  }

  void _barMagnet(Canvas canvas, Offset c, double angle, double len) {
    final dx = math.cos(angle) * len / 2;
    final dy = math.sin(angle) * len / 2;
    final a = Offset(c.dx - dx, c.dy - dy);
    final b = Offset(c.dx + dx, c.dy + dy);
    canvas.drawLine(
      a,
      c,
      Paint()
        ..color = const Color(0xFFE53935)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      c,
      b,
      Paint()
        ..color = const Color(0xFF1E88E5)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    _label(canvas, 'N', a.translate(-8, -16), color: const Color(0xFFFF8A80));
    _label(canvas, 'S', b.translate(-6, -16), color: const Color(0xFF90CAF9));
  }

  void _dropMagnet(Canvas canvas, Size size) {
    final cx = size.width * 0.42;
    final coil = Offset(cx, size.height * ElectricLabRun.coilY);
    _coil(canvas, coil, w: 72, h: 96);
    final my = size.height * run.magnetY;
    _barMagnet(canvas, Offset(cx, my), math.pi / 2, 46);
    _label(
      canvas,
      run.running
          ? '슬로우로 떨어진다 · 코일을 지날 때 전류가 생겼다 사라진다'
          : (run.dropDone
              ? '지나갔다. 들어갈 때와 나올 때 부호가 반대다'
              : '자석을 코일 위로 떨어뜨린다'),
      Offset(10, 10),
    );
  }

  void _spinMagnet(Canvas canvas, Size size) {
    final c = Offset(size.width * 0.42, size.height * 0.48);
    _coil(canvas, c, w: 88, h: 88);
    _barMagnet(canvas, c, run.magnetAngle, 54);
    _label(
      canvas,
      '회전 ${run.rpm.round()} rpm · 유도전류 ${run.spinAmp.toStringAsFixed(2)}',
      Offset(10, 10),
    );
  }

  @override
  bool shouldRepaint(covariant _ElectricPainter oldDelegate) => true;
}
