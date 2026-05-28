import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 정답일 때 문제 영역 위에 크게 그리는 붉은색 테두리 동그라미 (색연필 느낌)
class CorrectAnswerCircleOverlay extends StatefulWidget {
  const CorrectAnswerCircleOverlay({
    super.key,
    required this.visible,
  });

  final bool visible;

  @override
  State<CorrectAnswerCircleOverlay> createState() =>
      _CorrectAnswerCircleOverlayState();
}

class _CorrectAnswerCircleOverlayState extends State<CorrectAnswerCircleOverlay>
    with SingleTickerProviderStateMixin {
  static const _circleColor = Color(0xFFFF5252);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    if (widget.visible) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(CorrectAnswerCircleOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) {
      _controller.forward(from: 0);
    } else if (!widget.visible && oldWidget.visible) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        return CustomPaint(
          painter: _HandDrawnCirclePainter(
            color: _circleColor,
            progress: _progress.value,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _HandDrawnCirclePainter extends CustomPainter {
  _HandDrawnCirclePainter({
    required this.color,
    required this.progress,
  });

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8 || progress <= 0) return;

    final inset = math.min(size.shortestSide * 0.06, 14.0);
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final center = rect.center;
    final rx = rect.width * 0.48;
    final ry = rect.height * 0.46;

    const segments = 96;
    final maxIndex = (segments * progress).floor().clamp(0, segments);

    final path = Path();
    for (var i = 0; i <= maxIndex; i++) {
      final t = i / segments * math.pi * 2;
      final wobble = 1 +
          0.028 * math.sin(t * 5 + 0.4) +
          0.016 * math.sin(t * 9 - 1.1) +
          0.01 * math.sin(t * 17 + 2.3);
      final x = center.dx + rx * wobble * math.cos(t - 0.08);
      final y = center.dy + ry * wobble * math.sin(t - 0.08);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    if (progress >= 1) {
      path.close();
    }

    const strokes = <(double width, double alpha)>[
      (4.2, 0.42),
      (2.6, 0.88),
      (1.4, 0.35),
    ];

    for (final (width, alpha) in strokes) {
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HandDrawnCirclePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
