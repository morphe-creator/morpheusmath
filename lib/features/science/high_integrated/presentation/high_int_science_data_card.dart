/// 연습 문제 자료 카드: 표 · 꺾은선 그래프(점·축만 — 정답 표시나 보조선 없음).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/high_integrated/domain/high_int_science_models.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_flow.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/high_int_science_widgets.dart';

class HighIntSciTableCard extends StatelessWidget {
  const HighIntSciTableCard({super.key, required this.table, required this.accent});

  final HighIntSciTable table;
  final int accent;

  @override
  Widget build(BuildContext context) {
    const cellStyle = TextStyle(color: StudyColors.ink, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3);
    Widget cell(String s, {bool head = false}) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Text(s, textAlign: TextAlign.center, style: head ? cellStyle.copyWith(fontWeight: FontWeight.w900) : cellStyle),
        );
    return Column(
      key: const ValueKey('high-is-table'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (table.title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(table.title, style: const TextStyle(color: StudyColors.inkSoft, fontSize: 14, fontWeight: FontWeight.w800)),
          ),
        Table(
          border: TableBorder.all(color: StudyColors.line, borderRadius: BorderRadius.circular(10)),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              decoration: BoxDecoration(color: HighIntSciColors.tint(accent), borderRadius: const BorderRadius.vertical(top: Radius.circular(10))),
              children: [for (final h in table.headers) cell(h, head: true)],
            ),
            for (final r in table.rows) TableRow(children: [for (final c in r) cell(c)]),
          ],
        ),
      ],
    );
  }
}

class HighIntSciGraphCard extends StatelessWidget {
  const HighIntSciGraphCard({super.key, required this.graph, required this.accent});

  final HighIntSciGraph graph;
  final int accent;

