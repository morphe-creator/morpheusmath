import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';

/// 카메라는 차를 따라간다. 차는 화면 하단 중앙에 고정, 가로수는 같은 간격으로 다가온다.
class RoadWorldCanvas extends StatelessWidget {
  const RoadWorldCanvas({
    super.key,
    required this.cameraX,
    required this.velocity,
    required this.timeS,
    required this.acceleration,
  });

  final double cameraX;
  final double velocity;
  final double timeS;
  final double acceleration;

  static const String carAsset = 'assets/science/lab_car_rear.webp';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: RoadWorldPainter(
              cameraX: cameraX,
              velocity: velocity,
              timeS: timeS,
              acceleration: acceleration,
            ),
            child: const SizedBox.expand(),
          ),
          const Align(
            alignment: Alignment(0, 0.72),
            child: _FixedCarSprite(),
          ),
        ],
      ),
    );
  }
}

/// 차는 도로 하단 중앙에 고정. 화면을 가로질러 미끄러지지 않는다.
class _FixedCarSprite extends StatelessWidget {
  const _FixedCarSprite();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = (constraints.maxWidth * 0.42).clamp(90.0, 260.0);
        return SizedBox(
          width: w,
          child: Image.asset(
            RoadWorldCanvas.carAsset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            semanticLabel: '실험용 자동차',
            errorBuilder: (context, error, stackTrace) {
              return const _FallbackCar();
            },
          ),
        );
      },
    );
  }
}

class _FallbackCar extends StatelessWidget {
  const _FallbackCar();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(
      size: Size(120, 64),
      painter: _FallbackCarPainter(),
    );
  }
}

class _FallbackCarPainter extends CustomPainter {
  const _FallbackCarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.55;
    final w = size.width;
    final h = size.height * 0.72;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
      const Radius.circular(10),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF1565C0));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, cy - h * 0.18),
          width: w * 0.62,
          height: h * 0.42,
        ),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFFBBDEFB).withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      Offset(cx - w * 0.28, cy + h * 0.28),
      h * 0.18,
      Paint()..color = const Color(0xFF212121),
    );
    canvas.drawCircle(
      Offset(cx + w * 0.28, cy + h * 0.28),
      h * 0.18,
      Paint()..color = const Color(0xFF212121),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RoadWorldPainter extends CustomPainter {
  RoadWorldPainter({
    required this.cameraX,
    required this.velocity,
    required this.timeS,
    required this.acceleration,
  });

  final double cameraX;
  final double velocity;
  final double timeS;
  final double acceleration;

  static const double _near = 2.2;
  static const double _far = 42;
  static const double _spacing = CartKinematics.treeSpacingM;

  double _persp(double z) => (_near / (z + _near)).clamp(0.04, 1.0);

  Offset _project(Size size, Offset vanish, double z, double side) {
    final p = _persp(z);
    final y = vanish.dy + (size.height * 0.96 - vanish.dy) * p;
    final half = (size.width * 0.44) * p + 6;
    return Offset(vanish.dx + side * half, y);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;

    final vanish = Offset(size.width * 0.5, size.height * 0.30);

    final sky = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height * 0.42),
        const [Color(0xFF6EB6D9), Color(0xFFB8D9A8)],
      );
    canvas.drawRect(Offset.zero & size, sky);

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.36, size.width, size.height * 0.64),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, size.height * 0.36),
          Offset(0, size.height),
          const [Color(0xFF8FBF6A), Color(0xFF4E7A3A)],
        ),
    );

    final road = Path()
      ..moveTo(vanish.dx - 7, vanish.dy + 4)
      ..lineTo(size.width * 0.06, size.height)
      ..lineTo(size.width * 0.94, size.height)
      ..lineTo(vanish.dx + 7, vanish.dy + 4)
      ..close();
    canvas.drawPath(road, Paint()..color = const Color(0xFF5A5E66));
    canvas.drawPath(
      road,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFF8A8E96),
    );

    _drawDashes(canvas, size, vanish);
    _drawTrees(canvas, size, vanish);
    _drawHud(canvas, size);
  }

  void _drawDashes(Canvas canvas, Size size, Offset vanish) {
    final start = ((cameraX / 2).floor() - 1) * 2.0;
    for (var mark = start; mark < cameraX + _far; mark += 2) {
      final z = mark - cameraX;
      if (z < 0.6 || z > _far) continue;
      final a = _project(size, vanish, z, 0);
      final b = _project(size, vanish, z + 0.7, 0);
      final p = _persp(z);
      canvas.drawLine(
        a,
        b,
        Paint()
          ..color = const Color(0xFFE8E4C8).withValues(alpha: 0.35 + 0.45 * p)
          ..strokeWidth = (2.5 * p).clamp(0.8, 3.2)
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawTrees(Canvas canvas, Size size, Offset vanish) {
    final first = ((cameraX / _spacing).floor() - 1) * _spacing;
    for (var wx = first; wx < cameraX + _far + _spacing; wx += _spacing) {
      final z = wx - cameraX;
      if (z < 0.7 || z > _far) continue;
      final p = _persp(z);
      final scale = (18 + 46 * p).clamp(8.0, 64.0);
      for (final side in const [-1.0, 1.0]) {
        final foot = _project(size, vanish, z, side * 1.05);
        _paintTree(canvas, foot, scale, p);
      }
    }
  }

  void _paintTree(Canvas canvas, Offset foot, double scale, double p) {
    final trunkH = scale * 0.55;
    final trunkW = scale * 0.12;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(foot.dx, foot.dy - trunkH * 0.45),
          width: trunkW,
          height: trunkH,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF5D4037).withValues(alpha: 0.55 + 0.4 * p),
    );
    final canopy = Offset(foot.dx, foot.dy - trunkH - scale * 0.18);
    canvas.drawCircle(
      canopy,
      scale * 0.34,
      Paint()..color = const Color(0xFF2E7D32).withValues(alpha: 0.5 + 0.45 * p),
    );
    canvas.drawCircle(
      canopy.translate(-scale * 0.08, -scale * 0.06),
      scale * 0.2,
      Paint()..color = const Color(0xFF66BB6A).withValues(alpha: 0.35 + 0.35 * p),
    );
  }

  void _drawHud(Canvas canvas, Size size) {
    final t = CartKinematics.formatNumber(timeS, maxDecimals: 1);
    final v = CartKinematics.formatNumber(velocity, maxDecimals: 1);
    final x = CartKinematics.formatNumber(cameraX, maxDecimals: 1);
    final a = CartKinematics.formatNumber(acceleration, maxDecimals: 2);
    final text = 't $t s   v $v m/s   x $x m   a $a m/s²   가로수 간격 4 m';
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          shadows: [Shadow(color: Colors.black54, blurRadius: 3)],
        ),
      ),
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 12);
    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(6, 6, tp.width + 10, tp.height + 6),
      const Radius.circular(6),
    );
    canvas.drawRRect(bg, Paint()..color = Colors.black.withValues(alpha: 0.42));
    tp.paint(canvas, const Offset(11, 9));
  }

  @override
  bool shouldRepaint(covariant RoadWorldPainter oldDelegate) {
    return oldDelegate.cameraX != cameraX ||
        oldDelegate.velocity != velocity ||
        oldDelegate.timeS != timeS ||
        oldDelegate.acceleration != acceleration;
  }
}
