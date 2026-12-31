/// 혼합 계산 등 고학년 개념 인포그래픽을 그린다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_plane_curves.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_plane_parabola.dart';

const Color _ink = Color(0xFF2A241C);
const Color _soft = Color(0xFF8A7B66);
const Color _line = Color(0xFFD4C4A8);
const Color _paper = Color(0xFFFFFDF8);
const Color _blue = Color(0xFF3F7CC4);
const Color _blueFill = Color(0xFFD6E6F7);
const Color _orange = Color(0xFFE28A1A);
const Color _orangeFill = Color(0xFFFFE4C2);
const Color _green = Color(0xFF3E8A5A);
const Color _greenFill = Color(0xFFD4EBD8);
const Color _noteFill = Color(0xFFFFF3D6);

/// 새 개념 그림. 해당하지 않으면 null.
Widget? elemInfoFigure(ElemFigure f, {String? nativeLabelFontFamily}) => switch (f) {
      ElemExprCompareFigure() => _ExprCompareView(f),
      ElemOrderFlowFigure() => _OrderFlowView(f),
      ElemPlaneFigure() => _PlaneView(f),
      ElemIneqLineFigure() => _IneqLineView(f),
      ElemVerticalCalcFigure() => _VerticalCalcView(f),
      ElemGeoFigure() => _GeoView(f, nativeLabelFontFamily),
      _ => null,
    };

class _ExprCompareView extends StatelessWidget {
  const _ExprCompareView(this.figure);
  final ElemExprCompareFigure figure;

