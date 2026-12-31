/// 3~6학년 그림(분수 · 도형 · 각 · 원 · 그래프 · 이동 · 저울 · 입체)을 그린다.
/// [ElemFigureView] 가 이 파일의 위젯을 부른다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const Color _ink = Color(0xFF2A241C);
const Color _soft = Color(0xFF8A7B66);
const Color _line = Color(0xFFD4C4A8);
const Color _blue = Color(0xFF3F7CC4);
const Color _orange = Color(0xFFF0A030);
const Color _fillBlue = Color(0xFFBFD7F2);
const Color _red = Color(0xFFD84343);
const List<Color> _palette = [
  Color(0xFF3F7CC4),
  Color(0xFFF0A030),
  Color(0xFF4CA36B),
  Color(0xFFD84343),
  Color(0xFF8A5CC4),
  Color(0xFF6E6E6E),
];

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

Paint _fill(Color c) => Paint()..color = c;

void _text(Canvas canvas, String s, Offset center, {double size = 20, Color color = _ink, bool bold = true, String? fontFamily}) {
  if (s.isEmpty) return;
  final tp = TextPainter(
    text: TextSpan(text: s, style: TextStyle(fontFamily: fontFamily, fontSize: size, color: color, fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
}

void _dashed(Canvas canvas, Offset a, Offset b, Paint p, {double dash = 8, double gap = 6}) {
  final d = b - a;
  final len = d.distance;
  if (len == 0) return;
  final u = d / len;
  var t = 0.0;
  while (t < len) {
    final e = math.min(t + dash, len);
    canvas.drawLine(a + u * t, a + u * e, p);
    t = e + gap;
  }
}

/// 그림 종류에 맞는 위젯. 3~6학년 그림이 아니면 null.
Widget? elemUpperFigure(ElemFigure f, {String? nativeLabelFontFamily}) => switch (f) {
      ElemFractionFigure() => _FractionView(f),
      ElemPolyFigure() => _paint(360, 270, _PolyPainter(f)),
      ElemLinesFigure() => _paint(380, (f.kind == 'foot' || f.kind == 'intersect') ? 280 : 200, _LinesPainter(f)),
      ElemAngleFigure() => _paint(320, 260, _AnglePainter(f)),
      ElemCircleFigure() => _paint(300, 300, _CirclePainter(f)),
      ElemBarGraphFigure() => _paint(math.max(300, 90.0 * f.values.length + 80), 300, _BarGraphPainter(f)),
      ElemLineGraphFigure() => _paint(math.max(320, 80.0 * f.values.length + 80), 300, _LineGraphPainter(f)),
      ElemPictureGraphFigure() => _PictureGraphView(f),
      ElemGridMoveFigure() => _paint(44.0 * f.cols + 20, 44.0 * f.rows + 20, _GridMovePainter(f)),
      ElemTileFigure() => _paint(f.showResult ? 420 : 200, 200, _TilePainter(f)),
      ElemGaugeFigure() => _paint(300, 300, _GaugePainter(f)),
      ElemCuboidFigure() => _paint(360, 300, _CuboidPainter(f, nativeLabelFontFamily)),
      ElemSolidFigure() => _paint(300, 300, _SolidPainter(f)),
      ElemNetFigure() => _paint(420, 300, _NetPainter(f)),
      ElemRatioGraphFigure() => f.pie ? _paint(420, 300, _PiePainter(f)) : _paint(520, 160, _BandPainter(f)),
      _ => null,
    };

Widget _paint(double w, double h, CustomPainter p) => SizedBox(width: w, height: h, child: CustomPaint(painter: p));

// ───────────────────────── 분수 ─────────────────────────

class _FractionView extends StatelessWidget {
  const _FractionView(this.f);

  final ElemFractionFigure f;

  @override
  Widget build(BuildContext context) {
    final wholes = math.max(1, f.wholes);
    final (w, h) = switch (f.shape) {
      ElemFracShape.bar => (360.0, 60.0),
      ElemFracShape.circle => (180.0, 180.0),
      ElemFracShape.grid => (220.0, 220.0),
    };
    return Wrap(
      spacing: 18,
      runSpacing: 14,
      alignment: WrapAlignment.center,
      children: [
        for (var k = 0; k < wholes; k++)
          _paint(w, h, _FractionPainter(f.shape, f.den, (f.num - k * f.den).clamp(0, f.den))),
      ],
    );
  }
}

class _FractionPainter extends CustomPainter {
  _FractionPainter(this.shape, this.den, this.shaded);

  final ElemFracShape shape;
  final int den;
  final int shaded;

  @override
  void paint(Canvas canvas, Size s) {
    final line = _stroke(_ink, 3);
    switch (shape) {
      case ElemFracShape.bar:
        final cw = (s.width - 4) / den;
        for (var i = 0; i < den; i++) {
          final r = Rect.fromLTWH(2 + i * cw, 2, cw, s.height - 4);
          canvas.drawRect(r, _fill(i < shaded ? _fillBlue : Colors.white));
          canvas.drawRect(r, line);
        }
      case ElemFracShape.circle:
        final c = Offset(s.width / 2, s.height / 2);
        final r = s.width / 2 - 4;
        final rect = Rect.fromCircle(center: c, radius: r);
        for (var i = 0; i < den; i++) {
          final start = -math.pi / 2 + i * 2 * math.pi / den;
          canvas.drawArc(rect, start, 2 * math.pi / den, true, _fill(i < shaded ? _fillBlue : Colors.white));
          canvas.drawArc(rect, start, 2 * math.pi / den, true, line);
        }
      case ElemFracShape.grid:
        final n = den == 100 ? 10 : (den == 10 ? 10 : den);
        final rows = den == 100 ? 10 : 1;
        final cw = (s.width - 4) / n;
        final ch = (s.height - 4) / rows;
        for (var i = 0; i < n * rows; i++) {
          final r = Rect.fromLTWH(2 + (i % n) * cw, 2 + (i ~/ n) * ch, cw, ch);
          canvas.drawRect(r, _fill(i < shaded ? _fillBlue : Colors.white));
          canvas.drawRect(r, _stroke(_ink, 1.2));
        }
        canvas.drawRect(Rect.fromLTWH(2, 2, s.width - 4, s.height - 4), line);
    }
  }

  @override
  bool shouldRepaint(covariant _FractionPainter old) => old.den != den || old.shaded != shaded || old.shape != shape;
}

// ───────────────────────── 다각형 ─────────────────────────

class _PolyPainter extends CustomPainter {
  _PolyPainter(this.f);

  final ElemPolyFigure f;

  Offset _p(Size s, (double, double) q) => Offset(30 + q.$1 * (s.width - 60), 30 + q.$2 * (s.height - 60));

  @override
  void paint(Canvas canvas, Size s) {
    final pts = [for (final q in f.points) _p(s, q)];
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    if (f.closed) path.close();
    if (f.closed && f.fill) canvas.drawPath(path, _fill(_fillBlue));
    canvas.drawPath(path, _stroke(_ink, 4));
    for (final (a, b) in f.extra) {
      _dashed(canvas, _p(s, a), _p(s, b), _stroke(_red, 3));
    }
    final center = pts.reduce((a, b) => a + b) / pts.length.toDouble();
    for (final i in f.rightAngles) {
      if (i < 0 || i >= pts.length) continue;
      final p = pts[i];
      final a = pts[(i - 1 + pts.length) % pts.length];
      final b = pts[(i + 1) % pts.length];
      final ua = (a - p) / (a - p).distance * 16;
      final ub = (b - p) / (b - p).distance * 16;
      final sq = Path()
        ..moveTo((p + ua).dx, (p + ua).dy)
        ..lineTo((p + ua + ub).dx, (p + ua + ub).dy)
        ..lineTo((p + ub).dx, (p + ub).dy);
      canvas.drawPath(sq, _stroke(_ink, 2));
    }
    final n = f.closed ? pts.length : pts.length - 1;
    for (var i = 0; i < n && i < f.sideLabels.length; i++) {
      final a = pts[i];
      final b = pts[(i + 1) % pts.length];
      final mid = (a + b) / 2;
      final out = mid - center;
      final dir = out.distance == 0 ? Offset.zero : out / out.distance;
      _text(canvas, f.sideLabels[i], mid + dir * 20, size: 19, color: _blue);
    }
    for (var i = 0; i < pts.length && i < f.vertexLabels.length; i++) {
      final out = pts[i] - center;
      final dir = out.distance == 0 ? Offset.zero : out / out.distance;
      _text(canvas, f.vertexLabels[i], pts[i] + dir * 18, size: 19);
    }
  }

  @override
  bool shouldRepaint(covariant _PolyPainter old) => old.f != f;
}

class _LinesPainter extends CustomPainter {
  _LinesPainter(this.f);

  final ElemLinesFigure f;

  void _arrow(Canvas canvas, Offset tip, Offset dir, Paint p) {
    final u = dir / dir.distance;
    final n = Offset(-u.dy, u.dx);
    canvas.drawLine(tip, tip - u * 14 + n * 8, p);
    canvas.drawLine(tip, tip - u * 14 - n * 8, p);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final p = _stroke(_ink, 4);
    final dot = _fill(_ink);
    final y = s.height / 2;
    final a = Offset(110, y);
    final b = Offset(s.width - 110, y);
    switch (f.kind) {
      case 'segment':
        canvas.drawLine(a, b, p);
      case 'ray':
        canvas.drawLine(a, Offset(s.width - 20, y), p);
        _arrow(canvas, Offset(s.width - 20, y), const Offset(1, 0), p);
      case 'foot':
        // 점 A에서 수평 직선 l에 내린 수선과 수선의 발 H
        final ly = s.height * 0.72;
        final hx = s.width * 0.48;
        final ay = s.height * 0.18;
        canvas.drawLine(Offset(30, ly), Offset(s.width - 30, ly), p);
        canvas.drawLine(Offset(hx, ay), Offset(hx, ly), p);
        canvas.drawRect(Rect.fromLTWH(hx, ly - 16, 16, 16), _stroke(_ink, 2));
        canvas.drawCircle(Offset(hx, ay), 6, dot);
        canvas.drawCircle(Offset(hx, ly), 6, dot);
        final lab = f.labels;
        _text(canvas, lab.isNotEmpty ? lab[0] : 'A', Offset(hx, ay) + const Offset(16, 0), size: 20);
        _text(canvas, lab.length > 1 ? lab[1] : 'H', Offset(hx, ly) + const Offset(18, 16), size: 20);
        if (lab.length > 2) _text(canvas, lab[2], Offset(s.width - 50, ly + 22), size: 20);
        return;
      case 'perpendicular':
        canvas.drawLine(Offset(40, y), Offset(s.width - 40, y), p);
        canvas.drawLine(Offset(s.width / 2, 16), Offset(s.width / 2, s.height - 16), p);
        canvas.drawRect(Rect.fromLTWH(s.width / 2, y - 18, 18, 18), _stroke(_ink, 2));
        return;
      case 'parallel':
        canvas.drawLine(Offset(30, y - 40), Offset(s.width - 30, y - 40), p);
        canvas.drawLine(Offset(30, y + 40), Offset(s.width - 30, y + 40), p);
        return;
      case 'intersect':
        // 한 점에서 만나는 두 직선. labels 4개는 시계 방향
        // 왼위(a) · 오른위(b) · 오른아래(c) · 왼아래(d) — a와 c, b와 d가 맞꼭지각.
        // 각의 크기나 보조선은 그리지 않는다.
        final c = Offset(s.width / 2, s.height / 2);
        final dx = s.width * 0.42;
        final dy = s.height * 0.32;
        canvas.drawLine(Offset(c.dx - dx, c.dy - dy), Offset(c.dx + dx, c.dy + dy), p);
        canvas.drawLine(Offset(c.dx + dx, c.dy - dy), Offset(c.dx - dx, c.dy + dy), p);
        const iOffs = [Offset(-38, -20), Offset(32, -20), Offset(32, 24), Offset(-38, 24)];
        for (var i = 0; i < f.labels.length && i < 4; i++) {
          _text(canvas, f.labels[i], c + iOffs[i], size: 19, color: _red);
        }
        return;
      case 'transversal':
        // 평행한 두 직선과 그것을 가로지르는 직선. labels 8개는 위 교점의 왼위·오른위·왼아래·오른아래,
        // 아래 교점의 왼위·오른위·왼아래·오른아래 순서.
        final top = y - 50, bot = y + 50;
        canvas.drawLine(Offset(20, top), Offset(s.width - 20, top), p);
        canvas.drawLine(Offset(20, bot), Offset(s.width - 20, bot), p);
        final cx = s.width / 2;
        const lean = 36.0;
        canvas.drawLine(Offset(cx + lean * 2.2, top - 44), Offset(cx - lean * 2.2, bot + 44), p);
        final xTop = cx + lean * 0.9, xBot = cx - lean * 0.9;
        const offs = [Offset(-34, -16), Offset(30, -16), Offset(-34, 20), Offset(30, 20)];
        for (var i = 0; i < f.labels.length && i < 8; i++) {
          final base = Offset(i < 4 ? xTop : xBot, i < 4 ? top : bot);
          _text(canvas, f.labels[i], base + offs[i % 4], size: 19, color: _red);
        }
        return;
      default:
        canvas.drawLine(Offset(20, y), Offset(s.width - 20, y), p);
        _arrow(canvas, Offset(20, y), const Offset(-1, 0), p);
        _arrow(canvas, Offset(s.width - 20, y), const Offset(1, 0), p);
    }
    canvas.drawCircle(a, 7, dot);
    canvas.drawCircle(b, 7, dot);
    if (f.labels.isNotEmpty) _text(canvas, f.labels[0], a + const Offset(0, 28));
    if (f.labels.length > 1) _text(canvas, f.labels[1], b + const Offset(0, 28));
  }

  @override
  bool shouldRepaint(covariant _LinesPainter old) => old.f != f;
}

class _AnglePainter extends CustomPainter {
  _AnglePainter(this.f);

  final ElemAngleFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    final v = Offset(s.width * 0.42, s.height - 40);
    final len = s.height - 70;
    final rad = f.degrees * math.pi / 180;
    final a = v + Offset(len, 0);
    final b = v + Offset(math.cos(rad), -math.sin(rad)) * len;
    final p = _stroke(_ink, 4);
    canvas.drawLine(v, a, p);
    canvas.drawLine(v, b, p);
    canvas.drawCircle(v, 6, _fill(_ink));
    if (f.degrees == 90) {
      canvas.drawRect(Rect.fromLTWH(v.dx, v.dy - 22, 22, 22), _stroke(_red, 3));
    } else {
      canvas.drawArc(Rect.fromCircle(center: v, radius: 36), 0, -rad, false, _stroke(_red, 3));
    }
    if (f.showValue) {
      final mid = v + Offset(math.cos(rad / 2), -math.sin(rad / 2)) * 64;
      _text(canvas, '${f.degrees}°', mid, size: 22, color: _red);
    }
  }

  @override
  bool shouldRepaint(covariant _AnglePainter old) => old.f != f;
}

class _CirclePainter extends CustomPainter {
  _CirclePainter(this.f);

  final ElemCircleFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = s.width / 2 - 20;
    canvas.drawCircle(c, r, _fill(Colors.white));
    canvas.drawCircle(c, r, _stroke(_ink, 4));
    if (f.diameterLabel.isNotEmpty) {
      canvas.drawLine(c + Offset(-r, 0), c + Offset(r, 0), _stroke(_blue, 3));
      _text(canvas, f.diameterLabel, c + Offset(-r / 2, 18), color: _blue);
    }
    if (f.radiusLabel.isNotEmpty) {
      final e = c + Offset(math.cos(-math.pi / 4), math.sin(-math.pi / 4)) * r;
      canvas.drawLine(c, e, _stroke(_orange, 3));
      _text(canvas, f.radiusLabel, (c + e) / 2 + const Offset(22, 8), color: _orange);
    }
    if (f.showCenter) {
      canvas.drawCircle(c, 6, _fill(_red));
      _text(canvas, 'ㅇ', c + const Offset(-14, -16), size: 17);
    }
  }

  @override
  bool shouldRepaint(covariant _CirclePainter old) => old.f != f;
}

// ───────────────────────── 그래프 ─────────────────────────

int _graphTop(List<int> values, int step) {
  final m = values.fold<int>(step, math.max);
  return ((m + step - 1) ~/ step) * step;
}

void _axes(Canvas canvas, Size s, int top, int step, String unit, {required double left, required double bottom}) {
  final h = s.height - bottom - 24;
  final lines = top ~/ step;
  for (var k = 0; k <= lines; k++) {
    final y = s.height - bottom - h * k / lines;
    canvas.drawLine(Offset(left, y), Offset(s.width - 10, y), _stroke(_line, k == 0 ? 3 : 1.2));
    if (lines <= 12 || k % 2 == 0) {
      _text(canvas, '${k * step}', Offset(left - 22, y), size: 15, bold: false);
    }
  }
  canvas.drawLine(Offset(left, 18), Offset(left, s.height - bottom), _stroke(_ink, 2.5));
  if (unit.isNotEmpty) _text(canvas, '($unit)', Offset(left - 18, 10), size: 14, color: _soft, bold: false);
}

List<String> _histEdges(List<String> labels) {
  final edges = <String>[];
  for (final lab in labels) {
    final p = lab.split(RegExp(r'~|–|—'));
    if (p.length >= 2) {
      if (edges.isEmpty) edges.add(p.first.trim());
      edges.add(p.last.trim());
    } else {
      if (edges.isEmpty) edges.add(lab);
      edges.add(lab);
    }
  }
  return edges;
}

class _BarGraphPainter extends CustomPainter {
  _BarGraphPainter(this.f);

  final ElemBarGraphFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    const left = 56.0;
    final bottom = f.histogram ? 48.0 : 36.0;
    final top = _graphTop(f.values, f.step);
    _axes(canvas, s, top, f.step, f.unit, left: left, bottom: bottom);
    final h = s.height - bottom - 24;
    final n = f.values.length;
    final slot = (s.width - left - 10) / n;
    if (f.histogram) {
      for (var i = 0; i < n; i++) {
        final bh = h * f.values[i] / top;
        final x = left + slot * i;
        canvas.drawRect(Rect.fromLTWH(x, s.height - bottom - bh, slot + 0.5, bh), _fill(_blue));
        canvas.drawRect(Rect.fromLTWH(x, s.height - bottom - bh, slot + 0.5, bh), _stroke(_ink, 1.5));
      }
      final edges = _histEdges(f.labels);
      for (var i = 0; i < edges.length; i++) {
        _text(canvas, edges[i], Offset(left + slot * i, s.height - bottom / 2 + 4), size: 14);
      }
    } else {
      for (var i = 0; i < n; i++) {
        final bh = h * f.values[i] / top;
        final x = left + slot * i + slot * 0.22;
        canvas.drawRect(Rect.fromLTWH(x, s.height - bottom - bh, slot * 0.56, bh), _fill(_palette[i % _palette.length]));
        _text(canvas, f.labels[i], Offset(x + slot * 0.28, s.height - bottom / 2), size: 16);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarGraphPainter old) => old.f != f;
}

class _LineGraphPainter extends CustomPainter {
  _LineGraphPainter(this.f);

  final ElemLineGraphFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    const left = 56.0, bottom = 36.0;
    final top = _graphTop(f.values, f.step);
    _axes(canvas, s, top, f.step, f.unit, left: left, bottom: bottom);
    final h = s.height - bottom - 24;
    final slot = (s.width - left - 10) / f.values.length;
    final pts = [
      for (var i = 0; i < f.values.length; i++)
        Offset(left + slot * (i + 0.5), s.height - bottom - h * f.values[i] / top),
    ];
    for (var i = 1; i < pts.length; i++) {
      canvas.drawLine(pts[i - 1], pts[i], _stroke(_blue, 4));
    }
    for (var i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], 7, _fill(_red));
      _text(canvas, f.labels[i], Offset(pts[i].dx, s.height - bottom / 2), size: 15);
    }
  }

  @override
  bool shouldRepaint(covariant _LineGraphPainter old) => old.f != f;
}

