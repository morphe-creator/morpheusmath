import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/electric_lab.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class ElectricInductionGraphs extends StatelessWidget {
  const ElectricInductionGraphs({super.key, required this.run});

  final ElectricLabRun run;

  @override
  Widget build(BuildContext context) {
    final drop = run.induction == InductionKind.drop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          drop ? '슬로우 · 유도전압 · 유도전류' : 'rpm에 따른 유도전류',
          style: LabChrome.titleStyle(context).copyWith(fontSize: 14),
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: drop ? 148 : 168,
          child: CustomPaint(
            painter: _InductionGraphPainter(run: run),
            child: const SizedBox.expand(),
          ),
        ),
      ],
    );
  }
}

class _InductionGraphPainter extends CustomPainter {
  _InductionGraphPainter({required this.run});
  final ElectricLabRun run;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    if (run.induction == InductionKind.drop) {
      _drop(canvas, size);
    } else {
      _rpm(canvas, size);
    }
  }

  void _frame(Canvas canvas, Rect box) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(box, const Radius.circular(6)),
      Paint()..color = LabChrome.navy.withValues(alpha: 0.45),
    );
    canvas.drawLine(
      Offset(box.left, box.center.dy),
      Offset(box.right, box.center.dy),
      Paint()..color = LabChrome.cream.withValues(alpha: 0.22),
    );
  }

  void _drop(Canvas canvas, Size size) {
    final top = Rect.fromLTWH(8, 4, size.width - 16, size.height * 0.46);
    final bot = Rect.fromLTWH(
      8,
      size.height * 0.52,
      size.width - 16,
      size.height * 0.46,
    );
    _trace(canvas, top, voltage: true);
    _trace(canvas, bot, voltage: false);
    _caption(canvas, '노랑 전압  V', Offset(12, 6), const Color(0xFFFFF59D));
    _caption(
      canvas,
      '청록 전류  I',
      Offset(12, size.height * 0.52 + 2),
      const Color(0xFF80DEEA),
    );
  }

  void _trace(Canvas canvas, Rect box, {required bool voltage}) {
    _frame(canvas, box);
    final samples = run.traces;
    if (samples.length < 2) return;
    var maxAbs = 0.2;
    for (final s in samples) {
      final v = voltage ? s.voltage.abs() : s.current.abs();
      if (v > maxAbs) maxAbs = v;
    }
    maxAbs *= 1.15;
    final t0 = samples.first.t;
    final t1 = math.max(samples.last.t, t0 + 0.4);
    final path = Path();
    for (var i = 0; i < samples.length; i++) {
      final s = samples[i];
      final x = box.left + ((s.t - t0) / (t1 - t0)).clamp(0.0, 1.0) * box.width;
      final val = voltage ? s.voltage : s.current;
      final y = box.center.dy - (val / maxAbs) * (box.height * 0.42);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = voltage ? const Color(0xFFFFF59D) : const Color(0xFF80DEEA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  void _rpm(Canvas canvas, Size size) {
    final wave = Rect.fromLTWH(8, 4, size.width - 16, size.height * 0.42);
    final plot = Rect.fromLTWH(
      8,
      size.height * 0.50,
      size.width - 16,
      size.height * 0.46,
    );
    _trace(canvas, wave, voltage: false);
    _caption(canvas, '지금 전류  I(t)', Offset(12, 6), const Color(0xFF80DEEA));
    _frame(canvas, plot);
    _caption(
      canvas,
      '가로 rpm · 세로 유도전류 크기',
      Offset(12, plot.top + 2),
      LabChrome.creamSoft,
    );
    final pts = run.rpmCurve;
    if (pts.length >= 2) {
      var maxA = 0.2;
      for (final p in pts) {
        if (p.amp > maxA) maxA = p.amp;
      }
      maxA *= 1.12;
      final path = Path();
      for (var i = 0; i < pts.length; i++) {
        final p = pts[i];
        final x = plot.left +
            ((p.rpm - ElectricLabRun.rpmMin) /
                    (ElectricLabRun.rpmMax - ElectricLabRun.rpmMin))
                .clamp(0.0, 1.0) *
                plot.width;
        final y = plot.bottom - 8 - (p.amp / maxA) * (plot.height - 22);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = const Color(0xFFFFB74D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
    var maxA = 0.2;
    for (final p in pts) {
      if (p.amp > maxA) maxA = p.amp;
    }
    maxA *= 1.12;
    final mx = plot.left +
        ((run.rpm - ElectricLabRun.rpmMin) /
                (ElectricLabRun.rpmMax - ElectricLabRun.rpmMin))
            .clamp(0.0, 1.0) *
            plot.width;
    final my = plot.bottom - 8 - (run.spinAmp / maxA) * (plot.height - 22);
    canvas.drawCircle(
      Offset(mx, my),
      5,
      Paint()..color = const Color(0xFFFF8A65),
    );
  }

  void _caption(Canvas canvas, String text, Offset o, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _InductionGraphPainter oldDelegate) => true;
}