  @override
  Widget build(BuildContext context) {
    final left = _ExprCard(
      expr: figure.leftExpr,
      steps: figure.leftSteps,
      result: figure.leftResult,
      label: figure.leftLabel,
      accent: _blue,
      fill: _blueFill,
    );
    final right = _ExprCard(
      expr: figure.rightExpr,
      steps: figure.rightSteps,
      result: figure.rightResult,
      label: figure.rightLabel,
      accent: figure.highlightRight ? _orange : _green,
      fill: figure.highlightRight ? _orangeFill : _greenFill,
      emphasized: figure.highlightRight,
    );
    final children = figure.stacked
        ? Column(mainAxisSize: MainAxisSize.min, children: [left, const SizedBox(height: 14), right])
        : Row(mainAxisSize: MainAxisSize.min, children: [left, const SizedBox(width: 16), right]);
    return SizedBox(
      width: figure.stacked ? 420 : 560,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          children,
          if (figure.note.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: _noteFill,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE8C36A), width: 1.4),
              ),
              child: Text(
                figure.note,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w800, height: 1.3),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ExprCard extends StatelessWidget {
  const _ExprCard({
    required this.expr,
    required this.steps,
    required this.result,
    required this.label,
    required this.accent,
    required this.fill,
    this.emphasized = false,
  });

  final String expr;
  final List<String> steps;
  final String result;
  final String label;
  final Color accent;
  final Color fill;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: _paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: emphasized ? accent : _line, width: emphasized ? 3 : 1.6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(999), border: Border.all(color: accent, width: 1.2)),
              child: Text(label, style: TextStyle(color: accent, fontSize: 15, fontWeight: FontWeight.w800)),
            ),
          if (label.isNotEmpty) const SizedBox(height: 8),
          Text(expr, textAlign: TextAlign.center, style: const TextStyle(color: _ink, fontSize: 26, fontWeight: FontWeight.w800, height: 1.2)),
          const SizedBox(height: 8),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(step, textAlign: TextAlign.center, style: const TextStyle(color: _soft, fontSize: 18, fontWeight: FontWeight.w700)),
            ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12)),
            child: Text('= $result', style: TextStyle(color: accent, fontSize: 26, fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _OrderFlowView extends StatelessWidget {
  const _OrderFlowView(this.figure);
  final ElemOrderFlowFigure figure;

  static const _accents = [_orange, _blue, _green];
  static const _fills = [_orangeFill, _blueFill, _greenFill];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 560,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 260,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < figure.layers.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 4),
                      child: Icon(Icons.arrow_downward_rounded, color: _soft, size: 22),
                    ),
                  Container(
                    width: 260,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _fills[i % _fills.length],
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _accents[i % _accents.length], width: 1.8),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: _accents[i % _accents.length],
                          child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            figure.layers[i],
                            style: TextStyle(color: _accents[i % _accents.length], fontSize: 17, fontWeight: FontWeight.w800, height: 1.25),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (figure.example.isNotEmpty) ...[
            const SizedBox(width: 18),
            Container(
              width: 270,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                color: _paper,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _line, width: 1.6),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('보기', style: TextStyle(color: _soft, fontSize: 15, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(figure.example, textAlign: TextAlign.center, style: const TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800, height: 1.25)),
                  const SizedBox(height: 10),
                  for (final step in figure.exampleSteps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(step, textAlign: TextAlign.center, style: const TextStyle(color: _soft, fontSize: 17, fontWeight: FontWeight.w700, height: 1.25)),
                    ),
                  if (figure.exampleResult.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: _greenFill, borderRadius: BorderRadius.circular(12)),
                      child: Text('= ${figure.exampleResult}', style: const TextStyle(color: _green, fontSize: 24, fontWeight: FontWeight.w800)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}


/// 좌표평면: 격자, 두 축, 눈금 숫자, 점과 이름, 원점을 지나는 직선, 일차함수 직선, 반비례 곡선.
// ───────────────────────── 부등식의 해(수직선) ─────────────────────────

/// 눈금 숫자가 있는 수직선 위에 경계의 점(속이 찬 점 · 빈 점)을 찍고,
/// 점에서 위로 올린 선을 해 쪽으로 그어 화살표(한쪽이 열린 해)나 반대쪽 점(두 경계)까지 잇는다.
class _IneqLineView extends StatelessWidget {
  const _IneqLineView(this.f);

  final ElemIneqLineFigure f;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('elem-ineqline'),
      width: 440,
      height: 150,
      child: CustomPaint(painter: _IneqLinePainter(f)),
    );
  }
}

class _IneqLinePainter extends CustomPainter {
  _IneqLinePainter(this.f);

  final ElemIneqLineFigure f;

  @override
  void paint(Canvas canvas, Size s) {
    const pad = 30.0;
    final y = s.height * 0.62;
    final up = y - 44;
    final span = math.max(1, f.max - f.min).toDouble();
    double x(num v) => pad + (v - f.min) / span * (s.width - pad * 2);
    final axis = Paint()
      ..color = _ink
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(6, y), Offset(s.width - 6, y), axis);
    for (var v = f.min; v <= f.max; v++) {
      canvas.drawLine(Offset(x(v), y - 7), Offset(x(v), y + 7), axis);
      final tp = TextPainter(
        text: TextSpan(
          text: v < 0 ? '−${-v}' : '$v',
          style: const TextStyle(fontSize: 21, color: _ink, fontWeight: FontWeight.w800),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x(v) - tp.width / 2, y + 12));
    }
    final ray = Paint()
      ..color = _blue
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const r = 8.0;
    void bound(int v, bool closed) {
      canvas.drawLine(Offset(x(v), y - r), Offset(x(v), up), ray);
      final c = Offset(x(v), y);
      canvas.drawCircle(c, r, Paint()..color = closed ? _blue : Colors.white);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = _blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    void arrow(double tip, int dir) {
      canvas.drawLine(Offset(tip, up), Offset(tip - dir * 12, up - 8), ray);
      canvas.drawLine(Offset(tip, up), Offset(tip - dir * 12, up + 8), ray);
    }
    final from = f.from, to = f.to;
    if (from != null && to != null) {
      canvas.drawLine(Offset(x(from), up), Offset(x(to), up), ray);
      bound(from, f.fromClosed);
      bound(to, f.toClosed);
    } else if (from != null) {
      final tip = s.width - 8;
      canvas.drawLine(Offset(x(from), up), Offset(tip, up), ray);
      arrow(tip, 1);
      bound(from, f.fromClosed);
    } else if (to != null) {
      const tip = 8.0;
      canvas.drawLine(Offset(tip, up), Offset(x(to), up), ray);
      arrow(tip, -1);
      bound(to, f.toClosed);
    }
  }

  @override
  bool shouldRepaint(covariant _IneqLinePainter old) => old.f != f;
}

class _PlaneView extends StatelessWidget {
  const _PlaneView(this.f);

  final ElemPlaneFigure f;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('elem-plane'),
      width: 320,
      height: 320,
      child: CustomPaint(painter: _PlanePainter(f)),
    );
  }
}

class _PlanePainter extends CustomPainter {
  _PlanePainter(this.f);

  final ElemPlaneFigure f;

