import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

class TreeCountingDiagramData {
  const TreeCountingDiagramData({required this.levels});

  final List<List<String>> levels;

  int get total => levels.fold(1, (value, level) => value * level.length);
}

class TreeCountingDiagram extends StatelessWidget {
  const TreeCountingDiagram({
    super.key,
    required this.data,
    this.roomy = false,
  });

  final TreeCountingDiagramData data;

  /// 이론 페이지용. 끝가지가 겹치지 않게 높이를 늘린다.
  final bool roomy;

  int get _tallestColumn {
    var running = 1;
    var tallest = 1;
    for (final level in data.levels.take(3)) {
      if (level.isEmpty) continue;
      running *= level.length;
      if (running > tallest) tallest = running;
    }
    return tallest;
  }

  @override
  Widget build(BuildContext context) {
    final height = roomy
        ? 48.0 * (_tallestColumn + 1)
        : scaled(context, 210).clamp(160.0, 270.0).toDouble();
    final accent = const Color(0xFFA5D6A7);
    return Container(
      margin: EdgeInsets.only(top: scaledSpacing(context, 10)),
      padding: EdgeInsets.all(scaledSpacing(context, 10)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF102B2A).withValues(alpha: 0.86),
            const Color(0xFF1F2444).withValues(alpha: 0.84),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.36)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '수형도: 끝가지 ${data.total}개',
            style: TextStyle(
              color: accent,
              fontSize: scaled(context, 12.5).clamp(11.0, 14.0),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          SizedBox(
            height: height,
            child: CustomPaint(
              painter: _TreeCountingPainter(
                data,
                MediaQuery.textScalerOf(context),
              ),
              child: const SizedBox.expand(),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Text(
            '가지를 끝까지 따라간 하나의 경로가 경우 하나입니다.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.68),
              fontSize: scaled(context, 11).clamp(10.0, 12.0),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeCountingPainter extends CustomPainter {
  const _TreeCountingPainter(this.data, this.textScaler);

  final TreeCountingDiagramData data;
  final TextScaler textScaler;

  @override
  void paint(Canvas canvas, Size size) {
    final levels = data.levels.take(3).toList();
    if (levels.isEmpty) return;

    final paths = _paths(levels);
    final columns = levels.length + 1;
    final xStep = size.width / math.max(1, columns);
    final root = Offset(32, size.height / 2);
    final nodePaint = Paint()..color = const Color(0xFF80CBC4);
    final linePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;

    _drawNode(canvas, root, '시작', fill: const Color(0xFF263D4D));

    final levelPositions = <List<Offset>>[];
    for (var levelIndex = 0; levelIndex < levels.length; levelIndex++) {
      final labels = _expandedLabelsForLevel(paths, levelIndex);
      final x = xStep * (levelIndex + 1);
      final positions = <Offset>[];
      for (var i = 0; i < labels.length; i++) {
        final y = (i + 1) * size.height / (labels.length + 1);
        positions.add(Offset(x, y));
      }
      levelPositions.add(positions);
    }

    if (levelPositions.isNotEmpty) {
      for (final point in levelPositions.first) {
        canvas.drawLine(
          root.translate(28, 0),
          point.translate(-28, 0),
          linePaint,
        );
      }
    }
    for (var levelIndex = 1; levelIndex < levelPositions.length; levelIndex++) {
      final previous = levelPositions[levelIndex - 1];
      final current = levelPositions[levelIndex];
      final groupSize = current.length ~/ previous.length;
      for (var i = 0; i < previous.length; i++) {
        for (var j = 0; j < groupSize; j++) {
          final target = current[i * groupSize + j];
          canvas.drawLine(
            previous[i].translate(28, 0),
            target.translate(-28, 0),
            linePaint,
          );
        }
      }
    }

    for (var levelIndex = 0; levelIndex < levels.length; levelIndex++) {
      final labels = _expandedLabelsForLevel(paths, levelIndex);
      for (var i = 0; i < labels.length; i++) {
        final isLeaf = levelIndex == levels.length - 1;
        _drawNode(
          canvas,
          levelPositions[levelIndex][i],
          labels[i],
          fill: isLeaf ? const Color(0xFF2E4D36) : const Color(0xFF243B52),
          stroke: isLeaf
              ? nodePaint.color
              : Colors.white.withValues(alpha: 0.26),
        );
      }
    }
  }

  List<List<String>> _paths(List<List<String>> levels) {
    var result = <List<String>>[const []];
    for (final level in levels) {
      result = [
        for (final path in result)
          for (final label in level) [...path, label],
      ];
    }
    return result;
  }

  List<String> _expandedLabelsForLevel(List<List<String>> paths, int index) {
    if (index == paths.first.length - 1) {
      return [for (final path in paths) path.join('')];
    }
    final labels = <String>[];
    String? previousKey;
    for (final path in paths) {
      final key = path.take(index + 1).join('|');
      if (key != previousKey) {
        labels.add(path[index]);
        previousKey = key;
      }
    }
    return labels;
  }

  void _drawNode(
    Canvas canvas,
    Offset center,
    String label, {
    required Color fill,
    Color? stroke,
  }) {
    final rect = Rect.fromCenter(center: center, width: 56, height: 28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()..color = fill.withValues(alpha: 0.92),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()
        ..color = stroke ?? Colors.white.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.92),
          fontSize: textScaler.scale(11),
          fontWeight: FontWeight.w800,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: 50);
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _TreeCountingPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.textScaler != textScaler;
  }
}
