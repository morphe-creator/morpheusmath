import 'dart:math';

import 'package:flutter/material.dart';

/// 인트로용 모르페우스 달리기 간단 애니메이션.
class RunningAnimation extends StatefulWidget {
  const RunningAnimation({super.key, this.size = 160});

  final double size;

  @override
  State<RunningAnimation> createState() => _RunningAnimationState();
}

class _RunningAnimationState extends State<RunningAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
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
          size: Size(widget.size * 1.6, widget.size),
          painter: _RunningPainter(progress: _controller.value),
        );
      },
    );
  }
}

class _RunningPainter extends CustomPainter {
  _RunningPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width * 0.45;
    final groundY = size.height * 0.82;
    final stride = sin(progress * pi * 2);
    final bob = (sin(progress * pi * 4).abs()) * 4;
    final characterY = groundY - 34 - bob;

    // 속도선
    final linePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final y = characterY - 10 + i * 14.0;
      final offset = (progress * 40 + i * 18) % 36;
      canvas.drawLine(
        Offset(centerX - 70 - offset, y),
        Offset(centerX - 42 - offset, y),
        linePaint,
      );
    }

    // 캐릭터
    final bodyPaint = Paint()..color = const Color(0xFF7C9CFF);
    canvas.drawCircle(Offset(centerX, characterY - 18), 14, bodyPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX + 2, characterY + 4),
          width: 24,
          height: 28,
        ),
        const Radius.circular(8),
      ),
      bodyPaint,
    );

    // 팔 (달리기 스윙)
    final armPaint = Paint()
      ..color = const Color(0xFF9BB4FF)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX - 4, characterY - 6),
      Offset(centerX - 18, characterY + 6 + stride * 10),
      armPaint,
    );
    canvas.drawLine(
      Offset(centerX + 8, characterY - 6),
      Offset(centerX + 20, characterY - 4 - stride * 10),
      armPaint,
    );

    // 다리 (교차)
    final legPaint = Paint()
      ..color = const Color(0xFF5A7AE0)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX - 2, characterY + 16),
      Offset(centerX - 14 + stride * 8, characterY + 34),
      legPaint,
    );
    canvas.drawLine(
      Offset(centerX + 6, characterY + 16),
      Offset(centerX + 16 - stride * 8, characterY + 34),
      legPaint,
    );

    // 눈
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(centerX + 1, characterY - 20), 2.5, eyePaint);
    canvas.drawCircle(Offset(centerX + 9, characterY - 20), 2.5, eyePaint);
  }

  @override
  bool shouldRepaint(covariant _RunningPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