  static void _text(Canvas c, String s, Offset at, {double size = 14, Color color = _ink, bool bold = false, Alignment anchor = Alignment.center, String? fontFamily}) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(fontFamily: fontFamily, fontSize: size, color: color, fontWeight: bold ? FontWeight.w900 : FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(at.dx - tp.width * (anchor.x + 1) / 2, at.dy - tp.height * (anchor.y + 1) / 2));
  }

  void _planeText(Canvas c, String s, Offset at, {double size = 14, Color color = _ink, bool bold = false, Alignment anchor = Alignment.center}) => _text(c,s,at,size:size,color:color,bold:bold,anchor:anchor,fontFamily:f.labelFontFamily);

  /// π 눈금 글자: k 눈금 = {kπ/2}. 짝수 k 는 π · 2π …, 홀수 k 는 분자(π · 3π …) · 가로선 · 분모 2로 쌓는다.
  void _piTick(Canvas c, int k, Offset at, {required bool negative}) {
    final sign = negative ? '−' : '';
    if (k.isEven) {
      _planeText(c, '$sign${k == 2 ? '' : '${k ~/ 2}'}π', at, size: 11, color: _soft);
      return;
    }
    TextPainter tp(String t) => TextPainter(
          text: TextSpan(text: t, style: TextStyle(fontFamily: f.labelFontFamily, fontSize: 10, color: _soft, fontWeight: FontWeight.w700)),
          textDirection: TextDirection.ltr,
        )..layout();
    final n = tp('${k == 1 ? '' : '$k'}π'), d = tp('2');
    final w = math.max(n.width, d.width) + 2;
    n.paint(c, Offset(at.dx - n.width / 2, at.dy - n.height - 0.5));
    c.drawLine(Offset(at.dx - w / 2, at.dy), Offset(at.dx + w / 2, at.dy), Paint()
      ..color = _soft
      ..strokeWidth = 1.1);
    d.paint(c, Offset(at.dx - d.width / 2, at.dy + 0.5));
    if (negative) _planeText(c, '−', Offset(at.dx - w / 2 - 4, at.dy), size: 11, color: _soft);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final r = f.range;
    const pad = 24.0;
    final unit = (s.width - pad * 2) / (2 * r);
    final cx = s.width / 2, cy = s.height / 2;
    Offset p(num x, num y) => Offset(cx + x * unit, cy - y * unit);
    final grid = Paint()
      ..color = _line
      ..strokeWidth = 1;
    // 모눈: [ElemPlaneFigure.grid] 가 거짓이면(모의고사형) 그리지 않는다.
    for (var k = -r; f.grid && k <= r; k++) {
      canvas.drawLine(p(k, -r), p(k, r), grid);
      canvas.drawLine(p(-r, k), p(r, k), grid);
    }
    final axis = Paint()
      ..color = _ink
      ..strokeWidth = 2.4;
    canvas.drawLine(p(-r - 0.4, 0), p(r + 0.4, 0), axis);
    canvas.drawLine(p(0, -r - 0.4), p(0, r + 0.4), axis);
    final head = Paint()..color = _ink;
    canvas.drawPath(Path()..moveTo(p(r + 0.5, 0).dx, p(r + 0.5, 0).dy)..lineTo(p(r + 0.2, 0.18).dx, p(r + 0.2, 0.18).dy)..lineTo(p(r + 0.2, -0.18).dx, p(r + 0.2, -0.18).dy)..close(), head);
    canvas.drawPath(Path()..moveTo(p(0, r + 0.5).dx, p(0, r + 0.5).dy)..lineTo(p(0.18, r + 0.2).dx, p(0.18, r + 0.2).dy)..lineTo(p(-0.18, r + 0.2).dx, p(-0.18, r + 0.2).dy)..close(), head);
    _planeText(canvas, 'x', p(r + 0.55, -0.45), size: 16, bold: true);
    _planeText(canvas, 'y', p(0.45, r + 0.55), size: 16, bold: true);
    _planeText(canvas, 'O', p(-0.35, -0.35), size: 13, color: _soft);
    final step = r > 6 ? 2 : 1;
    // 삼각함수 그래프: x 한 눈금 = π/2 라 글자를 π 로 단다(π/2, π, 3π/2, 2π …).
    // 홀수 눈금(kπ/2)은 분수로 쌓아 쓴다(π 위 · 2 아래, 음수는 앞에 −). 정수 눈금 글자는 모눈을 그릴 때만 단다.
    for (var k = step; k <= r && (f.grid || f.piTicks); k += step) {
      if (f.piTicks) {
        _piTick(canvas, k, p(k, -0.62), negative: false);
        _piTick(canvas, k, p(-k, -0.62), negative: true);
      } else {
        _planeText(canvas, '$k', p(k, -0.45), size: 12, color: _soft);
        _planeText(canvas, '−$k', p(-k, -0.45), size: 12, color: _soft);
      }
      _planeText(canvas, '$k', p(-0.4, k), size: 12, color: _soft);
      _planeText(canvas, '−$k', p(-0.5, -k), size: 12, color: _soft);
    }
    final curve = Paint()
      ..color = _blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (final a in f.slopes) {
      final xm = a.abs() > 1 ? r / a.abs() : r.toDouble();
      canvas.drawLine(p(-xm, -a * xm), p(xm, a * xm), curve);
    }
    // 일차함수 y = ax + b: 눈금 범위(−r ~ r) 안에 드는 부분만 그린다. 직선이 여럿이면 색을 바꾼다.
    const lineColors = [_blue, _orange, _green];
    var li = 0;
    Paint nextLine() => Paint()
      ..color = lineColors[li++ % lineColors.length]
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (final (a, b) in f.lines) {
      final curve = nextLine();
      double lo = -r.toDouble(), hi = r.toDouble();
      if (a == 0) {
        if (b.abs() > r) continue;
      } else {
        final x1 = (-r - b) / a, x2 = (r - b) / a;
        lo = math.max(lo, math.min(x1, x2));
        hi = math.min(hi, math.max(x1, x2));
        if (lo >= hi) continue;
      }
      canvas.drawLine(p(lo, a * lo + b), p(hi, a * hi + b), curve);
    }
    // y축에 평행한 직선 x = k.
    for (final k in f.verticals) {
      final paint = nextLine();
      if (k.abs() > r) continue;
      canvas.drawLine(p(k, -r), p(k, r), paint);
    }
    for (final k in f.hyperbolas) {
      for (final sign in [1, -1]) {
        final path = Path();
        var started = false;
        final x0 = math.max(k.abs() / r, 0.05);
        for (var i = 0; i <= 60; i++) {
          final x = x0 + (r - x0) * i / 60;
          final xx = sign * x;
          final y = k / xx;
          if (y.abs() > r) continue;
          final o = p(xx, y);
          if (started) {
            path.lineTo(o.dx, o.dy);
          } else {
            path.moveTo(o.dx, o.dy);
            started = true;
          }
        }
        canvas.drawPath(path, curve);
      }
    }
    // 이차함수 그래프(중3): 꼭짓점 · 축 · 절편 이름표는 elem_plane_parabola.dart 에서 그린다.
    paintElemParabolas(canvas, f.parabolas, p, r, shift: f.lines.length);
    // 유리함수 · 무리함수 곡선(고1): 점근선 · 시작점은 켤 때만 elem_plane_curves.dart 에서 그린다.
    paintElemPlaneCurves(canvas, f.curves, p, r, shift: f.lines.length + f.parabolas.length);
    // 원(고1 원의 방정식): 좌표 눈금 범위 밖으로 나가는 부분은 잘라 낸다.
    if (f.circles.isNotEmpty) {
      canvas.save();
      canvas.clipRect(Rect.fromPoints(p(-r, r), p(r, -r)));
      final ring = Paint()
        ..color = const Color(0xFF7A4FD0)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      for (final (x, y, rad) in f.circles) {
        canvas.drawCircle(p(x, y), rad * unit, ring);
      }
      canvas.restore();
    }
    for (final (name, x, y) in f.points) {
      canvas.drawCircle(p(x, y), 5.5, Paint()..color = const Color(0xFFD84343));
      _planeText(canvas, name, p(x + 0.45, y + 0.45), size: 15, color: const Color(0xFF9A2A1A), bold: true);
    }
    // 곡선 · 점근선 이름표(문제 글에 나온 것만). 흰 바탕을 깔아 선과 겹쳐도 읽히게 한다.
    for (final (text, x, y) in f.labels) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: TextStyle(fontFamily: f.labelFontFamily, fontSize: 13, color: _ink, fontWeight: FontWeight.w800, fontStyle: FontStyle.italic)),
        textDirection: TextDirection.ltr,
      )..layout();
      final o = p(x, y);
      final box = Rect.fromCenter(center: o, width: tp.width + 6, height: tp.height + 2);
      canvas.drawRRect(RRect.fromRectAndRadius(box, const Radius.circular(3)), Paint()..color = const Color(0xE6FFFFFF));
      tp.paint(canvas, Offset(o.dx - tp.width / 2, o.dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _PlanePainter old) => old.f != f;
}

