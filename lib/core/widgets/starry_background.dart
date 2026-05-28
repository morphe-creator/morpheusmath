import 'dart:math';

import 'package:flutter/material.dart';

/// 밤하늘 별 반짝임 배경.
class StarryBackground extends StatefulWidget {
  const StarryBackground({
    super.key,
    required this.child,
    this.starCount = 80,
  });

  final Widget child;
  final int starCount;

  @override
  State<StarryBackground> createState() => _StarryBackgroundState();
}

class _StarryBackgroundState extends State<StarryBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    final random = Random(42);
    _stars = List.generate(widget.starCount, (index) {
      return _Star(
        x: random.nextDouble(),
        y: random.nextDouble(),
        radius: random.nextDouble() * 1.8 + 0.6,
        phase: random.nextDouble() * pi * 2,
        speed: random.nextDouble() * 1.5 + 0.5,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF050B1A),
                Color(0xFF0D1B3E),
                Color(0xFF162447),
              ],
            ),
          ),
        ),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _StarryPainter(
                stars: _stars,
                progress: _controller.value * pi * 2,
              ),
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.speed,
  });

  final double x;
  final double y;
  final double radius;
  final double phase;
  final double speed;
}

class _StarryPainter extends CustomPainter {
  _StarryPainter({required this.stars, required this.progress});

  final List<_Star> stars;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    for (final star in stars) {
      final opacity =
          0.25 + 0.75 * ((sin(progress * star.speed + star.phase) + 1) / 2);
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarryPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
