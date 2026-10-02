import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/domain/pressure_lab.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

class PressureLabScene extends StatelessWidget {
  const PressureLabScene({
    super.key,
    required this.run,
  });

  final PressureLabRun run;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: LabChrome.panel(fill: const Color(0xFF0E1A22)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CustomPaint(
          painter: _PressurePainter(run: run),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PressurePainter extends CustomPainter {
  _PressurePainter({required this.run});
  final PressureLabRun run;

  static const _wood = Color(0xFF6D4C41);
  static const _woodDark = Color(0xFF3E2723);
  static const _woodGrain = Color(0xFF5D4037);
  static const _metal = Color(0xFF90A4AE);
  static const _metalLite = Color(0xFFCFD8DC);
  static const _arrow = Color(0xFFE57373);
  static const _nailAccent = Color(0xFFFFB74D);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 8 || size.height < 8) return;
    if (run.mode == PressureMode.area) {
      _area(canvas, size);
    } else {
      _gas(canvas, size);
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset o, {
    double size = 12,
    Color color = LabChrome.creamSoft,
    FontWeight weight = FontWeight.w800,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  void _labelCenter(
    Canvas canvas,
    String text,
    Offset center, {
    double size = 12,
    Color color = LabChrome.creamSoft,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
  }

  void _area(Canvas canvas, Size size) {
    final work = Rect.fromLTWH(8, 8, size.width - 16, size.height - 16);
    if (work.width < 80 || work.height < 80) return;

    _labelCenter(
      canvas,
      '같은 힘',
      Offset(work.center.dx, work.top + 12),
      size: 14,
      color: LabChrome.cream,
    );

    final nailBox = Rect.fromCenter(
      center: Offset(work.center.dx, work.center.dy + 10),
      width: (work.width * 0.62).clamp(120.0, 280.0),
      height: work.height - 28,
    );
    _station(canvas, nailBox);
  }

  void _station(Canvas canvas, Rect box) {
    final woodH = box.height * 0.28;
    final woodTop = box.bottom - woodH - 28;
    final woodW = box.width * 0.78;
    final wood = Rect.fromCenter(
      center: Offset(box.center.dx, woodTop + woodH / 2),
      width: woodW,
      height: woodH,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(wood, const Radius.circular(6)),
      Paint()..color = _wood,
    );
    for (var i = 1; i <= 3; i++) {
      final y = wood.top + wood.height * (i / 4);
      canvas.drawLine(
        Offset(wood.left + 6, y),
        Offset(wood.right - 6, y),
        Paint()
          ..color = _woodGrain.withValues(alpha: 0.55)
          ..strokeWidth = 1.2,
      );
    }

    final maxDent = wood.height * 0.72;
    final depth = (8.0 + run.nailDent * maxDent).clamp(8.0, maxDent);
    final cx = box.center.dx;
    final arrowTop = box.top + 22;
    final toolTop = woodTop - box.height * 0.34;
    _forceArrow(canvas, cx, arrowTop, toolTop + 6);
    _nail(canvas, cx, toolTop, woodTop, depth, wood);

    _labelCenter(
      canvas,
      '못',
      Offset(cx, box.bottom - 22),
      size: 13,
      color: _nailAccent,
    );
    _labelCenter(
      canvas,
      '면적 좁음 · 압력 큼',
      Offset(cx, box.bottom - 8),
      size: 10,
      color: LabChrome.cream.withValues(alpha: 0.82),
    );
  }

  void _forceArrow(Canvas canvas, double x, double y0, double y1) {
    final u = ((run.force - PressureLabRun.forceMin) /
            (PressureLabRun.forceMax - PressureLabRun.forceMin))
        .clamp(0.0, 1.0);
    final stroke = 3.2 + u * 2.4;
    final paint = Paint()
      ..color = _arrow
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final head = 11.0 + u * 4;
    canvas.drawLine(Offset(x, y0), Offset(x, y1 - head + 2), paint);
    final path = Path()
      ..moveTo(x, y1)
      ..lineTo(x - head * 0.7, y1 - head)
      ..lineTo(x + head * 0.7, y1 - head)
      ..close();
    canvas.drawPath(path, Paint()..color = _arrow);
  }

  void _nail(
    Canvas canvas,
    double cx,
    double top,
    double woodTop,
    double depth,
    Rect wood,
  ) {
    const shaftW = 11.0;
    final tipY = woodTop + depth;
    final pointH = 16.0;
    final shaftBot = tipY - pointH;
    final dent = Path()
      ..moveTo(cx - 10, woodTop)
      ..lineTo(cx, tipY)
      ..lineTo(cx + 10, woodTop)
      ..close();
    canvas.drawPath(
      dent,
      Paint()..color = _woodDark.withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - shaftW / 2, top, cx + shaftW / 2, shaftBot),
        const Radius.circular(2),
      ),
      Paint()..color = _metal,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(cx, top + 5), width: 22, height: 8),
      Paint()..color = _metalLite,
    );
    final point = Path()
      ..moveTo(cx - shaftW / 2, shaftBot)
      ..lineTo(cx + shaftW / 2, shaftBot)
      ..lineTo(cx, tipY)
      ..close();
    canvas.drawPath(point, Paint()..color = _metal);
    canvas.drawLine(
      Offset(wood.left + 4, woodTop),
      Offset(cx - 10, woodTop),
      Paint()
        ..color = _woodDark
        ..strokeWidth = 1.4,
    );
    canvas.drawLine(
      Offset(cx + 10, woodTop),
      Offset(wood.right - 4, woodTop),
      Paint()
        ..color = _woodDark
        ..strokeWidth = 1.4,
    );
  }

  void _gas(Canvas canvas, Size size) {
    final cx = size.width * 0.5;
    final cy = size.height * 0.52;
    final r = math.min(size.shortestSide * 0.32, size.width * 0.36);
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = LabChrome.cream.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()..color = const Color(0xFF4FC3F7).withValues(alpha: 0.08 + 0.12 * run.n),
    );
    final box = Rect.fromCircle(center: Offset(cx, cy), radius: r - 10);
    for (final p in run.particles) {
      canvas.drawCircle(
        Offset(box.left + p.x * box.width, box.top + p.y * box.height),
        3.4,
        Paint()..color = const Color(0xFF81D4FA),
      );
    }
    _label(canvas, '벽에 치는 횟수  ${run.hitsPerSec} / 초', const Offset(16, 12));
    _label(
      canvas,
      '칸은 그대로, 입자만 늘린다',
      const Offset(16, 30),
      size: 11,
      color: LabChrome.cream.withValues(alpha: 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _PressurePainter oldDelegate) => true;
}
