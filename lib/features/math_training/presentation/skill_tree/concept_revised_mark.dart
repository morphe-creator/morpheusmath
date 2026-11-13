import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 개념 정리를 마친 단원. 트리 칸 오른쪽 위와 단원 팝업에서만 보인다.
///
/// 예전의 노란 동그라미를 살짝 남기고, 그 위에 같은 우주 테마 금색의 작은 별을 올린다.
class ConceptRevisedMark extends StatelessWidget {
  const ConceptRevisedMark({super.key, required this.levelId});

  final String levelId;

  static const label = '개념 설명을 다듬은 단원';

  static const Color fill = Color(0xFFE4C15A);
  static const Color edge = Color(0xFF2C2416);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Semantics(
        label: label,
        child: CustomPaint(
          key: ValueKey('concept-revised-$levelId'),
          size: const Size(9, 9),
          painter: const _ConceptRevisedStarPainter(),
        ),
      ),
    );
  }
}

class _ConceptRevisedStarPainter extends CustomPainter {
  const _ConceptRevisedStarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(size.width, size.height) / 2;

    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()..color = ConceptRevisedMark.fill.withValues(alpha: 0.38),
    );

    final outer = r * 0.92;
    final inner = outer * 0.42;
    final path = Path();
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final b = a + math.pi / 5;
      final ox = cx + outer * math.cos(a);
      final oy = cy + outer * math.sin(a);
      final ix = cx + inner * math.cos(b);
      final iy = cy + inner * math.sin(b);
      if (i == 0) {
        path.moveTo(ox, oy);
      } else {
        path.lineTo(ox, oy);
      }
      path.lineTo(ix, iy);
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = ConceptRevisedMark.fill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = ConceptRevisedMark.edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
