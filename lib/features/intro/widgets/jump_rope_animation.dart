import 'dart:math';

import 'package:flutter/material.dart';

/// 인트로용 모르페우스 줄넘김 간단 애니메이션.
class JumpRopeAnimation extends StatefulWidget {
  const JumpRopeAnimation({super.key, this.size = 160});

  final double size;

  @override
  State<JumpRopeAnimation> createState() => _JumpRopeAnimationState();
}

class _JumpRopeAnimationState extends State<JumpRopeAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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
          painter: _JumpRopePainter(progress: _controller.value),
        );
      },
    );
  }
}

class _JumpRopePainter extends CustomPainter {
  _JumpRopePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final groundY = size.height * 0.82;
    final jump = sin(progress * pi * 2);
    final characterY = groundY - 28 - (jump > 0 ? jump * 22 : 0);

    // 줄
    final ropePaint = Paint()
      ..color = const Color(0xFFFFB347)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final ropePath = Path();
    final ropePhase = progress * pi * 4;
    ropePath.moveTo(centerX - 50, groundY - 8);
    for (var t = 0.0; t <= 1; t += 0.05) {
      final x = centerX - 50 + t * 100;
      final y = groundY - 8 + sin(ropePhase + t * pi * 2) * 10 * (1 - t.abs());
      ropePath.lineTo(x, y);
    }
    canvas.drawPath(ropePath, ropePaint);

    // 캐릭터 (모르페우스)
    final bodyPaint = Paint()..color = const Color(0xFF7C9CFF);
    canvas.drawCircle(Offset(centerX, characterY - 18), 14, bodyPaint);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(centerX, characterY + 6),
          width: 22,
          height: 28,
        ),
        const Radius.circular(8),
      ),
      bodyPaint,
    );

    // 팔
    final armPaint = Paint()
      ..color = const Color(0xFF9BB4FF)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX - 8, characterY - 4),
      Offset(centerX - 22, characterY - 14 + jump * 6),
      armPaint,
    );
    canvas.drawLine(
      Offset(centerX + 8, characterY - 4),
      Offset(centerX + 22, characterY - 14 - jump * 6),
      armPaint,
    );

    // 다리
    final legPaint = Paint()
      ..color = const Color(0xFF5A7AE0)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centerX - 6, characterY + 18),
      Offset(centerX - 10, characterY + 34),
      legPaint,
    );
    canvas.drawLine(
      Offset(centerX + 6, characterY + 18),
      Offset(centerX + 10, characterY + 34),
      legPaint,
    );

    // 눈
    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(centerX - 5, characterY - 20), 2.5, eyePaint);
    canvas.drawCircle(Offset(centerX + 5, characterY - 20), 2.5, eyePaint);
  }

  @override
  bool shouldRepaint(covariant _JumpRopePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