class _PictureGraphView extends StatelessWidget {
  const _PictureGraphView(this.f);

  final ElemPictureGraphFigure f;

  @override
  Widget build(BuildContext context) {
    // Use one shared icon scale so that picture sizes remain comparable across rows.
    final maxWidth = f.values.fold<double>(0, (w, value) => math.max(w,
        (value ~/ f.big) * 42.0 + ((value % f.big) ~/ f.small) * 24.0));
    final scale = maxWidth > 330.0 ? 330.0 / maxWidth : 1.0;
    Widget icon(double size, Color c) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 3 * scale),
          child: Icon(Icons.circle, size: size * scale, color: c),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < f.labels.length; i++)
          Container(
            decoration: BoxDecoration(border: Border.all(color: _line, width: 1.5), color: Colors.white),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 52,
                  alignment: Alignment.center,
                  color: const Color(0xFFEFE6D2),
                  child: Text(f.labels[i], style: const TextStyle(fontSize: 19, color: _ink, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 330,
                  child: Row(
                    children: [
                      for (var k = 0; k < f.values[i] ~/ f.big; k++) icon(36, _blue),
                      for (var k = 0; k < (f.values[i] % f.big) ~/ f.small; k++) icon(18, _orange),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon(30, _blue),
            Text('${f.big}', style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w800)),
            const SizedBox(width: 16),
            icon(16, _orange),
            Text('${f.small}', style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w800)),
          ],
        ),
      ],
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.f);

  final ElemRatioGraphFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    final c = Offset(s.height / 2, s.height / 2);
    final r = s.height / 2 - 10;
    final rect = Rect.fromCircle(center: c, radius: r);
    var start = -math.pi / 2;
    for (var i = 0; i < f.percents.length; i++) {
      final sweep = 2 * math.pi * f.percents[i] / 100;
      canvas.drawArc(rect, start, sweep, true, _fill(_palette[i % _palette.length]));
      canvas.drawArc(rect, start, sweep, true, _stroke(Colors.white, 2));
      start += sweep;
    }
    for (var i = 0; i < f.labels.length; i++) {
      final y = 30.0 + i * 36;
      canvas.drawRect(Rect.fromLTWH(s.height + 10, y - 10, 20, 20), _fill(_palette[i % _palette.length]));
      final tp = TextPainter(
        text: TextSpan(
          text: '${f.labels[i]} ${f.percents[i] < 0 ? '?' : '${f.percents[i]}%'}',
          style: const TextStyle(fontSize: 18, color: _ink, fontWeight: FontWeight.w800),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(s.height + 38, y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter old) => old.f != f;
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.f);

  final ElemRatioGraphFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    var x = 10.0;
    final w = s.width - 20;
    for (var i = 0; i < f.percents.length; i++) {
      final bw = w * f.percents[i].clamp(0, 100) / 100;
      final r = Rect.fromLTWH(x, 40, bw, 64);
      canvas.drawRect(r, _fill(_palette[i % _palette.length].withValues(alpha: 0.35)));
      canvas.drawRect(r, _stroke(_ink, 2));
      _text(canvas, f.labels[i], Offset(x + bw / 2, 60), size: 16);
      _text(canvas, '${f.percents[i]}%', Offset(x + bw / 2, 86), size: 16);
      x += bw;
    }
    for (var k = 0; k <= 10; k++) {
      final tx = 10 + w * k / 10;
      canvas.drawLine(Offset(tx, 112), Offset(tx, 120), _stroke(_ink, 2));
      if (k % 5 == 0) _text(canvas, '${k * 10}', Offset(tx, 136), size: 14, bold: false);
    }
  }

  @override
  bool shouldRepaint(covariant _BandPainter old) => old.f != f;
}

