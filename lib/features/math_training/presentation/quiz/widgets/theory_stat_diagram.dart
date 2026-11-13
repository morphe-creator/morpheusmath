import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 중등 통계(M-ST) 개념 이론용 시각 패널.
enum TheoryStatKind {
  tally,
  freqTable,
  histogram,
  relative,
  mean,
  medianMode,
  spread,
  scatter,
  stemLeaf,
  frequencyPolygon,
}

class TheoryStatDiagram extends StatelessWidget {
  const TheoryStatDiagram({
    super.key,
    required this.kind,
    this.title = '',
    this.body = '',
  });

  final TheoryStatKind kind;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty || body.isNotEmpty)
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
        if (title.isNotEmpty || body.isNotEmpty) const SizedBox(width: 6),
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
                final w = c.maxWidth.clamp(120.0, 400.0);
                final h = c.maxHeight.clamp(100.0, 280.0);
                return Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: w,
                      height: h,
                      child: CustomPaint(
                        painter: _TheoryStatPainter(kind),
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

class _TheoryStatPainter extends CustomPainter {
  _TheoryStatPainter(this.kind);

  final TheoryStatKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final pad = 12.0;
    final r = Rect.fromLTWH(
      pad,
      pad,
      size.width - pad * 2,
      size.height - pad * 2,
    );
    switch (kind) {
      case TheoryStatKind.tally:
        _paintTally(canvas, r);
      case TheoryStatKind.freqTable:
        _paintFreqTable(canvas, r);
      case TheoryStatKind.histogram:
        _paintHistogram(canvas, r);
      case TheoryStatKind.relative:
        _paintRelative(canvas, r);
      case TheoryStatKind.mean:
        _paintMean(canvas, r);
      case TheoryStatKind.medianMode:
        _paintMedianMode(canvas, r);
      case TheoryStatKind.spread:
        _paintSpread(canvas, r);
      case TheoryStatKind.scatter:
        _paintScatter(canvas, r);
      case TheoryStatKind.stemLeaf:
        _paintStemLeaf(canvas, r);
      case TheoryStatKind.frequencyPolygon:
        _paintFrequencyPolygon(canvas, r);
    }
  }

  void _paintTally(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '자료: 2, 3, 2, 5, 2, 3, 4');
    final items = [('2', 3), ('3', 2), ('4', 1), ('5', 1)];
    final rowH = (r.height - 28) / items.length;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < items.length; i++) {
      final y = r.top + 24 + i * rowH + rowH * 0.25;
      tp.text = TextSpan(
        text: '${items[i].$1} : ',
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.bold,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(r.left + 8, y));
      final marks = List.filled(items[i].$2, '│').join(' ');
      tp.text = TextSpan(
        text: marks,
        style: const TextStyle(
          color: Color(0xFFFFF59D),
          fontSize: 14,
          fontWeight: FontWeight.w800,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(r.left + 40, y));
    }
  }

  void _paintFreqTable(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '계급은 이상 · 미만');
    final headers = ['계급', '도수'];
    final rows = [
      ['10≤x<20', '3'],
      ['20≤x<30', '5'],
      ['30≤x<40', '4'],
      ['40≤x<50', '2'],
    ];
    final classW = r.width * 0.66;
    final rowH = (r.height - 28) / (rows.length + 1);
    final paint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final tableTop = r.top + 22;
    final tableH = rowH * (rows.length + 1);
    canvas.drawRect(Rect.fromLTWH(r.left, tableTop, r.width, tableH), paint);
    canvas.drawLine(
      Offset(r.left + classW, tableTop),
      Offset(r.left + classW, tableTop + tableH),
      paint,
    );
    for (var i = 1; i <= rows.length; i++) {
      final y = tableTop + i * rowH;
      canvas.drawLine(Offset(r.left, y), Offset(r.right, y), paint);
    }
    final tp = TextPainter(textDirection: TextDirection.ltr);
    void cell(String t, double cx, double cy, {bool bold = false}) {
      tp.text = TextSpan(
        text: t,
        style: TextStyle(
          color: bold ? const Color(0xFF80DEEA) : Colors.white,
          fontSize: bold ? 12 : 11,
          fontWeight: bold ? FontWeight.bold : FontWeight.w600,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
    }

    final freqMid = r.left + classW + (r.width - classW) / 2;
    cell(headers[0], r.left + classW / 2, tableTop + rowH / 2, bold: true);
    cell(headers[1], freqMid, tableTop + rowH / 2, bold: true);
    for (var i = 0; i < rows.length; i++) {
      final cy = tableTop + (i + 1.5) * rowH;
      cell(rows[i][0], r.left + classW / 2, cy);
      cell(rows[i][1], freqMid, cy);
    }
  }

  void _paintHistogram(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '히스토그램');
    final freqs = [3, 5, 4, 2];
    final labels = ['10', '20', '30', '40', '50'];
    final maxF = freqs.reduce(math.max).toDouble();
    final chart = Rect.fromLTRB(
      r.left + 28,
      r.top + 28,
      r.right - 8,
      r.bottom - 28,
    );
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(chart.left, chart.bottom),
      Offset(chart.right, chart.bottom),
      axis,
    );
    canvas.drawLine(
      Offset(chart.left, chart.top),
      Offset(chart.left, chart.bottom),
      axis,
    );
    final barW = chart.width / freqs.length;
    final barPaint = Paint()
      ..color = const Color(0xFF4FC3F7).withValues(alpha: 0.85);
    final border = Paint()
      ..color = Colors.white70
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < freqs.length; i++) {
      final h = chart.height * (freqs[i] / maxF);
      final rect = Rect.fromLTWH(
        chart.left + i * barW,
        chart.bottom - h,
        barW,
        h,
      );
      canvas.drawRect(rect, barPaint);
      canvas.drawRect(rect, border);
    }
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < labels.length; i++) {
      tp.text = TextSpan(
        text: labels[i],
        style: const TextStyle(color: Colors.white60, fontSize: 10),
      );
      tp.layout();
      final x = chart.left + i * barW - tp.width / 2;
      tp.paint(
        canvas,
        Offset(
          x.clamp(chart.left - 4, chart.right - tp.width),
          chart.bottom + 4,
        ),
      );
    }
    tp.text = const TextSpan(
      text: '도수',
      style: TextStyle(color: Colors.white54, fontSize: 10),
    );
    tp.layout();
    tp.paint(canvas, Offset(r.left + 2, chart.top - 2));
  }

  void _paintRelative(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '상대도수 = 도수/전체');
    final rows = [
      ('A', 3, '3/14'),
      ('B', 5, '5/14'),
      ('C', 4, '4/14'),
      ('D', 2, '2/14'),
    ];
    final maxF = 5.0;
    final chart = Rect.fromLTRB(
      r.left + 36,
      r.top + 30,
      r.right - 50,
      r.bottom - 16,
    );
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < rows.length; i++) {
      final y = chart.top + i * (chart.height / rows.length) + 6;
      tp.text = TextSpan(
        text: rows[i].$1,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(r.left + 8, y));
      final w = chart.width * (rows[i].$2 / maxF);
      final rect = Rect.fromLTWH(chart.left, y - 2, w, 14);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()..color = const Color(0xFF81C784),
      );
      tp.text = TextSpan(
        text: rows[i].$3,
        style: const TextStyle(
          color: Color(0xFFFFF59D),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      );
      tp.layout();
      tp.paint(canvas, Offset(chart.left + w + 6, y - 1));
    }
    tp.text = const TextSpan(
      text: '합 = 1',
      style: TextStyle(
        color: Color(0xFF80DEEA),
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    );
    tp.layout();
    tp.paint(canvas, Offset(r.right - tp.width - 8, r.bottom - 18));
  }

  void _paintMean(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '2, 3, 5, 6  →  평균 4');
    final values = [2.0, 3.0, 5.0, 6.0];
    const mean = 4.0;
    final lineY = r.center.dy + 8;
    final minX = 0.0;
    final maxX = 8.0;
    double map(double v) =>
        r.left + 20 + (r.width - 40) * ((v - minX) / (maxX - minX));
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(r.left + 16, lineY),
      Offset(r.right - 16, lineY),
      axis,
    );
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i <= 8; i++) {
      final x = map(i.toDouble());
      canvas.drawLine(Offset(x, lineY - 5), Offset(x, lineY + 5), axis);
      tp.text = TextSpan(
        text: '$i',
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      );
      tp.layout();
      tp.paint(canvas, Offset(x - tp.width / 2, lineY + 8));
    }
    for (final v in values) {
      canvas.drawCircle(
        Offset(map(v), lineY),
        6,
        Paint()..color = const Color(0xFF4FC3F7),
      );
    }
    final mx = map(mean);
    canvas.drawLine(
      Offset(mx, lineY - 28),
      Offset(mx, lineY + 14),
      Paint()
        ..color = const Color(0xFFFF8A65)
        ..strokeWidth = 2.5,
    );
    tp.text = const TextSpan(
      text: '평균 4',
      style: TextStyle(
        color: Color(0xFFFF8A65),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
    tp.layout();
    tp.paint(canvas, Offset(mx - tp.width / 2, lineY - 44));
  }

  void _paintMedianMode(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '정렬: 1, 2, 2, 4, 7');
    final vals = ['1', '2', '2', '4', '7'];
    final boxW = (r.width - 24) / vals.length;
    final boxH = 36.0;
    final top = r.center.dy - 10;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < vals.length; i++) {
      final rect = Rect.fromLTWH(r.left + 12 + i * boxW, top, boxW - 6, boxH);
      final isMedian = i == 2;
      final isMode = vals[i] == '2';
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = isMedian
              ? const Color(0xFFFFF59D).withValues(alpha: 0.35)
              : isMode
              ? const Color(0xFF81C784).withValues(alpha: 0.3)
              : Colors.white12,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        Paint()
          ..color = Colors.white38
          ..style = PaintingStyle.stroke,
      );
      tp.text = TextSpan(
        text: vals[i],
        style: TextStyle(
          color: isMedian ? const Color(0xFFFFF59D) : Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );
      tp.layout();
      tp.paint(
        canvas,
        Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2),
      );
    }
    tp.text = const TextSpan(
      text: '중앙값=2  ·  최빈값=2',
      style: TextStyle(
        color: Color(0xFF80DEEA),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    );
    tp.layout();
    tp.paint(canvas, Offset(r.center.dx - tp.width / 2, top + boxH + 14));
  }

  void _paintSpread(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '평균은 같고 퍼짐이 다름');
    void cloud(Rect box, List<double> xs, Color c, String label) {
      final y = box.center.dy;
      canvas.drawLine(
        Offset(box.left, y),
        Offset(box.right, y),
        Paint()
          ..color = Colors.white24
          ..strokeWidth = 1.5,
      );
      for (final x in xs) {
        final px = box.left + box.width * x;
        canvas.drawCircle(Offset(px, y), 5, Paint()..color = c);
      }
      // mean mark at 0.5
      final mx = box.left + box.width * 0.5;
      canvas.drawLine(
        Offset(mx, y - 14),
        Offset(mx, y + 14),
        Paint()
          ..color = const Color(0xFFFF8A65)
          ..strokeWidth = 2,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(box.left, box.top));
    }

    final top = Rect.fromLTRB(
      r.left + 8,
      r.top + 28,
      r.right - 8,
      r.center.dy - 4,
    );
    final bot = Rect.fromLTRB(
      r.left + 8,
      r.center.dy + 4,
      r.right - 8,
      r.bottom - 8,
    );
    cloud(
      top,
      [0.42, 0.46, 0.5, 0.54, 0.58],
      const Color(0xFF4FC3F7),
      'A 표준편차 작음',
    );
    cloud(
      bot,
      [0.15, 0.3, 0.5, 0.7, 0.85],
      const Color(0xFFCE93D8),
      'B 표준편차 큼',
    );
  }

  void _paintScatter(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '산점도 · 양의 상관');
    final chart = Rect.fromLTRB(
      r.left + 28,
      r.top + 28,
      r.right - 12,
      r.bottom - 24,
    );
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(chart.left, chart.bottom),
      Offset(chart.right, chart.bottom),
      axis,
    );
    canvas.drawLine(
      Offset(chart.left, chart.top),
      Offset(chart.left, chart.bottom),
      axis,
    );
    final pts = [
      Offset(0.15, 0.25),
      Offset(0.28, 0.35),
      Offset(0.4, 0.42),
      Offset(0.52, 0.55),
      Offset(0.65, 0.62),
      Offset(0.78, 0.8),
      Offset(0.88, 0.85),
    ];
    // trend line
    canvas.drawLine(
      Offset(chart.left + chart.width * 0.1, chart.bottom - chart.height * 0.2),
      Offset(
        chart.left + chart.width * 0.9,
        chart.bottom - chart.height * 0.88,
      ),
      Paint()
        ..color = const Color(0xFFFF8A65).withValues(alpha: 0.7)
        ..strokeWidth = 2,
    );
    for (final p in pts) {
      canvas.drawCircle(
        Offset(
          chart.left + chart.width * p.dx,
          chart.bottom - chart.height * p.dy,
        ),
        5,
        Paint()..color = const Color(0xFF4FC3F7),
      );
    }
    final tp = TextPainter(
      text: const TextSpan(
        text: 'x↑ → y↑',
        style: TextStyle(
          color: Color(0xFFFFF59D),
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(chart.right - tp.width - 4, chart.top + 4));
  }

  void _paintStemLeaf(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '3 | 2 5 7  →  32, 35, 37');
    final rows = [
      ('2', '4  8', false),
      ('3', '2  5  7', true),
      ('4', '1  1  6', false),
    ];
    final top = r.top + 26;
    final rowH = (r.height - 34) / (rows.length + 1);
    final tp = TextPainter(textDirection: TextDirection.ltr);

    void line(String text, double y, {bool hi = false, bool header = false}) {
      tp.text = TextSpan(
        text: text,
        style: TextStyle(
          color: header
              ? const Color(0xFF80DEEA)
              : hi
              ? const Color(0xFFFFF59D)
              : Colors.white,
          fontSize: header ? 12 : 15,
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      );
      tp.layout();
      if (hi) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              r.left + 8,
              y - 3,
              math.max(tp.width + 16, 120),
              tp.height + 6,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.14),
        );
      }
      tp.paint(canvas, Offset(r.left + 16, y));
    }

    line('줄기 | 잎', top, header: true);
    for (var i = 0; i < rows.length; i++) {
      line(
        '${rows[i].$1}  |  ${rows[i].$2}',
        top + (i + 1) * rowH,
        hi: rows[i].$3,
      );
    }
  }

  /// 히스토그램과 같은 계급 10≤x<20 … 40≤x<50, 도수 3, 5, 4, 2.
  /// 꼭짓점은 계급의 중간값 15, 25, 35, 45이고 양 끝 5, 55의 도수는 0.
  void _paintFrequencyPolygon(Canvas canvas, Rect r) {
    _caption(canvas, r.topLeft, '중간값 15·25·35·45, 양 끝 도수 0');
    const marks = [5, 15, 25, 35, 45, 55];
    const freqs = [0, 3, 5, 4, 2, 0];
    const maxF = 5.0;
    final chart = Rect.fromLTRB(
      r.left + 28,
      r.top + 28,
      r.right - 8,
      r.bottom - 26,
    );
    final axis = Paint()
      ..color = Colors.white54
      ..strokeWidth = 1.5;
    canvas.drawLine(
      Offset(chart.left, chart.bottom),
      Offset(chart.right, chart.bottom),
      axis,
    );
    canvas.drawLine(
      Offset(chart.left, chart.top),
      Offset(chart.left, chart.bottom),
      axis,
    );

    double xOf(int mark) => chart.left + chart.width * ((mark - 5) / 50);
    double yOf(int freq) => chart.bottom - chart.height * (freq / maxF);

    final barPaint = Paint()
      ..color = const Color(0xFF4FC3F7).withValues(alpha: 0.28);
    final border = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke;
    for (var i = 1; i <= 4; i++) {
      final rect = Rect.fromLTRB(
        xOf(marks[i] - 5),
        yOf(freqs[i]),
        xOf(marks[i] + 5),
        chart.bottom,
      );
      canvas.drawRect(rect, barPaint);
      canvas.drawRect(rect, border);
    }

    final line = Path()..moveTo(xOf(marks[0]), yOf(freqs[0]));
    for (var i = 1; i < marks.length; i++) {
      line.lineTo(xOf(marks[i]), yOf(freqs[i]));
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = const Color(0xFFFF8A65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );

    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < marks.length; i++) {
      final c = Offset(xOf(marks[i]), yOf(freqs[i]));
      canvas.drawCircle(c, 3.4, Paint()..color = const Color(0xFFFFF59D));
      if (freqs[i] > 0) {
        tp.text = TextSpan(
          text: '${freqs[i]}',
          style: const TextStyle(
            color: Color(0xFFFFF59D),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        );
        tp.layout();
        tp.paint(canvas, Offset(c.dx - tp.width / 2, c.dy - 14));
      }
      tp.text = TextSpan(
        text: '${marks[i]}',
        style: const TextStyle(color: Colors.white60, fontSize: 9),
      );
      tp.layout();
      tp.paint(canvas, Offset(c.dx - tp.width / 2, chart.bottom + 3));
    }
    tp.text = const TextSpan(
      text: '도수',
      style: TextStyle(color: Colors.white54, fontSize: 10),
    );
    tp.layout();
    tp.paint(canvas, Offset(r.left + 2, chart.top - 2));
  }

  void _caption(Canvas canvas, Offset o, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _TheoryStatPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