// ───────────────────────── 도형(중등 기하) ─────────────────────────

/// 삼각형 · 외심 · 내심 그림: 색칠한 다각형, 실선 · 점선, 같은 길이 눈금, 각 표시(호와 글자), 직각 표시, 원, 점 이름.
class _GeoView extends StatelessWidget {
  const _GeoView(this.f, this.nativeLabelFontFamily);
  final String? nativeLabelFontFamily;

  final ElemGeoFigure f;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('elem-geo'),
      width: 380,
      height: 280,
      child: CustomPaint(painter: _GeoPainter(f, nativeLabelFontFamily)),
    );
  }
}

class _GeoPainter extends CustomPainter {
  _GeoPainter(this.f, this.nativeLabelFontFamily);
  final String? nativeLabelFontFamily;

  final ElemGeoFigure f;

  void _label(Canvas c, String s, Offset at, {double size = 18, Color color = _ink}) {
    if (s.isEmpty) return;
    if (s.contains('√{')) return _radicalLabel(c, s, at, size: size, color: color);
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(fontFamily: nativeLabelFontFamily, fontSize: size, color: color, fontWeight: FontWeight.w800)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
  }

  /// 근호가 든 이름표(중3, 예: `2√{3} cm`): 근호 안의 수 위에 가로 막대를 긋는다.
  /// 그림 이름표 안의 근호: 기호를 직접 그리고, 기호 끝에서 이어진 가로 막대가 근호 안 글 전체를 덮는다.
  void _radicalLabel(Canvas c, String s, Offset at, {required double size, required Color color}) {
    final style = TextStyle(fontFamily: nativeLabelFontFamily, fontSize: size, color: color, fontWeight: FontWeight.w800);
    final sign = size * 0.55;
    // (글, 근호 안인지)
    final pieces = <(TextPainter, bool)>[];
    var last = 0;
    for (final m in RegExp(r'√\{([^{}]+)\}').allMatches(s)) {
      if (m.start > last) pieces.add((TextPainter(text: TextSpan(text: s.substring(last, m.start), style: style), textDirection: TextDirection.ltr)..layout(), false));
      pieces.add((TextPainter(text: TextSpan(text: m[1], style: style), textDirection: TextDirection.ltr)..layout(), true));
      last = m.end;
    }
    if (last < s.length) pieces.add((TextPainter(text: TextSpan(text: s.substring(last), style: style), textDirection: TextDirection.ltr)..layout(), false));
    final width = pieces.fold<double>(0, (w, p) => w + p.$1.width + (p.$2 ? sign + 4 : 0));
    final height = pieces.fold<double>(0, (h, p) => math.max(h, p.$1.height));
    var x = at.dx - width / 2;
    final top = at.dy - height / 2;
    final stroke = (size / 14).clamp(1.2, 2.4);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final (tp, inside) in pieces) {
      if (!inside) {
        tp.paint(c, Offset(x, top));
        x += tp.width;
        continue;
      }
      final barY = top + height * 0.1;
      final bottom = top + height * 0.9;
      c.drawPath(
        Path()
          ..moveTo(x + 1, top + (bottom - top) * 0.62)
          ..lineTo(x + sign * 0.3, top + (bottom - top) * 0.52)
          ..lineTo(x + sign * 0.62, bottom)
          ..lineTo(x + sign, barY)
          ..lineTo(x + sign + 2 + tp.width + 2, barY),
        pen,
      );
      tp.paint(c, Offset(x + sign + 2, top));
      x += sign + 4 + tp.width;
    }
  }

  static void _dash(Canvas canvas, Offset a, Offset b, Paint p) {
    final d = b - a;
    final len = d.distance;
    if (len == 0) return;
    final u = d / len;
    var t = 0.0;
    while (t < len) {
      final e = math.min(t + 7, len);
      canvas.drawLine(a + u * t, a + u * e, p);
      t = e + 5;
    }
  }

  @override
  void paint(Canvas canvas, Size s) {
    if (f.points.isEmpty) return;
    // 점과 원을 모두 담는 범위를, 이름표 자리(32)를 남기고 비율을 지켜 맞춘다.
    var minX = double.infinity, maxX = -double.infinity, minY = double.infinity, maxY = -double.infinity;
    void grow(double x, double y) {
      minX = math.min(minX, x);
      maxX = math.max(maxX, x);
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
    }
    for (final (_, x, y) in f.points) {
      grow(x, y);
    }
    for (final (c, r) in f.circles) {
      final o = f.at(c);
      if (o == null) continue;
      grow(o.$1 - r, o.$2 - r);
      grow(o.$1 + r, o.$2 + r);
    }
    const pad = 32.0;
    final w = math.max(maxX - minX, 1e-6), h = math.max(maxY - minY, 1e-6);
    final sc = math.min((s.width - pad * 2) / w, (s.height - pad * 2) / h);
    final ox = (s.width - w * sc) / 2, oy = (s.height - h * sc) / 2;
    Offset toScreen((double, double) q) => Offset(ox + (q.$1 - minX) * sc, oy + (maxY - q.$2) * sc);
    final at = <String, Offset>{for (final (n, x, y) in f.points) n: toScreen((x, y))};

    final ink = Paint()
      ..color = _ink
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final thin = Paint()
      ..color = _ink
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final poly = [for (final n in f.polygon) ?at[n]];
    if (poly.length >= 3) {
      final path = Path()..moveTo(poly.first.dx, poly.first.dy);
      for (final q in poly.skip(1)) {
        path.lineTo(q.dx, q.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = _blueFill);
      canvas.drawPath(path, ink);
    }
    for (final (c, r) in f.circles) {
      final o = at[c];
      if (o == null) continue;
      canvas.drawCircle(
        o,
        r * sc,
        Paint()
          ..color = _green
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
    }
    for (final (a, b) in f.segments) {
      final p = at[a], q = at[b];
      if (p != null && q != null) canvas.drawLine(p, q, ink);
    }
    final dashPaint = Paint()
      ..color = _orange
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in f.dashed) {
      final p = at[a], q = at[b];
      if (p != null && q != null) _dash(canvas, p, q, dashPaint);
    }
    // 같은 길이: 변의 가운데에 변과 수직인 짧은 눈금.
    for (final (a, b, n) in f.ticks) {
      final p = at[a], q = at[b];
      if (p == null || q == null || p == q) continue;
      final d = (q - p) / (q - p).distance;
      final nrm = Offset(-d.dy, d.dx);
      final mid = (p + q) / 2;
      for (var k = 0; k < n; k++) {
        final c = mid + d * ((k - (n - 1) / 2) * 6);
        canvas.drawLine(c - nrm * 7, c + nrm * 7, thin);
      }
    }
    final center = poly.isEmpty
        ? at.values.reduce((a, b) => a + b) / at.length.toDouble()
        : poly.reduce((a, b) => a + b) / poly.length.toDouble();
    // 다각형 밖에서 실선 세 개로 닫힌 삼각형(합동 · 닮음의 두 번째 삼각형 등)은 그 삼각형의 가운데를 기준으로
    // 변 글자와 꼭짓점 이름을 바깥쪽에 단다.
    final nb = <String, Set<String>>{};
    for (final (a, b) in f.segments) {
      nb.putIfAbsent(a, () => <String>{}).add(b);
      nb.putIfAbsent(b, () => <String>{}).add(a);
    }
    Offset? segTriCenter(String a, String b) {
      if (!(nb[a]?.contains(b) ?? false)) return null;
      for (final c in nb[a]!) {
        if (c != b && (nb[b]?.contains(c) ?? false)) return (at[a]! + at[b]! + at[c]!) / 3;
      }
      return null;
    }
    for (final (a, b, text) in f.sideLabels) {
      final p = at[a], q = at[b];
      if (p == null || q == null) continue;
      final mid = (p + q) / 2;
      final d = (q - p) / math.max((q - p).distance, 1e-6);
      var nrm = Offset(-d.dy, d.dx);
      final cen = (f.polygon.contains(a) && f.polygon.contains(b) ? null : segTriCenter(a, b)) ?? center;
      if ((mid + nrm - cen).distance < (mid - cen).distance) nrm = -nrm;
      _label(canvas, text, mid + nrm * 16, size: 16, color: _blue);
    }
    // 각 표시: 꼭짓점에서 두 점 쪽으로 작은 호, 글자는 두 방향의 가운데.
    for (final (a, v, b, text) in f.angles) {
      final p = at[a], o = at[v], q = at[b];
      if (p == null || o == null || q == null) continue;
      final t1 = math.atan2((p - o).dy, (p - o).dx);
      final t2 = math.atan2((q - o).dy, (q - o).dx);
      var sweep = t2 - t1;
      while (sweep > math.pi) {
        sweep -= 2 * math.pi;
      }
      while (sweep < -math.pi) {
        sweep += 2 * math.pi;
      }
      final open = sweep.abs();
      final rad = open < 0.6 ? 34.0 : 24.0;
      canvas.drawArc(
        Rect.fromCircle(center: o, radius: rad),
        t1,
        sweep,
        false,
        Paint()
          ..color = _orange
          ..strokeWidth = 2.5
          ..style = PaintingStyle.stroke,
      );
      final mid = t1 + sweep / 2;
      _label(canvas, text, o + Offset(math.cos(mid), math.sin(mid)) * (rad + 16), size: 15, color: const Color(0xFFB25E00));
    }
    for (final (a, v, b) in f.rightAngles) {
      final p = at[a], o = at[v], q = at[b];
      if (p == null || o == null || q == null) continue;
      final ua = (p - o) / math.max((p - o).distance, 1e-6) * 12;
      final ub = (q - o) / math.max((q - o).distance, 1e-6) * 12;
      canvas.drawPath(
        Path()
          ..moveTo((o + ua).dx, (o + ua).dy)
          ..lineTo((o + ua + ub).dx, (o + ua + ub).dy)
          ..lineTo((o + ub).dx, (o + ub).dy),
        thin,
      );
    }
    for (final n in f.dots) {
      final o = at[n];
      if (o != null) canvas.drawCircle(o, 4.5, Paint()..color = _ink);
    }
    // 이름표: 대문자로 시작하는 점만. 다각형 꼭짓점은 가운데에서 바깥쪽으로, 안쪽 점은 오른쪽 아래.
    for (final (n, _, _) in f.points) {
      if (n.isEmpty || n[0].toUpperCase() != n[0] || n[0].toLowerCase() == n[0]) continue;
      final o = at[n]!;
      final out = o - center;
      final onPoly = f.polygon.contains(n);
      var dir = !onPoly || out.distance < 1 ? const Offset(0.7, 0.7) : out / out.distance;
      if (!onPoly) {
        final tc = [for (final b in nb[n] ?? const <String>{}) ?segTriCenter(n, b)];
        if (tc.isNotEmpty && (o - tc.first).distance > 1) dir = (o - tc.first) / (o - tc.first).distance;
      }
      _label(canvas, n, o + dir * 17, size: 18);
    }
  }

  @override
  bool shouldRepaint(covariant _GeoPainter old) => old.f != f || old.nativeLabelFontFamily != nativeLabelFontFamily;
}