// ───────────────────────── 이동 · 측정 · 입체 ─────────────────────────

class _GridMovePainter extends CustomPainter {
  _GridMovePainter(this.f);

  final ElemGridMoveFigure f;

  Offset _c((int, int) q) => Offset(10 + 44 * q.$1 + 22, 10 + 44 * q.$2 + 22);

  @override
  void paint(Canvas canvas, Size s) {
    for (var c = 0; c <= f.cols; c++) {
      canvas.drawLine(Offset(10 + 44.0 * c, 10), Offset(10 + 44.0 * c, 10 + 44.0 * f.rows), _stroke(_line, 1.5));
    }
    for (var r = 0; r <= f.rows; r++) {
      canvas.drawLine(Offset(10, 10 + 44.0 * r), Offset(10 + 44.0 * f.cols, 10 + 44.0 * r), _stroke(_line, 1.5));
    }
    final to = f.to;
    if (to != null) {
      canvas.drawLine(_c(f.from), _c(to), _stroke(_orange, 3));
      canvas.drawCircle(_c(to), 11, _fill(_orange));
    }
    canvas.drawCircle(_c(f.from), 11, _fill(_blue));
  }

  @override
  bool shouldRepaint(covariant _GridMovePainter old) => old.f != f;
}

class _TilePainter extends CustomPainter {
  _TilePainter(this.f);

