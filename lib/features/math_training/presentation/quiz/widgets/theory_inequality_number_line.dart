import 'package:flutter/material.dart';

/// 부등식 해의 수직선 표현.
enum IneqLineStyle {
  /// x > a  (열린 원, 오른쪽)
  openRight,

  /// x ≥ a
  closedRight,

  /// x < a
  openLeft,

  /// x ≤ a
  closedLeft,

  /// a < x < b  (양쪽 열림)
  openInterval,

  /// a ≤ x ≤ b
  closedInterval,

  /// a ≤ x < b
  leftClosedRightOpen,

  /// |x| > a  → 바깥 두 반직선
  outsideOpen,

  /// |x| ≥ a
  outsideClosed,
}

class TheoryInequalityNumberLine extends StatelessWidget {
  const TheoryInequalityNumberLine({
    super.key,
    required this.style,
    required this.a,
    this.b,
    this.minV = -5,
    this.maxV = 5,
    this.title = '',
    this.body = '',
    this.formula = '',
  });

  final IneqLineStyle style;
  final double a;
  final double? b;
  final double minV;
  final double maxV;
  final String title;
  final String body;
  final String formula;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty)
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF80DEEA),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.3,
                    ),
                  ),
                if (formula.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    formula,
                    style: const TextStyle(
                      color: Color(0xFFFFF59D),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: const TextStyle(
                      color: Color(0xFFFFE082),
                      fontSize: 12.5,
                      height: 1.35,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 6,
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            clipBehavior: Clip.hardEdge,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth.clamp(140.0, 420.0);
                final h = c.maxHeight.clamp(90.0, 220.0);
                return Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: w,
                      height: h,
                      child: CustomPaint(
                        painter: _IneqNumberLinePainter(
                          style: style,
                          a: a,
                          b: b,
                          minV: minV,
                          maxV: maxV,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _IneqNumberLinePainter extends CustomPainter {
  _IneqNumberLinePainter({
    required this.style,
    required this.a,
    required this.b,
    required this.minV,
    required this.maxV,
  });

  final IneqLineStyle style;
  final double a;
  final double? b;
  final double minV;
  final double maxV;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.55;
    final left = 18.0;
    final right = size.width - 18.0;
    double map(double v) =>
        left + (right - left) * ((v - minV) / (maxV - minV));

    final axis = Paint()
      ..color = Colors.white60
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(left, y), Offset(right, y), axis);
    // arrows
    _arrow(canvas, Offset(right - 10, y), true);
    _arrow(canvas, Offset(left + 10, y), false);

    final tickPaint = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.2;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var v = minV.ceil(); v <= maxV.floor(); v++) {
      final x = map(v.toDouble());
      canvas.drawLine(Offset(x, y - 6), Offset(x, y + 6), tickPaint);
      tp.text = TextSpan(
        text: '$v',
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      );
      tp.layout();
      tp.paint(canvas, Offset(x - tp.width / 2, y + 10));
    }

    final shade = Paint()
      ..color = const Color(0xFF4FC3F7).withValues(alpha: 0.55)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.butt;

    void shadeSeg(double x0, double x1) {
      canvas.drawLine(Offset(x0, y), Offset(x1, y), shade);
    }

    void endpoint(double v, {required bool closed}) {
      final x = map(v);
      final fill = Paint()
        ..color = closed ? const Color(0xFFFFF59D) : const Color(0xFF1A2332)
        ..style = PaintingStyle.fill;
      final stroke = Paint()
        ..color = const Color(0xFFFFF59D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;
      canvas.drawCircle(Offset(x, y), 7, fill);
      canvas.drawCircle(Offset(x, y), 7, stroke);
    }

    switch (style) {
      case IneqLineStyle.openRight:
        shadeSeg(map(a) + 7, right - 4);
        endpoint(a, closed: false);
      case IneqLineStyle.closedRight:
        shadeSeg(map(a), right - 4);
        endpoint(a, closed: true);
      case IneqLineStyle.openLeft:
        shadeSeg(left + 4, map(a) - 7);
        endpoint(a, closed: false);
      case IneqLineStyle.closedLeft:
        shadeSeg(left + 4, map(a));
        endpoint(a, closed: true);
      case IneqLineStyle.openInterval:
        final bb = b ?? a + 2;
        shadeSeg(map(a) + 7, map(bb) - 7);
        endpoint(a, closed: false);
        endpoint(bb, closed: false);
      case IneqLineStyle.closedInterval:
        final bb = b ?? a + 2;
        shadeSeg(map(a), map(bb));
        endpoint(a, closed: true);
        endpoint(bb, closed: true);
      case IneqLineStyle.leftClosedRightOpen:
        final bb = b ?? a + 2;
        shadeSeg(map(a), map(bb) - 7);
        endpoint(a, closed: true);
        endpoint(bb, closed: false);
      case IneqLineStyle.outsideOpen:
        final aa = a.abs();
        shadeSeg(left + 4, map(-aa) - 7);
        shadeSeg(map(aa) + 7, right - 4);
        endpoint(-aa, closed: false);
        endpoint(aa, closed: false);
      case IneqLineStyle.outsideClosed:
        final aa = a.abs();
        shadeSeg(left + 4, map(-aa));
        shadeSeg(map(aa), right - 4);
        endpoint(-aa, closed: true);
        endpoint(aa, closed: true);
    }

    // legend
    tp.text = const TextSpan(
      text: '○ 미포함   ● 포함   파란 선 = 해',
      style: TextStyle(color: Colors.white54, fontSize: 10),
    );
    tp.layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, 8));
  }

  void _arrow(Canvas canvas, Offset tip, bool toRight) {
    final path = Path();
    if (toRight) {
      path.moveTo(tip.dx, tip.dy);
      path.lineTo(tip.dx - 8, tip.dy - 5);
      path.lineTo(tip.dx - 8, tip.dy + 5);
    } else {
      path.moveTo(tip.dx, tip.dy);
      path.lineTo(tip.dx + 8, tip.dy - 5);
      path.lineTo(tip.dx + 8, tip.dy + 5);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = Colors.white60);
  }

  @override
  bool shouldRepaint(covariant _IneqNumberLinePainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.a != a ||
      oldDelegate.b != b ||
      oldDelegate.minV != minV ||
      oldDelegate.maxV != maxV;
}
