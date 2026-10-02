import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/science/domain/gas_laws.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class GasParticle {
  GasParticle(this.x, this.y, this.vx, this.vy);

  double x;
  double y;
  double vx;
  double vy;
}

/// 실린더. 입자 속력은 온도, 칸 높이는 부피.
class GasLabScene extends StatelessWidget {
  const GasLabScene({
    super.key,
    required this.volume,
    required this.temperature,
    required this.pinLocked,
    required this.particles,
    this.burst = 0,
  });

  final double volume;
  final double temperature;
  final bool pinLocked;
  final List<GasParticle> particles;

  /// 0이면 평소, 1이면 피스톤이 열린 윗면으로 튀어나간 뒤.
  final double burst;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final layout = GasLabLayout(size);
            return CustomPaint(
              size: size,
              painter: _CylinderPainter(
                volume: volume,
                temperature: temperature,
                pinLocked: pinLocked,
                particles: particles,
                burst: burst,
                layout: layout,
              ),
            );
          },
        ),
      ),
    );
  }
}

class GasLabLayout {
  GasLabLayout(this.size);

  final Size size;

  double get cx => size.width * 0.50;
  double get cylW => math.min(size.width * 0.46, 200.0);
  double get top => size.height * 0.08;
  double get mouthY => top;
  double get bottom => size.height * 0.90;

  /// 열린 윗면 아래로 남기는 대기 틈. 피스톤이 뚜껑처럼 입을 막지 않게 한다.
  double get openAirGap => (size.height * 0.11).clamp(28.0, 48.0);

  /// 단면이 고정이므로 내부 부피 ∝ 기체 칸 높이.
  double gasHeight(double volume) {
    final maxH = bottom - mouthY;
    final usable = (maxH - openAirGap).clamp(maxH * 0.45, maxH);
    final vv = volume.clamp(GasLaws.vMin, GasLaws.vMax);
    return (usable * (vv / GasLaws.vMax)).clamp(maxH * 0.06, usable);
  }

  /// 기체와 맞닿는 피스톤 아랫면. 위는 대기에 열려 있다.
  double pistonFaceY(double volume, double burst) {
    final fly = burst.clamp(0.0, 1.0);
    return (bottom - gasHeight(volume)) - fly * size.height * 1.15;
  }

}

class _CylinderPainter extends CustomPainter {
  _CylinderPainter({
    required this.volume,
    required this.temperature,
    required this.pinLocked,
    required this.particles,
    required this.burst,
    required this.layout,
  });

  final double volume;
  final double temperature;
  final bool pinLocked;
  final List<GasParticle> particles;
  final double burst;
  final GasLabLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = layout.cx;
    final cylW = layout.cylW;
    final mouthY = layout.mouthY;
    final bottom = layout.bottom;
    final fly = burst.clamp(0.0, 1.0);
    final pistonY = layout.pistonFaceY(volume, burst);
    final left = cx - cylW / 2;
    final right = cx + cylW / 2;
    final radius = 10.0;

    final walls = Path()
      ..moveTo(left, mouthY)
      ..lineTo(left, bottom - radius)
      ..quadraticBezierTo(left, bottom, left + radius, bottom)
      ..lineTo(right - radius, bottom)
      ..quadraticBezierTo(right, bottom, right, bottom - radius)
      ..lineTo(right, mouthY);

    final bore = Path.from(walls)
      ..lineTo(left, mouthY)
      ..close();
    canvas.drawPath(
      bore,
      Paint()..color = const Color(0xFF4DB6AC).withValues(alpha: 0.07),
    );

    if (pistonY > mouthY + 8) {
      canvas.drawRect(
        Rect.fromLTRB(left + 3, mouthY, right - 3, pistonY - 2),
        Paint()..color = const Color(0xFF90CAF9).withValues(alpha: 0.10),
      );
    }

    final warmth =
        ((temperature - GasLaws.tMin) / (GasLaws.tMax - GasLaws.tMin))
            .clamp(0.0, 1.0);
    final gasColor = Color.lerp(
      const Color(0xFF4FC3F7),
      const Color(0xFFFF8A65),
      warmth,
    )!;
    canvas.drawRect(
      Rect.fromLTRB(left + 3, pistonY, right - 3, bottom - 3),
      Paint()..color = gasColor.withValues(alpha: 0.16),
    );