  final ElemTileFigure f;

  // 「ㄱ」 모양 조각(4칸): 뒤집기·돌리기를 구별하기 쉬운 모양.
  static const List<(int, int)> _cells = [(0, 0), (1, 0), (2, 0), (2, 1)];

  List<(int, int)> _transform(String t) => [
        for (final (x, y) in _cells)
          switch (t) {
            'flipH' => (2 - x, y),
            'flipV' => (x, 2 - y),
            'rot90' => (2 - y, x),
            'rot180' => (2 - x, 2 - y),
            'rot270' => (y, 2 - x),
            _ => (x, y),
          },
      ];

  void _draw(Canvas canvas, Offset o, List<(int, int)> cells, Color c) {
    const cs = 46.0;
    canvas.drawRect(Rect.fromLTWH(o.dx, o.dy, cs * 3, cs * 3), _stroke(_line, 1.5));
    for (final (x, y) in cells) {
      final r = Rect.fromLTWH(o.dx + x * cs, o.dy + y * cs, cs, cs);
      canvas.drawRect(r, _fill(c));
      canvas.drawRect(r, _stroke(_ink, 2.5));
    }
  }

  @override
  void paint(Canvas canvas, Size s) {
    _draw(canvas, const Offset(16, 30), _cells, _fillBlue);
    if (!f.showResult) return;
    _text(canvas, '→', Offset(s.width / 2, s.height / 2), size: 34);
    _draw(canvas, Offset(s.width - 16 - 138, 30), _transform(f.transform), const Color(0xFFFBD9A5));
  }