  static const palette = [Color(0xFF2266AA), Color(0xFFC0502A), Color(0xFF2E7D4F), Color(0xFF7A4FB0)];

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final base = DefaultTextStyle.of(context).style;
    // 낮은 가로 화면에서는 그래프를 납작하게 해 스크롤을 줄인다.
    final ratio = MediaQuery.sizeOf(context).height < 520 ? 2.3 : 1.8;
    return Column(
      key: const ValueKey('high-is-graph'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (graph.title.isNotEmpty)
          Text(graph.title, style: const TextStyle(color: StudyColors.inkSoft, fontSize: 14, fontWeight: FontWeight.w800)),
        if (graph.series.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Wrap(spacing: 12, runSpacing: 4, children: [
              for (var i = 0; i < graph.series.length; i++)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 14, height: 4, color: palette[i % palette.length]),
                  const SizedBox(width: 4),
                  Text(graph.series[i].name, style: const TextStyle(color: StudyColors.ink, fontSize: 13, fontWeight: FontWeight.w800)),
                ]),
            ]),
          ),
        const SizedBox(height: 6),
        AspectRatio(
          aspectRatio: ratio,
          child: CustomPaint(painter: _GraphPainter(graph, scaler.scale(12), base)),
        ),
      ],
    );
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.g, this.font, this.base);

  final HighIntSciGraph g;
  final double font;
  final TextStyle base;

  double _niceStep(double range) {
    final raw = range / 5;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final m in [1, 2, 2.5, 5, 10]) {
      if (raw <= m * mag) return m * mag;
    }
    return 10 * mag;
  }

  TextPainter _tp(String s, {bool bold = false}) => TextPainter(
        text: TextSpan(text: s, style: base.copyWith(color: StudyColors.ink, fontSize: font, fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final xs = [for (final s in g.series) ...s.xs];
    final ys = [for (final s in g.series) ...s.ys];
    if (xs.isEmpty) return;
    final xLo = xs.reduce(math.min);
    final xMax = xs.reduce(math.max);
    // 연도처럼 0에서 먼 자료는 자료 최솟값부터 그린다.
    final xMin = xLo > 0 && xLo > (xMax - xLo) ? xLo : math.min(0.0, xLo);
    final yLo = ys.reduce(math.min);
    final yHi = ys.reduce(math.max);
    final yStep = _niceStep(math.max(1e-6, yHi - math.min(0.0, yLo)));
    final yMin = yLo >= 0 ? 0.0 : (yLo / yStep).floor() * yStep;
    final yMax = (yHi / yStep).ceil() * yStep;
    final yLabelW = [for (var v = yMin; v <= yMax + 1e-9; v += yStep) _tp(highIntSciNum(v)).width].reduce(math.max);
    final left = yLabelW + 8;
    final bottom = font * 3.0 + 6;
    final top = font * 2.1;
    final right = 10.0;
    final w = size.width - left - right;
    final h = size.height - top - bottom;
    if (w <= 10 || h <= 10) return;
    double px(double x) => left + (x - xMin) / (xMax - xMin == 0 ? 1 : xMax - xMin) * w;
    double py(double y) => top + h - (y - yMin) / (yMax - yMin == 0 ? 1 : yMax - yMin) * h;

    final grid = Paint()
      ..color = const Color(0xFFEAE5DA)
      ..strokeWidth = 1;
    final axis = Paint()
      ..color = StudyColors.inkSoft
      ..strokeWidth = 1.6;
    for (var v = yMin; v <= yMax + 1e-9; v += yStep) {
      canvas.drawLine(Offset(left, py(v)), Offset(left + w, py(v)), grid);
      final t = _tp(highIntSciNum(v));
      t.paint(canvas, Offset(left - 6 - t.width, py(v) - t.height / 2));
    }
    // x 눈금: 자료의 x 값(겹치면 건너뜀).
    final ticks = {...xs}.toList()..sort();
    var lastRight = -1e9;
    for (final x in ticks) {
      final t = _tp(highIntSciNum(x));
      final cx = px(x);
      canvas.drawLine(Offset(cx, top + h), Offset(cx, top + h + 4), axis);
      if (cx - t.width / 2 > lastRight + 4) {
        t.paint(canvas, Offset(cx - t.width / 2, top + h + 5));
        lastRight = cx + t.width / 2;
      }
    }
    canvas.drawLine(Offset(left, top), Offset(left, top + h), axis);
    canvas.drawLine(Offset(left, top + h), Offset(left + w, top + h), axis);
    final xl = _tp(g.xLabel, bold: true);
    xl.paint(canvas, Offset(left + w - xl.width, size.height - xl.height));
    final yl = _tp(g.yLabel, bold: true);
    yl.paint(canvas, const Offset(0, 0));

    for (var i = 0; i < g.series.length; i++) {
      final s = g.series[i];
      final c = HighIntSciGraphCard.palette[i % HighIntSciGraphCard.palette.length];
      final line = Paint()
        ..color = c
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke;
      final path = Path();
      for (var k = 0; k < s.xs.length; k++) {
        final o = Offset(px(s.xs[k]), py(s.ys[k]));
        k == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, line);
      for (var k = 0; k < s.xs.length; k++) {
        canvas.drawCircle(Offset(px(s.xs[k]), py(s.ys[k])), 3.6, Paint()..color = c);
      }
    }
  }

  @override
  bool shouldRepaint(_GraphPainter old) => old.g != g || old.font != font || old.base != base;
}

/// 합답형 <보기> 상자: 가운데 「<보기>」 머리표 + ㄱ · ㄴ · ㄷ 글. 답 표시·강조 없음(풀이 단서 없음).
class HighIntSciBogiBox extends StatelessWidget {
  const HighIntSciBogiBox({super.key, required this.statements, required this.accent});

  static const letters = ['ㄱ', 'ㄴ', 'ㄷ'];

  final List<String> statements;
  final int accent;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: StudyColors.ink, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4);
    return Container(
      key: const ValueKey('high-is-bogi'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: StudyColors.inkSoft, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(color: HighIntSciColors.tint(accent), borderRadius: BorderRadius.circular(8)),
              child: const Text('<보기>', style: TextStyle(color: StudyColors.ink, fontSize: 14, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < statements.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 26, child: Text('${letters[i]}.', style: style.copyWith(fontWeight: FontWeight.w900))),
                  Expanded(child: Text(statements[i], key: ValueKey('high-is-bogi-$i'), style: style)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