class _VerticalCalcView extends StatelessWidget {
  const _VerticalCalcView(this.f);
  final ElemVerticalCalcFigure f;

  @override
  Widget build(BuildContext context) {
    final div = f.op == '÷';
    final mulWide = f.op == '×' && f.b >= 10;
    return SizedBox(
      width: div ? 440 : 360,
      height: div ? 400 : (mulWide ? 380 : 300),
      child: CustomPaint(painter: _VerticalCalcPainter(f)),
    );
  }
}

class _VerticalCalcPainter extends CustomPainter {
  const _VerticalCalcPainter(this.f);
  final ElemVerticalCalcFigure f;

  bool _upto(int n) => f.step == null || f.step! >= n;

  static List<int> _digits(int n) {
    if (n == 0) return [0];
    final d = <int>[];
    var x = n.abs();
    while (x > 0) {
      d.add(x % 10);
      x ~/= 10;
    }
    return d;
  }

  static int _at(List<int> d, int i) => i < d.length ? d[i] : 0;

  void _digit(Canvas c, String s, Offset at, {double size = 26, Color color = _ink, bool bold = true}) {
    _PlanePainter._text(c, s, at, size: size, color: color, bold: bold);
  }

  void _rule(Canvas c, double x0, double x1, double y, {double width = 2.2}) {
    c.drawLine(Offset(x0, y), Offset(x1, y), Paint()
      ..color = _ink
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round);
  }