    canvas.drawPath(
      walls,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.62)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final rim = Paint()
      ..color = LabChrome.cream.withValues(alpha: 0.78)
      ..strokeWidth = 3.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left - 7, mouthY), Offset(left + 5, mouthY), rim);
    canvas.drawLine(Offset(right - 5, mouthY), Offset(right + 7, mouthY), rim);

    _paintAtmosphere(canvas, cx, mouthY, pistonY, fly);

    _paintPiston(canvas, cx, left, right, pistonY);

    if (fly > 0.02) {
      _paintBurstFlash(canvas, Offset(cx, mouthY + 8), fly, cylW);
      _paintSmoke(canvas, cx, mouthY, pistonY, fly);
    }

    if (pinLocked && fly < 0.08) {
      final pinY = pistonY - 6;
      canvas.drawLine(
        Offset(left - 18, pinY),
        Offset(right + 18, pinY),
        Paint()
          ..color = const Color(0xFFFFD54F)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(right + 18, pinY),
        7,
        Paint()..color = const Color(0xFFFFD54F),
      );
    }

    final gasRect = Rect.fromLTRB(
      left + 10,
      pistonY + 10,
      right - 10,
      bottom - 10,
    );
    if (gasRect.height > 4 && gasRect.width > 4) {
      final pr = Paint()..color = gasColor;
      for (final p in particles) {
        final px = gasRect.left + p.x * gasRect.width;
        final py = gasRect.top + p.y * gasRect.height;
        canvas.drawCircle(Offset(px, py), 3.2, pr);
      }
    }

    _paintVolume(canvas, left, pistonY, bottom, fly);
  }

  void _paintVolume(
    Canvas canvas,
    double left,
    double pistonY,
    double bottom,
    double fly,
  ) {
    if (fly > 0.2) return;
    final midY = (pistonY + bottom) / 2;
    final tp = TextPainter(
      text: TextSpan(
        text: '내부 부피\n${GasLaws.formatVolumeL(volume)}',
        style: const TextStyle(
          inherit: false,
          color: Color(0xFFE8E0D0),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.15,
          fontFamilyFallback: AppTypography.fontFallback,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    )..layout();
    final x = (left - 8 - tp.width).clamp(4.0, left - 4);
    final y = (midY - tp.height / 2).clamp(layout.mouthY + 4, bottom - tp.height - 4);
    tp.paint(canvas, Offset(x, y));
  }

  void _paintAtmosphere(
    Canvas canvas,
    double cx,
    double mouthY,
    double pistonY,
    double fly,
  ) {
    if (fly > 0.35) return;
    final gap = pistonY - mouthY;
    final arrowY = gap > 34 ? mouthY + gap * 0.38 : mouthY - 22;
    final arrowPaint = Paint()
      ..color = const Color(0xFF81D4FA).withValues(alpha: 0.72)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final xs = <double>[cx - 16, cx, cx + 16];
    for (final x in xs) {
      final tip = Offset(x, math.min(pistonY - 20, arrowY + 14));
      final tail = Offset(x, tip.dy - 12);
      canvas.drawLine(tail, tip, arrowPaint);
      canvas.drawLine(tip, Offset(tip.dx - 4, tip.dy - 5), arrowPaint);
      canvas.drawLine(tip, Offset(tip.dx + 4, tip.dy - 5), arrowPaint);
    }

    final tp = TextPainter(
      text: const TextSpan(
        text: '대기',
        style: TextStyle(
          inherit: false,
          color: Color(0xFFB3E5FC),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.0,
          fontFamilyFallback: AppTypography.fontFallback,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final labelY = mouthY > 18 ? mouthY - tp.height - 3 : 2.0;
    tp.paint(canvas, Offset(cx - tp.width / 2, labelY));
  }

  void _paintPiston(
    Canvas canvas,
    double cx,
    double left,
    double right,
    double pistonY,
  ) {
    final face = RRect.fromLTRBR(
      left + 5,
      pistonY - 15,
      right - 5,
      pistonY + 5,
      const Radius.circular(4),
    );
    canvas.drawRRect(face, Paint()..color = const Color(0xFFD7C4A3));
    canvas.drawRRect(
      face,
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(left + 10, pistonY - 8),
      Offset(right - 10, pistonY - 8),
      Paint()
        ..color = const Color(0x66FFFFFF)
        ..strokeWidth = 1.1,
    );

    final stemTop = pistonY - 34;
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx - 5,
        stemTop,
        cx + 5,
        pistonY - 14,
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFB0BEC5),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        cx - 16,
        stemTop - 6,
        cx + 16,
        stemTop + 4,
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFCFD8DC),
    );
  }

  void _paintBurstFlash(Canvas canvas, Offset mouth, double fly, double cylW) {
    final pop = (1 - (fly / 0.42).clamp(0.0, 1.0));
    if (pop <= 0) return;
    final rays = Paint()
      ..color = const Color(0xFFFFE082).withValues(alpha: 0.55 * pop)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + fly * 0.4;
      final inner = 8.0;
      final outer = 18.0 + cylW * 0.18 * pop;
      canvas.drawLine(
        mouth + Offset(math.cos(a) * inner, math.sin(a) * inner),
        mouth + Offset(math.cos(a) * outer, math.sin(a) * outer),
        rays,
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        text: '펑!',
        style: TextStyle(
          color: Color.fromARGB((230 * pop).round().clamp(0, 255), 255, 224, 130),
          fontSize: 28 + 10 * pop,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, mouth - Offset(tp.width / 2, tp.height + 6));
  }

  void _paintSmoke(Canvas canvas, double cx, double top, double mouthY, double fly) {
    for (var i = 0; i < 14; i++) {
      final rise = fly * (36.0 + i * 18);
      final spread = 10.0 + i * 6.5 + fly * 22;
      final sx = cx + math.sin(i * 1.31 + fly * 5.2) * spread;
      final sy = mouthY.clamp(top - 8, mouthY) - rise - i * 5;
      final r = 12.0 + i * 2.8 + fly * 10;
      final fade = (1 - fly * 0.28 - i * 0.03).clamp(0.18, 1.0);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(sx, sy),
          width: r * 1.7,
          height: r * 1.15,
        ),
        Paint()
          ..color = Color.fromARGB(
            (195 * fade).round().clamp(0, 210),
            18 + (i % 3) * 6,
            16,
            16,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CylinderPainter oldDelegate) => true;
}
