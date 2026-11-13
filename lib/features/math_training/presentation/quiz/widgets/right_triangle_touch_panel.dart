import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 직각삼각형(∠B = 90°)에서 빗변·밑변·높이 터치.
/// 7 = 빗변(AC), 8 = 밑변(AB), 9 = 높이(BC)
class RightTriangleTouchPanel extends StatelessWidget {
  const RightTriangleTouchPanel({
    super.key,
    required this.enabled,
    required this.selectedCode,
    required this.correctCode,
    required this.answered,
    required this.onSelected,
  });

  final bool enabled;
  final int? selectedCode;
  final int correctCode;
  final bool answered;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final height = responsiveValue(context: context, phone: 200, tablet: 260);
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final panelSize = Size(constraints.maxWidth, height);
          return GestureDetector(
            onTapDown: enabled
                ? (details) {
                    final code = _hit(details.localPosition, panelSize);
                    if (code != null) onSelected(code);
                  }
                : null,
            child: CustomPaint(
              painter: _RightTriangleTouchPainter(
                selectedCode: selectedCode,
                correctCode: correctCode,
                answered: answered,
              ),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }

  int? _hit(Offset p, Size size) {
    final pts = _points(size);
    final sideHits = [
      (7, pts[0], pts[2]), // AC — 빗변
      (8, pts[0], pts[1]), // AB — 밑변
      (9, pts[1], pts[2]), // BC — 높이
    ];
    for (final item in sideHits) {
      if (_distanceToSegment(p, item.$2, item.$3) <= 24) return item.$1;
    }
    return null;
  }
}

class _RightTriangleTouchPainter extends CustomPainter {
  const _RightTriangleTouchPainter({
    required this.selectedCode,
    required this.correctCode,
    required this.answered,
  });

  final int? selectedCode;
  final int correctCode;
  final bool answered;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = _points(size);
    final path = Path()
      ..moveTo(pts[0].dx, pts[0].dy)
      ..lineTo(pts[1].dx, pts[1].dy)
      ..lineTo(pts[2].dx, pts[2].dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..style = PaintingStyle.fill,
    );

    _drawSide(canvas, pts[0], pts[2], 7);
    _drawSide(canvas, pts[0], pts[1], 8);
    _drawSide(canvas, pts[1], pts[2], 9);

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    _drawRightAngleMark(canvas, pts[0], pts[1], pts[2]);
    _drawVertex(canvas, pts[0], 'A');
    _drawVertex(canvas, pts[1], 'B');
    _drawVertex(canvas, pts[2], 'C');
  }

  void _drawRightAngleMark(Canvas canvas, Offset a, Offset b, Offset c) {
    const len = 16.0;
    final toA = Offset(a.dx - b.dx, a.dy - b.dy);
    final toC = Offset(c.dx - b.dx, c.dy - b.dy);
    final alongA = Offset(
      b.dx + toA.dx / toA.distance * len,
      b.dy + toA.dy / toA.distance * len,
    );
    final alongC = Offset(
      b.dx + toC.dx / toC.distance * len,
      b.dy + toC.dy / toC.distance * len,
    );
    final corner = Offset(
      alongA.dx + (alongC.dx - b.dx),
      alongA.dy + (alongC.dy - b.dy),
    );
    final mark = Path()
      ..moveTo(alongA.dx, alongA.dy)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(alongC.dx, alongC.dy);
    canvas.drawPath(
      mark,
      Paint()
        ..color = Colors.white70
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawVertex(Canvas canvas, Offset p, String label) {
    canvas.drawCircle(p, 10, Paint()..color = Colors.white70);
    _text(canvas, label, p + const Offset(-6, -28), Colors.white);
  }

  void _drawSide(Canvas canvas, Offset a, Offset b, int code) {
    final color = _colorFor(code);
    final isEmphasized =
        selectedCode == code || (answered && correctCode == code);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color.withValues(alpha: 0.92)
        ..strokeWidth = isEmphasized ? 8 : 5
        ..strokeCap = StrokeCap.round,
    );
  }

  Color _colorFor(int code) {
    if (answered && code == correctCode) return Colors.lightGreenAccent;
    if (answered && selectedCode == code && code != correctCode) {
      return Colors.redAccent;
    }
    if (!answered && selectedCode == code) return Colors.amberAccent;
    return Colors.white70;
  }

  void _text(Canvas canvas, String text, Offset offset, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _RightTriangleTouchPainter oldDelegate) =>
      oldDelegate.selectedCode != selectedCode ||
      oldDelegate.correctCode != correctCode ||
      oldDelegate.answered != answered;
}

/// A(좌하), B(우하, 직각), C(우상)
List<Offset> _points(Size size) => [
  Offset(size.width * 0.14, size.height * 0.82),
  Offset(size.width * 0.84, size.height * 0.82),
  Offset(size.width * 0.84, size.height * 0.16),
];

double _distanceToSegment(Offset p, Offset a, Offset b) {
  final dx = b.dx - a.dx;
  final dy = b.dy - a.dy;
  final len2 = dx * dx + dy * dy;
  if (len2 == 0) return (p - a).distance;
  final t = (((p.dx - a.dx) * dx + (p.dy - a.dy) * dy) / len2)
      .clamp(0.0, 1.0)
      .toDouble();
  final projection = Offset(a.dx + dx * t, a.dy + dy * t);
  return math.sqrt(
    math.pow(p.dx - projection.dx, 2) + math.pow(p.dy - projection.dy, 2),
  );
}