  @override
  void paint(Canvas canvas, Size size) {
    switch (f.op) {
      case '÷':
        _paintDiv(canvas, size);
      case '×':
        _paintMul(canvas, size);
      default:
        _paintAddSub(canvas, size);
    }
  }

  void _paintAddSub(Canvas canvas, Size size) {
    final add = f.op == '+';
    final da = _digits(f.a);
    final db = _digits(f.b);
    final result = add ? f.a + f.b : f.a - f.b;
    final dr = _digits(result);
    final n = [da.length, db.length, dr.length].reduce((a, b) => a > b ? a : b);

    final carries = List<int>.filled(n + 1, 0);
    final shownA = List<int>.filled(n, 0);
    final borrowed = List<bool>.filled(n, false);
    if (add) {
      for (var i = 0; i < n; i++) {
        final s = _at(da, i) + _at(db, i) + carries[i];
        carries[i + 1] = s ~/ 10;
      }
    } else {
      for (var i = 0; i < n; i++) {
        final av = _at(da, i) - carries[i];
        if (av < _at(db, i)) {
          shownA[i] = av + 10;
          carries[i + 1] = 1;
          borrowed[i] = true;
        } else {
          shownA[i] = av;
          carries[i + 1] = 0;
          borrowed[i] = carries[i] > 0;
        }
      }
    }

    const col = 36.0;
    final right = size.width - 36;
    double xOf(int i) => right - i * col;
    const yMark = 32.0;
    const yA = 78.0;
    const yB = 118.0;
    const yLine = 140.0;
    const yRes = 180.0;
    final left = xOf(n) - 20;

    for (var i = 0; i < n; i++) {
      if (_at(da, i) != 0 || i < da.length) {
        _digit(canvas, '${_at(da, i)}', Offset(xOf(i), yA));
      }
      if (i < db.length || _at(db, i) != 0) {
        _digit(canvas, '${_at(db, i)}', Offset(xOf(i), yB));
      }
    }
    _digit(canvas, add ? '+' : '−', Offset(left, yB), size: 26, color: _blue);
    _rule(canvas, left - 8, right + 18, yLine);

    // marks: carries or borrows, revealed as the place is completed
    for (var i = 0; i < n; i++) {
      if (!_upto(i + 1)) continue;
      if (add) {
        if (carries[i + 1] > 0 && _upto(i + 1)) {
          _digit(canvas, '${carries[i + 1]}', Offset(xOf(i + 1), yMark), size: 16, color: _orange);
        }
      } else if (borrowed[i] || carries[i] > 0) {
        _digit(canvas, '${shownA[i]}', Offset(xOf(i), yMark), size: 16, color: _orange);
      }
    }

    if (f.step == 0) return;
    for (var i = 0; i < dr.length; i++) {
      if (_upto(i + 1)) {
        _digit(canvas, '${dr[i]}', Offset(xOf(i), yRes), color: _blue);
      }
    }
  }