  @override
  bool shouldRepaint(covariant _TilePainter old) => old.f != f;
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.f);

  final ElemGaugeFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    if (f.kind == 'beaker') {
      final r = Rect.fromLTWH(80, 20, 140, s.height - 40);
      final level = r.height * f.value / f.max;
      canvas.drawRect(Rect.fromLTWH(r.left, r.bottom - level, r.width, level), _fill(_fillBlue));
      canvas.drawRect(r, _stroke(_ink, 4));
      const ticks = 10;
      for (var k = 0; k <= ticks; k++) {
        final y = r.bottom - r.height * k / ticks;
        canvas.drawLine(Offset(r.right - (k % 5 == 0 ? 30 : 16), y), Offset(r.right, y), _stroke(_ink, 2));
        if (k % 5 == 0) _text(canvas, '${f.max * k ~/ ticks}', Offset(r.right + 36, y), size: 15, bold: false);
      }
      _text(canvas, 'mL', Offset(r.right + 36, r.top - 8), size: 14, color: _soft);
      return;
    }
    final c = Offset(s.width / 2, s.height / 2 + 10);
    final rad = s.width / 2 - 24;
    canvas.drawCircle(c, rad, _fill(Colors.white));
    canvas.drawCircle(c, rad, _stroke(_ink, 4));
    const ticks = 20;
    for (var k = 0; k < ticks; k++) {
      final a = -math.pi / 2 + 2 * math.pi * k / ticks;
      final o = c + Offset(math.cos(a), math.sin(a)) * rad;
      final i = c + Offset(math.cos(a), math.sin(a)) * (rad - (k % 5 == 0 ? 18 : 9));
      canvas.drawLine(i, o, _stroke(_ink, k % 5 == 0 ? 3 : 1.5));
      if (k % 5 == 0) {
        _text(canvas, '${f.max * k ~/ ticks}', c + Offset(math.cos(a), math.sin(a)) * (rad - 36), size: 14, bold: false);
      }
    }
    final a = -math.pi / 2 + 2 * math.pi * f.value / f.max;
    canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * (rad - 12), _stroke(_red, 5));
    canvas.drawCircle(c, 7, _fill(_ink));
    _text(canvas, 'g', c + const Offset(0, 34), size: 15, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.f != f;
}

