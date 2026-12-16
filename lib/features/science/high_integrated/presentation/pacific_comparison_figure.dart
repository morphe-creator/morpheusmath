import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Schematic, not observations or a depth/temperature scale.
class PacificComparisonFigure extends StatelessWidget {
  const PacificComparisonFigure({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '적도 태평양의 서쪽과 동쪽을 비교한 단면. '
        '(가)는 무역풍과 동쪽 용승 화살표가 길고 따뜻한 표층수가 서쪽에 두껍다. '
        '(나)는 두 화살표가 짧고 따뜻한 표층수가 동쪽까지 넓게 분포한다.',
    child: ExcludeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('적도 태평양 단면 모식도'),
          for (final (label, weak) in [('(가)', false), ('(나)', true)])
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('서태평양'),
                      Text(label),
                      const Text('동태평양'),
                    ],
                  ),
                  SizedBox(
                    height: 64,
                    width: double.infinity,
                    child: CustomPaint(painter: _PacificPainter(weak)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          const Text('주황: 따뜻한 표층수 · 파랑: 상대적으로 찬 해수'),
          const Text('가로 화살표: 무역풍 · 위쪽 화살표: 용승'),
          const Text('화살표 길이는 상대적 세기이며, 수온·깊이 눈금은 생략했어요.'),
        ],
      ),
    ),
  );
}

class _PacificPainter extends CustomPainter {
  const _PacificPainter(this.weak);
  final bool weak;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final fill = Paint();
    final stroke = Paint()
      ..color = const Color(0xFF26384A)
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    canvas.drawRect(
      Rect.fromLTRB(1, 20, w - 1, 63),
      fill..color = const Color(0xFFA3CDED),
    );
    final boundary = Path()
      ..moveTo(1, weak ? 45 : 51)
      ..cubicTo(
        w * .34,
        weak ? 45 : 47,
        w * .62,
        weak ? 42 : 35,
        w - 1,
        weak ? 37 : 24,
      );
    final warm = Path.from(boundary)
      ..lineTo(w - 1, 20)
      ..lineTo(1, 20)
      ..close();
    canvas.drawPath(warm, fill..color = const Color(0xFFF6B979));
    canvas.drawPath(
      boundary,
      Paint()
        ..color = const Color(0xFF536579)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    canvas.drawLine(Offset(1, 20), Offset(w - 1, 20), stroke);

    void arrow(Offset from, Offset to) {
      canvas.drawLine(from, to, stroke);
      final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
      for (final turn in [-.59, .59]) {
        final end =
            to - Offset(math.cos(angle + turn), math.sin(angle + turn)) * 6;
        canvas.drawLine(to, end, stroke);
      }
    }

    arrow(Offset(w * .75, 9), Offset(w * (weak ? .50 : .22), 9));
    arrow(Offset(w * .89, 60), Offset(w * .89, weak ? 46 : 28));
  }

  @override
  bool shouldRepaint(covariant _PacificPainter oldDelegate) =>
      weak != oldDelegate.weak;
}
