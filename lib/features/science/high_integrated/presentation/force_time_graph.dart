import 'dart:math' as math;

import 'package:flutter/material.dart';

typedef ForceInterval = ({int startMs, int endMs, int forceN});

/// An authored step graph. The stage plots all series on the same numeric axes.
class ForceTimeSeries {
  const ForceTimeSeries(this.label, this.intervals);
  final String label;
  final List<ForceInterval> intervals;

  int get endMs => intervals.last.endMs;

  // Each rectangle is N × ms. The UI never prints its area during the test.
  int get netNewtonMillis =>
      intervals.fold(0, (sum, s) => sum + (s.endMs - s.startMs) * s.forceN);

  static ForceTimeSeries parse(String label, String raw) {
    final rows = <ForceInterval>[];
    var expectedStart = 0;
    for (final row in raw.split(';')) {
      final parts = row.split(',').map((s) => int.tryParse(s.trim())).toList();
      if (parts.length != 3 || parts.any((v) => v == null)) {
        throw FormatException('힘–시간 구간 오류: $row');
      }
      final start = parts[0]!;
      final end = parts[1]!;
      final force = parts[2]!;
      if (start != expectedStart ||
          end <= start ||
          end > 12 ||
          force.abs() > 12) {
        throw FormatException('그래프는 0부터 연속된 구간과 제한된 축 범위가 필요합니다: $row');
      }
      rows.add((startMs: start, endMs: end, forceN: force));
      expectedStart = end;
    }
    return ForceTimeSeries(label, List.unmodifiable(rows));
  }
}

class ForceTimeGraphSet extends StatelessWidget {
  const ForceTimeGraphSet({
    super.key,
    required this.title,
    required this.series,
  });
  final String title;
  final List<ForceTimeSeries> series;

  @override
  Widget build(BuildContext context) {
    final labels = DefaultTextStyle.of(context).style;
    final maxTime = series.map((s) => s.endMs).reduce(math.max);
    final maxForce = math.max(
      2,
      series
          .expand((s) => s.intervals)
          .map((s) => s.forceN.abs())
          .reduce(math.max),
    );
    return Column(
      key: const ValueKey('force-time-graph-set'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          '모든 그래프에 같은 눈금을 썼어요. 오른쪽을 +로 정해 수레에 작용한 알짜힘을 나타냈어요. 기록이 끝난 뒤 힘은 0이에요.',
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 8.0;
            final columns = constraints.maxWidth >= 420 && series.length > 1
                ? 2
                : 1;
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              children: [
                for (final graph in series)
                  SizedBox(
                    width: width,
                    child: Semantics(
                      key: ValueKey('force-time-graph-${graph.label}'),
                      container: true,
                      image: true,
                      label:
                          '기록 ${graph.label}, 세로축 알짜힘 뉴턴, 가로축 시간 밀리초. '
                          '${graph.intervals.map((s) => "${s.startMs}에서 ${s.endMs} 밀리초까지 ${s.forceN} 뉴턴").join(". ")}.',
                      child: ExcludeSemantics(
                        child: Card(
                          color: const Color(0xfff7f4eb),
                          margin: const EdgeInsets.only(bottom: 6),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 7, 8, 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '기록 ${graph.label}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                SizedBox(
                                  height: 145,
                                  child: CustomPaint(
                                    painter: _ForcePainter(
                                      graph,
                                      maxTime,
                                      maxForce,
                                      labels,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ForcePainter extends CustomPainter {
  const _ForcePainter(this.graph, this.maxTime, this.maxForce, this.labels);
  final ForceTimeSeries graph;
  final int maxTime, maxForce;
  final TextStyle labels;

  void _text(
    Canvas canvas,
    String value,
    Offset point, {
    bool centered = false,
    double size = 10,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: labels.copyWith(
          color: const Color(0xff1d3a42),
          fontSize: size,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, point - Offset(centered ? painter.width / 2 : 0, 0));
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 30.0, top = 19.0, bottom = 33.0, right = 28.0;
    final plot = Rect.fromLTRB(
      left,
      top,
      size.width - right,
      size.height - bottom,
    );
    if (plot.width <= 0 || plot.height <= 0) return;
    double x(num t) => plot.left + plot.width * t / maxTime;
    double y(num f) => plot.center.dy - (plot.height / 2) * f / maxForce;
    final grid = Paint()
      ..color = const Color(0xffcbd8d5)
      ..strokeWidth = 0.7;
    final axis = Paint()
      ..color = const Color(0xff355b61)
      ..strokeWidth = 1.35;
    final curve = Paint()
      ..color = const Color(0xff175f5b)
      ..strokeWidth = 2.1
      ..style = PaintingStyle.stroke;
    final plus = Paint()..color = const Color(0x38218277);
    final minus = Paint()..color = const Color(0x42b85c30);
    for (var t = 0; t <= maxTime; t++) {
      canvas.drawLine(Offset(x(t), plot.top), Offset(x(t), plot.bottom), grid);
      if (maxTime <= 7 || t.isEven)
        _text(canvas, '$t', Offset(x(t), plot.bottom + 4), centered: true);
    }
    for (var f = -maxForce; f <= maxForce; f++) {
      canvas.drawLine(Offset(plot.left, y(f)), Offset(plot.right, y(f)), grid);
      if (f == 0 || f.isEven || maxForce <= 4) {
        _text(canvas, '$f', Offset(plot.left - 15, y(f) - 6), centered: true);
      }
    }
    for (final s in graph.intervals) {
      if (s.forceN == 0) continue;
      canvas.drawRect(
        Rect.fromLTRB(
          x(s.startMs),
          math.min(y(s.forceN), y(0)),
          x(s.endMs),
          math.max(y(s.forceN), y(0)),
        ),
        s.forceN > 0 ? plus : minus,
      );
    }
    canvas.drawLine(
      Offset(plot.left, plot.top),
      Offset(plot.left, plot.bottom),
      axis,
    );
    canvas.drawLine(Offset(plot.left, y(0)), Offset(plot.right, y(0)), axis);
    final path = Path()..moveTo(x(0), y(0));
    for (final s in graph.intervals) {
      path.lineTo(x(s.startMs), y(s.forceN));
      path.lineTo(x(s.endMs), y(s.forceN));
    }
    path.lineTo(x(graph.endMs), y(0));
    path.lineTo(x(maxTime), y(0));
    canvas.drawPath(path, curve);
    _text(canvas, 'F (N)', const Offset(4, 0));
    _text(canvas, 't (ms)', Offset(size.width - 38, plot.bottom + 17), size: 9);
  }

  @override
  bool shouldRepaint(_ForcePainter oldDelegate) =>
      oldDelegate.labels != labels ||
      oldDelegate.graph != graph ||
      oldDelegate.maxTime != maxTime ||
      oldDelegate.maxForce != maxForce;
}
