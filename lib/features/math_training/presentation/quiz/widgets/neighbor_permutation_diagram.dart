import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

enum NeighborPermutationMode { adjacentBlock, nonAdjacentGap, splitCases }

class NeighborPermutationDiagramData {
  const NeighborPermutationDiagramData({
    required this.mode,
    required this.totalPeople,
    this.labels = const ['A', 'B'],
  });

  final NeighborPermutationMode mode;
  final int totalPeople;
  final List<String> labels;

  int get blockCount => totalPeople - labels.length + 1;
  int get otherCount => totalPeople - labels.length;
  int get gapCount => otherCount + 1;
}

class NeighborPermutationDiagram extends StatelessWidget {
  const NeighborPermutationDiagram({super.key, required this.data});

  final NeighborPermutationDiagramData data;

  @override
  Widget build(BuildContext context) {
    final accent = data.mode == NeighborPermutationMode.adjacentBlock
        ? const Color(0xFFFFB74D)
        : const Color(0xFF90CAF9);
    return Container(
      margin: EdgeInsets.only(top: scaledSpacing(context, 10)),
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF2C2342).withValues(alpha: 0.88),
            const Color(0xFF123244).withValues(alpha: 0.84),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data.mode == NeighborPermutationMode.adjacentBlock
                ? '${data.labels.join('·')}를 한 블록으로 묶어 세기'
                : data.mode == NeighborPermutationMode.nonAdjacentGap
                ? '나머지를 먼저 세우고 사이 간격에 끼워 넣기'
                : '이웃 / 비이웃 두 경우로 나누어 더하기',
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 12.5).clamp(11.0, 14.0),
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 8)),
          SizedBox(
            height: scaled(context, 92).clamp(76.0, 112.0).toDouble(),
            child: CustomPaint(
              painter: _NeighborPermutationPainter(data, accent),
              child: const SizedBox.expand(),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Text(
            data.mode == NeighborPermutationMode.adjacentBlock
                ? '손잡은 두 사람을 한 덩어리로 보고, 블록 안에서는 서로 자리를 바꿀 수 있습니다.'
                : data.mode == NeighborPermutationMode.nonAdjacentGap
                ? 'A와 B가 이웃하지 않으려면 나머지 사람 사이의 서로 다른 간격에 넣습니다.'
                : '이웃하는 경우와 이웃하지 않는 경우는 겹치지 않으므로 합의 법칙으로 더합니다.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: scaled(context, 11).clamp(10.0, 12.0),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _NeighborPermutationPainter extends CustomPainter {
  const _NeighborPermutationPainter(this.data, this.accent);

  final NeighborPermutationDiagramData data;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    switch (data.mode) {
      case NeighborPermutationMode.adjacentBlock:
        _paintAdjacent(canvas, size);
      case NeighborPermutationMode.nonAdjacentGap:
        _paintNonAdjacent(canvas, size);
      case NeighborPermutationMode.splitCases:
        _paintSplitCases(canvas, size);
    }
  }

  void _paintSplitCases(Canvas canvas, Size size) {
    final y = size.height * 0.5;
    final leftBox = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.06, y - 28, size.width * 0.32, 56),
      const Radius.circular(14),
    );
    final rightBox = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.56, y - 28, size.width * 0.36, 56),
      const Radius.circular(14),
    );
    for (final rect in [leftBox, rightBox]) {
      canvas.drawRRect(
        rect,
        Paint()..color = Colors.white.withValues(alpha: 0.08),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = accent.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    final a = Offset(size.width * 0.16, y + 3);
    final b = Offset(size.width * 0.25, y + 3);
    _drawPerson(canvas, a, 'A', accent);
    _drawPerson(canvas, b, 'B', accent);
    canvas.drawLine(
      a.translate(13, 2),
      b.translate(-13, 2),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    _drawText(
      canvas,
      '이웃',
      Offset(size.width * 0.17, y - 25),
      Colors.white70,
      10,
    );

    final gapBase = size.width * 0.63;
    for (var i = 0; i < 3; i++) {
      _drawPerson(
        canvas,
        Offset(gapBase + i * 28, y + 3),
        '○',
        const Color(0xFF80DEEA),
      );
    }
    _drawGap(canvas, Offset(gapBase - 18, y + 3), 'A');
    _drawGap(canvas, Offset(gapBase + 66, y + 3), 'B');
    _drawText(
      canvas,
      '비이웃',
      Offset(size.width * 0.68, y - 25),
      Colors.white70,
      10,
    );
    _drawText(canvas, '+', Offset(size.width * 0.47, y - 8), accent, 20);
    _drawText(
      canvas,
      '겹치지 않는 두 경우를 더해요',
      Offset(10, size.height - 18),
      accent,
      11,
    );
  }

  void _paintAdjacent(Canvas canvas, Size size) {
    final y = size.height * 0.52;
    final blockW = size.width * 0.24;
    final startX = size.width * 0.08;
    final blockRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(startX, y - 24, blockW, 48),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      blockRect,
      Paint()..color = accent.withValues(alpha: 0.18),
    );
    canvas.drawRRect(
      blockRect,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final a = Offset(startX + blockW * 0.34, y);
    final b = Offset(startX + blockW * 0.66, y);
    _drawPerson(canvas, a, data.labels.first, accent);
    _drawPerson(canvas, b, data.labels.last, accent);
    canvas.drawLine(
      a.translate(13, 2),
      b.translate(-13, 2),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    final otherStart = startX + blockW + size.width * 0.1;
    final count = (data.blockCount - 1).clamp(1, 5);
    final step = (size.width - otherStart - 16) / count;
    for (var i = 0; i < count; i++) {
      _drawPerson(
        canvas,
        Offset(otherStart + step * (i + 0.4), y),
        '○',
        const Color(0xFF80DEEA),
      );
    }
    _drawText(
      canvas,
      '${data.blockCount}! × ${data.labels.length}!',
      Offset(size.width - 96, size.height - 20),
      accent,
      12,
    );
  }

  void _paintNonAdjacent(Canvas canvas, Size size) {
    final y = size.height * 0.48;
    final left = size.width * 0.1;
    final right = size.width * 0.9;
    final others = data.otherCount.clamp(2, 6);
    final step = (right - left) / (others - 1);
    final gapCenters = <Offset>[];

    for (var i = 0; i < others; i++) {
      final center = Offset(left + step * i, y);
      if (i == 0) gapCenters.add(center.translate(-step * 0.45, 0));
      _drawPerson(canvas, center, '○', const Color(0xFF80DEEA));
      gapCenters.add(center.translate(step * 0.45, 0));
    }

    for (var i = 0; i < gapCenters.length; i++) {
      final chosen = i == 1 || i == gapCenters.length - 2;
      _drawGap(
        canvas,
        gapCenters[i],
        chosen ? data.labels[i == 1 ? 0 : 1] : null,
      );
    }

    _drawText(
      canvas,
      '${data.otherCount}! × C(${data.gapCount},2) × 2!',
      Offset(size.width - 142, size.height - 20),
      accent,
      12,
    );
  }

  void _drawPerson(Canvas canvas, Offset center, String label, Color color) {
    canvas.drawCircle(
      center,
      13,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      center,
      13,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawText(canvas, label, center - const Offset(5, 7), Colors.white, 12);
  }

  void _drawGap(Canvas canvas, Offset center, String? label) {
    final rect = Rect.fromCenter(center: center, width: 22, height: 34);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(7)),
      Paint()
        ..color = (label == null
            ? Colors.white24
            : accent.withValues(alpha: 0.22)),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(7)),
      Paint()
        ..color = label == null ? Colors.white38 : accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _drawText(
      canvas,
      label ?? '_',
      center - const Offset(4, 7),
      Colors.white,
      12,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset offset,
    Color color,
    double size,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _NeighborPermutationPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.accent != accent;
  }
}