class _CuboidPainter extends CustomPainter {
  _CuboidPainter(this.f, this.nativeLabelFontFamily);
  final String? nativeLabelFontFamily;

  final ElemCuboidFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    final w = f.cube ? 150.0 : 190.0;
    final h = f.cube ? 150.0 : 120.0;
    const dx = 70.0, dy = -50.0;
    final o = Offset(40, s.height - 40);
    final a = o, b = o + Offset(w, 0), c = o + Offset(w, -h), d = o + Offset(0, -h);
    const sh = Offset(dx, dy);
    canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..lineTo(c.dx, c.dy)
          ..lineTo(d.dx, d.dy)
          ..close(),
        _fill(_fillBlue));
    final p = _stroke(_ink, 3.5);
    for (final (x, y) in [(a, b), (b, c), (c, d), (d, a), (b, b + sh), (c, c + sh), (d, d + sh), (b + sh, c + sh), (c + sh, d + sh)]) {
      canvas.drawLine(x, y, p);
    }
    final hidden = _stroke(_soft, 2);
    _dashed(canvas, a, a + sh, hidden);
    _dashed(canvas, a + sh, b + sh, hidden);
    _dashed(canvas, a + sh, d + sh, hidden);
    _text(canvas, f.w, (a + b) / 2 + const Offset(0, 20), color: _blue, fontFamily: nativeLabelFontFamily);
    _text(canvas, f.h, nativeLabelFontFamily == null ? (b + c) / 2 + const Offset(-28, 0) : (a + d) / 2 + const Offset(-24, 0), color: _blue, fontFamily: nativeLabelFontFamily);
    _text(canvas, f.d, (b + b + sh) / 2 + const Offset(24, 10), color: _blue, fontFamily: nativeLabelFontFamily);
  }

  @override
  bool shouldRepaint(covariant _CuboidPainter old) => old.f != f || old.nativeLabelFontFamily != nativeLabelFontFamily;
}

