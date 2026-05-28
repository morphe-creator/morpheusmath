import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';

/// 버튼 터치 시 무지개 별 파티클(약 10개, 0.5초) + 햅틱.
class StarBurstButton extends ConsumerStatefulWidget {
  const StarBurstButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.scale = ButtonScale.medium,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsets? padding;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final ButtonScale scale;

  @override
  ConsumerState<StarBurstButton> createState() => _StarBurstButtonState();
}

class _StarBurstButtonState extends ConsumerState<StarBurstButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Offset? _burstOrigin;
  final _random = Random();

  static const _rainbow = [
    Color(0xFFFF6B6B),
    Color(0xFFFFB347),
    Color(0xFFFFEB3B),
    Color(0xFF69F0AE),
    Color(0xFF40C4FF),
    Color(0xFF7C4DFF),
    Color(0xFFFF4081),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() => _burstOrigin = null);
          _controller.reset();
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null) return;
    setState(() => _burstOrigin = details.localPosition);
    _controller.forward(from: 0);
    ref.read(hapticServiceProvider).buttonTap();
  }

  void _handleTap() {
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = widget.backgroundColor ??
        colorScheme.primaryContainer.withValues(alpha: 0.35);
    final border = widget.borderColor ??
        colorScheme.primary.withValues(alpha: 0.55);
    final padding = widget.padding ??
        AppTypography.buttonPadding(context, scale: widget.scale);
    final radius = widget.borderRadius ?? AppTypography.buttonRadius(widget.scale);

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTap: _handleTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: border, width: widget.borderWidth ?? 1.2),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: DefaultTextStyle.merge(
                style: AppTypography.buttonLabel(context, scale: widget.scale)
                    .copyWith(color: colorScheme.onSurface),
                child: widget.child,
              ),
            ),
            if (_burstOrigin != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _StarBurstPainter(
                          origin: _burstOrigin!,
                          progress: _controller.value,
                          colors: _rainbow,
                          random: _random,
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StarBurstPainter extends CustomPainter {
  _StarBurstPainter({
    required this.origin,
    required this.progress,
    required this.colors,
    required this.random,
  });

  final Offset origin;
  final double progress;
  final List<Color> colors;
  final Random random;

  @override
  void paint(Canvas canvas, Size size) {
    const particleCount = 10;
    for (var i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * pi * 2 + random.nextDouble() * 0.4;
      final distance = 18 + progress * 42 + random.nextDouble() * 8;
      final x = origin.dx + cos(angle) * distance;
      final y = origin.dy + sin(angle) * distance - progress * 12;
      final opacity = (1 - progress).clamp(0.0, 1.0);
      final starSize = 3 + random.nextDouble() * 2;

      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;

      _drawStar(canvas, Offset(x, y), starSize, paint);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Paint paint) {
    const points = 4;
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = (i * pi / points) - pi / 2;
      final point = Offset(
        center.dx + cos(angle) * r,
        center.dy + sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