  void _paintMul(Canvas canvas, Size size) {
    final da = _digits(f.a);
    final db = _digits(f.b);
    const col = 34.0;
    final result = f.a * f.b;
    final dr = _digits(result);
    // partial products, ones-first, already shifted
    final partials = <int>[];
    for (var k = 0; k < db.length; k++) {
      partials.add(f.a * db[k] * _pow10(k));
    }
    final n = [
      da.length,
      db.length,
      dr.length,
      for (final p in partials) _digits(p).length,
    ].reduce((a, b) => a > b ? a : b);

    final right = size.width - 32;
    double xOf(int i) => right - i * col;
    var y = 40.0;
    for (var i = 0; i < da.length; i++) {
      _digit(canvas, '${da[i]}', Offset(xOf(i), y));
    }
    y += 40;
    for (var i = 0; i < db.length; i++) {
      _digit(canvas, '${db[i]}', Offset(xOf(i), y));
    }
    _digit(canvas, '×', Offset(xOf(n) - 8, y), size: 26, color: _blue);
    y += 22;
    _rule(canvas, xOf(n) - 16, right + 16, y);
    y += 36;

    if (f.step == 0) return;

    if (db.length == 1) {
      if (_upto(1)) {
        final dp = _digits(result);
        for (var i = 0; i < dp.length; i++) {
          _digit(canvas, '${dp[i]}', Offset(xOf(i), y), color: _blue);
        }
      }
      return;
    }

    for (var k = 0; k < partials.length; k++) {
      if (!_upto(k + 1)) break;
      final dp = _digits(partials[k]);
      for (var i = 0; i < dp.length; i++) {
        _digit(canvas, '${dp[i]}', Offset(xOf(i), y), color: k == 0 ? _ink : _green);
      }
      y += 38;
    }
    if (_upto(partials.length + 1)) {
      y += 2;
      _rule(canvas, xOf(n) - 16, right + 16, y);
      y += 36;
      for (var i = 0; i < dr.length; i++) {
        _digit(canvas, '${dr[i]}', Offset(xOf(i), y), color: _blue);
      }
    }
  }