class _SolidPainter extends CustomPainter {
  _SolidPainter(this.f);

  final ElemSolidFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    final p = _stroke(_ink, 3.5);
    final hidden = _stroke(_soft, 2);
    final cx = s.width / 2;
    const rx = 90.0, ry = 28.0;
    final top = 60.0, bottom = s.height - 50;
    switch (f.kind) {
      case 'sphere':
        final c = Offset(cx, s.height / 2);
        canvas.drawCircle(c, 110, _fill(_fillBlue));
        canvas.drawCircle(c, 110, p);
        canvas.drawArc(Rect.fromCenter(center: c, width: 220, height: 60), 0, math.pi, false, hidden);
      case 'cylinder':
        canvas.drawRect(Rect.fromLTRB(cx - rx, top, cx + rx, bottom), _fill(_fillBlue));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, top), width: rx * 2, height: ry * 2), _fill(const Color(0xFFDCE9F8)));
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, top), width: rx * 2, height: ry * 2), p);
        canvas.drawLine(Offset(cx - rx, top), Offset(cx - rx, bottom), p);
        canvas.drawLine(Offset(cx + rx, top), Offset(cx + rx, bottom), p);
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, bottom), width: rx * 2, height: ry * 2), 0, math.pi, false, p);
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, bottom), width: rx * 2, height: ry * 2), math.pi, math.pi, false, hidden);
      case 'cone':
        final apex = Offset(cx, top - 20);
        canvas.drawPath(
            Path()
              ..moveTo(apex.dx, apex.dy)
              ..lineTo(cx - rx, bottom)
              ..lineTo(cx + rx, bottom)
              ..close(),
            _fill(_fillBlue));
        canvas.drawLine(apex, Offset(cx - rx, bottom), p);
        canvas.drawLine(apex, Offset(cx + rx, bottom), p);
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, bottom), width: rx * 2, height: ry * 2), 0, math.pi, false, p);
        canvas.drawArc(Rect.fromCenter(center: Offset(cx, bottom), width: rx * 2, height: ry * 2), math.pi, math.pi, false, hidden);
      default:
        final n = math.max(3, f.sides);
        Offset base(int i, double y) {
          final a = math.pi / 2 + 2 * math.pi * i / n;
          return Offset(cx + rx * math.cos(a), y + ry * math.sin(a));
        }
        final bot = [for (var i = 0; i < n; i++) base(i, bottom)];
        bool front(int i) => math.sin(math.pi / 2 + 2 * math.pi * i / n) > -0.05 ||
            math.sin(math.pi / 2 + 2 * math.pi * ((i + 1) % n) / n) > -0.05;
        if (f.kind == 'pyramid') {
          final apex = Offset(cx, top - 10);
          for (var i = 0; i < n; i++) {
            final vis = math.sin(math.pi / 2 + 2 * math.pi * i / n) > -0.05;
            if (vis) {
              canvas.drawLine(apex, bot[i], p);
            } else {
              _dashed(canvas, apex, bot[i], hidden);
            }
          }
        } else {
          final topPts = [for (var i = 0; i < n; i++) base(i, top)];
          for (var i = 0; i < n; i++) {
            canvas.drawLine(topPts[i], topPts[(i + 1) % n], p);
            final vis = math.sin(math.pi / 2 + 2 * math.pi * i / n) > -0.05;
            if (vis) {
              canvas.drawLine(topPts[i], bot[i], p);
            } else {
              _dashed(canvas, topPts[i], bot[i], hidden);
            }
          }
        }
        for (var i = 0; i < n; i++) {
          if (front(i) && math.sin(math.pi / 2 + 2 * math.pi * i / n) > -0.05 &&
              math.sin(math.pi / 2 + 2 * math.pi * ((i + 1) % n) / n) > -0.05) {
            canvas.drawLine(bot[i], bot[(i + 1) % n], p);
          } else {
            _dashed(canvas, bot[i], bot[(i + 1) % n], hidden);
          }
        }
    }
  }

  @override
  bool shouldRepaint(covariant _SolidPainter old) => old.f != f;
}

