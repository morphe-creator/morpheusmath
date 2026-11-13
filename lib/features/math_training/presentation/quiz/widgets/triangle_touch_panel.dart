import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

class TriangleTouchPanel extends StatelessWidget {
  const TriangleTouchPanel({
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
    final height = responsiveValue(context: context, phone: 210, tablet: 280);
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
              painter: _TriangleTouchPainter(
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
    final vertexHits = [
      (1, pts[0]),
      (2, pts[1]),
      (3, pts[2]),
    ];
    for (final item in vertexHits) {
      if ((p - item.$2).distance <= 34) return item.$1;
    }
    final sideHits = [
      (4, pts[0], pts[1]),
      (5, pts[1], pts[2]),
      (6, pts[2], pts[0]),
    ];
    for (final item in sideHits) {
      if (_distanceToSegment(p, item.$2, item.$3) <= 22) return item.$1;
    }
    return null;
  }
}

class _TriangleTouchPainter extends CustomPainter {
  const _TriangleTouchPainter({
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
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    _drawSide(canvas, pts[0], pts[1], 'AB', 4);
    _drawSide(canvas, pts[1], pts[2], 'BC', 5);
    _drawSide(canvas, pts[2], pts[0], 'CA', 6);
    _drawVertex(canvas, pts[0], 'A', 1);
    _drawVertex(canvas, pts[1], 'B', 2);
    _drawVertex(canvas, pts[2], 'C', 3);
  }

  void _drawVertex(Canvas canvas, Offset p, String label, int code) {
    final color = _colorFor(code);
    canvas.drawCircle(p, 12, Paint()..color = color);
    _text(canvas, label, p + const Offset(-7, -34), color);
  }

  void _drawSide(Canvas canvas, Offset a, Offset b, String label, int code) {
    final color = _colorFor(code);
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final isEmphasized =
        selectedCode == code || (answered && correctCode == code);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = color.withValues(alpha: 0.88)
        ..strokeWidth = isEmphasized ? 7 : 4
        ..strokeCap = StrokeCap.round,
    );
    _text(canvas, label, mid + const Offset(8, -10), color);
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
  bool shouldRepaint(covariant _TriangleTouchPainter oldDelegate) =>
      oldDelegate.selectedCode != selectedCode ||
      oldDelegate.correctCode != correctCode ||
      oldDelegate.answered != answered;
}

List<Offset> _points(Size size) => [
  Offset(size.width * 0.2, size.height * 0.78),
  Offset(size.width * 0.78, size.height * 0.78),
  Offset(size.width * 0.48, size.height * 0.18),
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