  static int _pow10(int k) {
    var p = 1;
    for (var i = 0; i < k; i++) {
      p *= 10;
    }
    return p;
  }

  void _paintDiv(Canvas canvas, Size size) {
    final a = f.a;
    final b = f.b;
    final digits = a.toString().split('').map(int.parse).toList();
    // long division steps
    final qDigits = <int>[];
    final work = <int>[]; // dividend snapshot before divide
    final prods = <int>[];
    final rems = <int>[];
    final qIndex = <int>[]; // position in dividend (0 = leftmost)
    var rem = 0;
    var started = false;
    for (var i = 0; i < digits.length; i++) {
      rem = rem * 10 + digits[i];
      final q = rem ~/ b;
      if (q == 0 && !started && i < digits.length - 1) {
        continue;
      }
      started = true;
      final prod = q * b;
      qDigits.add(q);
      work.add(rem);
      prods.add(prod);
      rem = rem - prod;
      rems.add(rem);
      qIndex.add(i);
    }
    final remainder = a % b;

    const col = 34.0;
    final startX = 110.0;
    double xDig(int i) => startX + i * col; // i = 0 leftmost dividend digit
    const yQ = 40.0;
    const yBar = 62.0;
    const yD = 92.0;

    // divisor and arc
    _digit(canvas, '$b', Offset(startX - 48, yD), size: 26, color: _blue);
    final lastX = xDig(digits.length - 1) + 18;
    _rule(canvas, startX - 18, lastX, yBar, width: 2.4);
    canvas.drawArc(
      Rect.fromLTWH(startX - 28, yBar, 28, 70),
      -1.15,
      1.8,
      false,
      Paint()
        ..color = _ink
        ..strokeWidth = 2.2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
    for (var i = 0; i < digits.length; i++) {
      _digit(canvas, '${digits[i]}', Offset(xDig(i), yD));
    }

    if (f.step == 0) return;

    // quotient digits appear with their step, aligned to qIndex
    for (var s = 0; s < qDigits.length; s++) {
      if (!_upto(s + 1)) break;
      _digit(canvas, '${qDigits[s]}', Offset(xDig(qIndex[s]), yQ), color: _blue);
    }

    var y = yD + 44;
    for (var s = 0; s < qDigits.length; s++) {
      if (!_upto(s + 1)) break;
      final end = qIndex[s];
      // how many digits in work[s] and prods[s]
      final prodStr = '${prods[s]}';
        // right-align product under current working number ending at end
      for (var k = 0; k < prodStr.length; k++) {
        final i = end - (prodStr.length - 1 - k);
        _digit(canvas, prodStr[k], Offset(xDig(i), y), size: 24, color: _soft);
      }
      y += 20;
      final pLeft = xDig(end - prodStr.length + 1) - 14;
      final pRight = xDig(end) + 16;
      _rule(canvas, pLeft, pRight, y, width: 1.8);
      y += 28;
      final remStr = '${rems[s]}';
      // remainder, then next brought-down digit if any
      final remEnd = end;
      if (s < qDigits.length - 1) {
        // show remainder and brought down next digit(s) until next qIndex
        final bring = digits.sublist(end + 1, qIndex[s + 1] + 1);
        final shown = remStr == '0' && bring.isNotEmpty ? '' : remStr;
        final all = shown + bring.join();
        for (var k = 0; k < all.length; k++) {
          final i = (qIndex[s + 1]) - (all.length - 1 - k);
          _digit(canvas, all[k], Offset(xDig(i), y), size: 24);
        }
      } else {
        // final remainder
        _digit(canvas, remStr, Offset(xDig(remEnd), y), size: 24, color: remainder == 0 ? _green : _orange);
        if (remainder != 0 && (f.step == null || f.step! > qDigits.length)) {
          _digit(canvas, '나머지 $remainder', Offset(lastX + 70, yQ), size: 16, color: _orange);
        }
      }
      y += 36;
    }
  }

  @override
  bool shouldRepaint(covariant _VerticalCalcPainter old) => old.f != f;
}
