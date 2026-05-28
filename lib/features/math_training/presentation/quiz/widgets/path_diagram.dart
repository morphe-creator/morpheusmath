import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/domain/path_finding_problem.dart';

/// 길찾기: 구간별 직선(1)·곡선(1~4) 경로를 그림으로 표시
class PathDiagram extends StatelessWidget {
  const PathDiagram({super.key, required this.data});

  final PathFindingExtras data;

  @override
  Widget build(BuildContext context) {
    final aspect = switch (data.layout) {
      PathFindingLayout.abc => 2.4,
      PathFindingLayout.abcd => 2.8,
      PathFindingLayout.roundTrip => 3.2,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AspectRatio(
        aspectRatio: aspect,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: CustomPaint(
            painter: _PathDiagramPainter(data),
          ),
        ),
      ),
    );
  }
}

class _PathDiagramPainter extends CustomPainter {
  _PathDiagramPainter(this.data);

  final PathFindingExtras data;

  static const _straightColor = Color(0xFF81D4FA);
  static const _curveColor = Color(0xFFFFCC80);

  @override
  void paint(Canvas canvas, Size size) {
    _drawLegend(canvas, size);

    final labels = data.nodeLabels;
    final padding = 28.0;
    final y = size.height * 0.58;
    final xs = List.generate(
      labels.length,
      (i) => padding + (size.width - padding * 2) * i / (labels.length - 1),
    );

    for (var i = 0; i < data.segments.length; i++) {
      final seg = data.segments[i];
      _drawSegment(
        canvas: canvas,
        from: Offset(xs[i], y),
        to: Offset(xs[i + 1], y),
        straight: seg.straight,
        curve: seg.curve,
      );
    }

    for (var i = 0; i < labels.length; i++) {
      _drawNode(canvas, Offset(xs[i], y), labels[i]);
    }
  }

  void _drawLegend(Canvas canvas, Size size) {
    const y = 14.0;
    _legendItem(canvas, Offset(16, y), _straightColor, '직선');
    _legendItem(canvas, Offset(72, y), _curveColor, '곡선');
  }

  void _legendItem(Canvas canvas, Offset at, Color color, String label) {
    canvas.drawLine(
      at,
      at + const Offset(18, 0),
      Paint()
        ..color = color
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    _drawText(canvas, label, at + const Offset(22, -5), 10, Colors.white60);
  }

  void _drawSegment({
    required Canvas canvas,
    required Offset from,
    required Offset to,
    required int straight,
    required int curve,
  }) {
    if (straight > 0) {
      final paint = Paint()
        ..color = _straightColor.withValues(alpha: 0.95)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      _drawStraightPaths(canvas, from, to, straight, paint);
    }
    if (curve > 0) {
      final paint = Paint()
        ..color = _curveColor.withValues(alpha: 0.95)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      _drawCurvePaths(canvas, from, to, curve, paint);
    }
  }

  void _drawStraightPaths(
    Canvas canvas,
    Offset from,
    Offset to,
    int count,
    Paint paint,
  ) {
    final dir = to - from;
    final length = dir.distance;
    if (length == 0) return;
    final unit = dir / length;
    final perp = Offset(-unit.dy, unit.dx);

    for (var i = 0; i < count; i++) {
      final spread = count == 1 ? 0.0 : (i - (count - 1) / 2) * 10.0;
      final offset = perp * spread;
      canvas.drawLine(from + offset, to + offset, paint);
    }
  }

  void _drawCurvePaths(
    Canvas canvas,
    Offset from,
    Offset to,
    int count,
    Paint paint,
  ) {
    final mid = Offset((from.dx + to.dx) / 2, (from.dy + to.dy) / 2);
    final dir = to - from;
    final length = dir.distance;
    if (length == 0) return;
    final perp = Offset(-dir.dy / length, dir.dx / length);

    for (var i = 0; i < count; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      final bulge = 18.0 + (i ~/ 2) * 14.0;
      final control = mid + perp * side * bulge;
      final path = Path()
        ..moveTo(from.dx, from.dy)
        ..quadraticBezierTo(control.dx, control.dy, to.dx, to.dy);
      canvas.drawPath(path, paint);
    }
  }

  void _drawNode(Canvas canvas, Offset center, String label) {
    canvas.drawCircle(
      center,
      16,
      Paint()..color = const Color(0xFF1B5E20).withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      center,
      16,
      Paint()
        ..color = Colors.lightGreenAccent.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawText(
      canvas,
      label,
      center + const Offset(-5, -7),
      14,
      Colors.white,
      bold: true,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset at,
    double size,
    Color color, {
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
  }

  @override
  bool shouldRepaint(covariant _PathDiagramPainter oldDelegate) =>
      oldDelegate.data.layout != data.layout ||
      oldDelegate.data.segments != data.segments;
}
