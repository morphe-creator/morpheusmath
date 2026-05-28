import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/permutation_gap_diagram.dart';

/// 비이웃 순열 — 간격 배치 풀이 도형
class PermutationGapDiagram extends StatelessWidget {
  const PermutationGapDiagram({super.key, required this.data});

  final PermutationGapDiagramData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: scaledSpacing(context, 8)),
      child: AspectRatio(
        aspectRatio: data.mode == PermutationGapMode.pairInLine ? 2.6 : 2.4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: CustomPaint(
            painter: _PermutationGapDiagramPainter(data),
          ),
        ),
      ),
    );
  }
}

class _PermutationGapDiagramPainter extends CustomPainter {
  _PermutationGapDiagramPainter(this.data);

  final PermutationGapDiagramData data;

  static const _otherColor = Color(0xFF81D4FA);
  static const _gapColor = Color(0xFFFFCC80);
  static const _chairEmpty = Color(0xFF455A64);
  static const _chairFilled = Color(0xFFAB47BC);

  @override
  void paint(Canvas canvas, Size size) {
    switch (data.mode) {
      case PermutationGapMode.pairInLine:
        _paintPairLine(canvas, size);
      case PermutationGapMode.chairsNonAdjacent:
        _paintChairs(canvas, size);
    }
  }

  void _paintPairLine(Canvas canvas, Size size) {
    _drawCaption(canvas, size, '간격 풀이: 나머지 배치 → 사이(_ )에 A·B 넣기');

    final others = data.otherCount;
    final gapCount = data.gapCount;
    final y = size.height * 0.58;
    final left = size.width * 0.06;
    final right = size.width * 0.94;
    final span = right - left;

    final unit = span / (others + gapCount);
    var x = left + unit / 2;

    final gapCenters = <double>[];
    final nodeCenters = <double>[];

    for (var i = 0; i < others; i++) {
      if (i == 0) {
        gapCenters.add(x - unit / 2);
      }
      nodeCenters.add(x);
      _drawCircle(
        canvas,
        Offset(x, y),
        11,
        fill: _otherColor.withValues(alpha: 0.25),
        stroke: _otherColor,
        label: '○',
      );
      x += unit;
      gapCenters.add(x - unit / 2);
    }

    for (final gx in gapCenters) {
      _drawGapSlot(canvas, Offset(gx, y), unit * 0.72);
    }

    if (gapCenters.length >= 2) {
      _drawGapSlot(
        canvas,
        Offset(gapCenters.first, y),
        unit * 0.72,
        highlight: true,
        label: 'A',
      );
      _drawGapSlot(
        canvas,
        Offset(gapCenters.last, y),
        unit * 0.72,
        highlight: true,
        label: 'B',
      );
    }

    _drawFormula(
      canvas,
      size,
      '${others}! × C($gapCount,2)×2!',
    );
  }

  void _paintChairs(Canvas canvas, Size size) {
    final chairs = data.chairs;
    final people = data.people;
    final gaps = data.gapCount;

    _drawCaption(canvas, size, '의자 $chairs개 · $people명 — 간격 $gaps곳에서 자리 선택');

    final y = size.height * 0.56;
    final left = size.width * 0.08;
    final right = size.width * 0.92;
    final step = (right - left) / (chairs - 1).clamp(1, 999);

    final pick = List.generate(
      people,
      (i) => (i * gaps / people).floor().clamp(0, gaps - 1),
    ).toSet().toList()
      ..sort();

    final occupiedChair = <int>{};
    for (var i = 0; i < pick.length; i++) {
      occupiedChair.add((pick[i] + i).clamp(0, chairs - 1));
    }

    for (var i = 0; i < chairs; i++) {
      final cx = left + step * i;
      final filled = occupiedChair.contains(i);
      _drawChair(
        canvas,
        Offset(cx, y),
        filled: filled,
      );
    }

    final gapY = y + 34;
    final gapLeft = left - step * 0.35;
    final gapRight = right + step * 0.35;
    final gapStep = (gapRight - gapLeft) / (gaps - 1).clamp(1, 999);
    for (var g = 0; g < gaps; g++) {
      final gx = gapLeft + gapStep * g;
      final chosen = g < pick.length;
      _drawGapSlot(
        canvas,
        Offset(gx, gapY),
        gapStep * 0.55,
        highlight: chosen,
        label: chosen ? '●' : null,
      );
    }

    _drawFormula(
      canvas,
      size,
      'C($gaps,$people) × $people!',
    );
  }

  void _drawCaption(Canvas canvas, Size size, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 16);
    painter.paint(canvas, Offset(8, 8));
  }

  void _drawFormula(Canvas canvas, Size size, String text) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: _gapColor.withValues(alpha: 0.95),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(size.width - painter.width - 10, size.height - 22),
    );
  }

  void _drawCircle(
    Canvas canvas,
    Offset center,
    double radius, {
    required Color fill,
    required Color stroke,
    String? label,
  }) {
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    if (label != null) {
      _drawCenteredText(canvas, center, label, stroke, 11);
    }
  }

  void _drawGapSlot(
    Canvas canvas,
    Offset center,
    double width, {
    bool highlight = false,
    String? label,
  }) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: width, height: 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = highlight
            ? _gapColor.withValues(alpha: 0.22)
            : Colors.white.withValues(alpha: 0.06),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = highlight ? _gapColor : Colors.white30
        ..style = PaintingStyle.stroke
        ..strokeWidth = highlight ? 1.8 : 1.0,
    );
    if (label != null) {
      _drawCenteredText(
        canvas,
        center,
        label,
        highlight ? _gapColor : Colors.white54,
        11,
      );
    } else {
      _drawCenteredText(canvas, center, '_', Colors.white38, 10);
    }
  }

  void _drawChair(Canvas canvas, Offset center, {required bool filled}) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 18, height: 22),
      const Radius.circular(3),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = filled
            ? _chairFilled.withValues(alpha: 0.35)
            : _chairEmpty.withValues(alpha: 0.45),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = filled ? _chairFilled : Colors.white30
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    if (filled) {
      _drawCenteredText(canvas, center, '●', _chairFilled, 10);
    }
  }

  void _drawCenteredText(
    Canvas canvas,
    Offset center,
    String text,
    Color color,
    double size,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _PermutationGapDiagramPainter oldDelegate) =>
      oldDelegate.data != data;
}