class _NetPainter extends CustomPainter {
  _NetPainter(this.f);

  final ElemNetFigure f;

  Paint get _line => _stroke(_ink, 2.5);
  Paint get _face => _fill(const Color(0xFFE8F0FA));

  void _sq(Canvas canvas, Rect r) {
    canvas.drawRect(r, _face);
    canvas.drawRect(r, _line);
  }

  void _poly(Canvas canvas, List<Offset> pts) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, _face);
    canvas.drawPath(path, _line);
  }

  @override
  void paint(Canvas canvas, Size s) {
    switch (f.kind) {
      case 'cube':
        _cube(canvas, s);
      case 'prism':
        _prism(canvas, s, f.sides < 3 ? 4 : f.sides);
      case 'cylinder':
        _cyl(canvas, s);
      case 'cone':
        _cone(canvas, s);
      default:
        _cube(canvas, s);
    }
  }

  void _cube(Canvas canvas, Size s) {
    final a = math.min((s.width - 20) / 4, (s.height - 20) / 3);
    final x0 = (s.width - 4 * a) / 2;
    final y0 = (s.height - 3 * a) / 2;
    // 십자가: 두 번째 칸 위에 하나, 가운데 줄 네 칸, 두 번째 칸 아래 하나
    _sq(canvas, Rect.fromLTWH(x0 + a, y0, a, a));
    for (var i = 0; i < 4; i++) {
      _sq(canvas, Rect.fromLTWH(x0 + i * a, y0 + a, a, a));
    }
    _sq(canvas, Rect.fromLTWH(x0 + a, y0 + 2 * a, a, a));
  }

  void _prism(Canvas canvas, Size s, int n) {
    final rowH = s.height * 0.32;
    final w = (s.width - 24) / n;
    final y = s.height * 0.34;
    for (var i = 0; i < n; i++) {
      _sq(canvas, Rect.fromLTWH(12 + i * w, y, w, rowH));
    }
    // 밑면 다각형을 첫 직사각형 위·아래에
    Offset up(int i) {
      final cx = 12 + w / 2, cy = y - 8;
      final r = math.min(w, y - 16) * 0.45;
      final ang = -math.pi / 2 + 2 * math.pi * i / n;
      return Offset(cx + r * math.cos(ang), cy + r * math.sin(ang));
    }

    Offset down(int i) {
      final cx = 12 + w / 2, cy = y + rowH + 8;
      final r = math.min(w, s.height - (y + rowH) - 12) * 0.45;
      final ang = math.pi / 2 + 2 * math.pi * i / n;
      return Offset(cx + r * math.cos(ang), cy + r * math.sin(ang));
    }

    _poly(canvas, [for (var i = 0; i < n; i++) up(i)]);
    _poly(canvas, [for (var i = 0; i < n; i++) down(i)]);
  }

  void _cyl(Canvas canvas, Size s) {
    final rect = Rect.fromLTWH(s.width * 0.18, s.height * 0.38, s.width * 0.64, s.height * 0.32);
    canvas.drawRect(rect, _face);
    canvas.drawRect(rect, _line);
    final r = math.min(rect.width * 0.18, s.height * 0.12);
    canvas.drawCircle(Offset(s.width / 2, rect.top - r - 8), r, _face);
    canvas.drawCircle(Offset(s.width / 2, rect.top - r - 8), r, _line);
    canvas.drawCircle(Offset(s.width / 2, rect.bottom + r + 8), r, _face);
    canvas.drawCircle(Offset(s.width / 2, rect.bottom + r + 8), r, _line);
  }

  void _cone(Canvas canvas, Size s) {
    final r = s.height * 0.16;
    canvas.drawCircle(Offset(s.width * 0.22, s.height * 0.5), r, _face);
    canvas.drawCircle(Offset(s.width * 0.22, s.height * 0.5), r, _line);
    final c = Offset(s.width * 0.68, s.height * 0.5);
    const sweep = 4.0;
    final path = Path()
      ..moveTo(c.dx, c.dy)
      ..arcTo(Rect.fromCircle(center: c, radius: s.height * 0.38), -sweep / 2, sweep, false)
      ..close();
    canvas.drawPath(path, _face);
    canvas.drawPath(path, _line);
  }

  @override
  bool shouldRepaint(covariant _NetPainter old) => old.f != f;
}
