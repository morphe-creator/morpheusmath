import 'dart:math';

import 'package:flutter/material.dart';

class RunningPracticeAnimation extends StatefulWidget {
  const RunningPracticeAnimation({super.key, this.size = 120});

  final double size;

  @override
  State<RunningPracticeAnimation> createState() =>
      _RunningPracticeAnimationState();
}

class _RunningPracticeAnimationState extends State<RunningPracticeAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size(widget.size * 1.35, widget.size),
          painter: _RunningPracticePainter(progress: _controller.value),
        );
      },
    );
  }
}

class _RunningPracticePainter extends CustomPainter {
  const _RunningPracticePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final groundY = h * 0.78;
    final cx = w * 0.52;
    final bob = sin(progress * pi * 2) * h * 0.035;
    final stride = sin(progress * pi * 2);

    final trackPaint = Paint()
      ..color = const Color(0xFFFFF59D).withValues(alpha: 0.65)
      ..strokeWidth = h * 0.025
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.1, groundY),
      Offset(w * 0.92, groundY),
      trackPaint,
    );
    canvas.drawLine(
      Offset(w * 0.18, groundY + h * 0.09),
      Offset(w * 0.84, groundY + h * 0.09),
      trackPaint..color = const Color(0xFFFFCC80).withValues(alpha: 0.55),
    );

    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, groundY + h * 0.06),
        width: w * 0.32,
        height: h * 0.07,
      ),
      shadowPaint,
    );

    final bodyY = groundY - h * 0.3 + bob;
    final bodyPaint = Paint()..color = const Color(0xFFFF8A80);
    final accentPaint = Paint()..color = const Color(0xFFFFF176);
    final limbPaint = Paint()
      ..color = const Color(0xFFFFAB91)
      ..strokeWidth = h * 0.045
      ..strokeCap = StrokeCap.round;
    final shoePaint = Paint()
      ..color = const Color(0xFF5C6BC0)
      ..strokeWidth = h * 0.04
      ..strokeCap = StrokeCap.round;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, bodyY + h * 0.05),
          width: w * 0.18,
          height: h * 0.28,
        ),
        Radius.circular(h * 0.08),
      ),
      bodyPaint,
    );
    canvas.drawCircle(Offset(cx, bodyY - h * 0.13), h * 0.11, bodyPaint);
    canvas.drawCircle(
      Offset(cx - w * 0.035, bodyY - h * 0.15),
      h * 0.018,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(cx + w * 0.035, bodyY - h * 0.15),
      h * 0.018,
      Paint()..color = Colors.white,
    );

    canvas.drawLine(
      Offset(cx - w * 0.055, bodyY - h * 0.01),
      Offset(cx - w * 0.2, bodyY + h * 0.08 + stride * h * 0.08),
      limbPaint,
    );
    canvas.drawLine(
      Offset(cx + w * 0.055, bodyY - h * 0.01),
      Offset(cx + w * 0.18, bodyY - h * 0.02 - stride * h * 0.08),
      limbPaint,
    );

    final leftKnee = Offset(
      cx - w * 0.08,
      bodyY + h * 0.23 + stride * h * 0.06,
    );
    final rightKnee = Offset(
      cx + w * 0.08,
      bodyY + h * 0.23 - stride * h * 0.06,
    );
    canvas.drawLine(
      Offset(cx - w * 0.04, bodyY + h * 0.18),
      leftKnee,
      limbPaint,
    );
    canvas.drawLine(
      leftKnee,
      Offset(cx - w * 0.2, groundY - stride * h * 0.04),
      shoePaint,
    );
    canvas.drawLine(
      Offset(cx + w * 0.04, bodyY + h * 0.18),
      rightKnee,
      limbPaint,
    );
    canvas.drawLine(
      rightKnee,
      Offset(cx + w * 0.18, groundY + stride * h * 0.04),
      shoePaint,
    );

    final flagPaint = Paint()..color = const Color(0xFF81D4FA);
    canvas.drawLine(
      Offset(w * 0.18, groundY),
      Offset(w * 0.18, groundY - h * 0.32),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.8)
        ..strokeWidth = h * 0.018,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.18, groundY - h * 0.32)
        ..lineTo(w * 0.33, groundY - h * 0.27)
        ..lineTo(w * 0.18, groundY - h * 0.22)
        ..close(),
      flagPaint,
    );
    canvas.drawCircle(Offset(w * 0.72, h * 0.18), h * 0.035, accentPaint);
    canvas.drawCircle(Offset(w * 0.82, h * 0.26), h * 0.022, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _RunningPracticePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
