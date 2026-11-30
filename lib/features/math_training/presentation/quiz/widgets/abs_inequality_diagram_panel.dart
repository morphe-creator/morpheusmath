import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/math_training/domain/abs_inequality_diagram.dart';

/// 절댓값 부등식 해설 — s(x) 그래프, 기준선(수평/일차), 교점 표시
class AbsInequalityDiagramPanel extends StatelessWidget {
  const AbsInequalityDiagramPanel({super.key, required this.data});

  final AbsInequalityDiagramData data;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = (constraints.maxWidth / 2.8)
            .clamp(140.0, 200.0)
            .toDouble();
        return SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    scaledSpacing(context, 10),
                    scaledSpacing(context, 6),
                    scaledSpacing(context, 10),
                    0,
                  ),
                  child: Text(
                    '그래프와 교점',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: scaledFont(context, 11),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: CustomPaint(
                    painter: _AbsInequalityDiagramPainter(data),
                    child: const SizedBox.expand(),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    scaledSpacing(context, 10),
                    0,
                    scaledSpacing(context, 10),
                    scaledSpacing(context, 6),
                  ),
                  child: Wrap(
                    spacing: scaledSpacing(context, 12),
                    runSpacing: 4,
                    children: [
                      _LegendDot(color: const Color(0xFF4FC3F7), label: 's(x)'),
                      _LegendDot(
                        color: const Color(0xFFFFB74D),
                        label: data.rhs.label,
                      ),
                      if (data.intersections.isNotEmpty)
                        _LegendDot(
                          color: const Color(0xFFFF8A80),
                          label:
                              '교점: ${data.intersections.map(_fmtX).join(', ')}',
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: scaledSpacing(context, 4)),
        Text(
          label,
          style: TextStyle(
            color: Colors.white60,
            fontSize: scaledFont(context, 10),
          ),
        ),
      ],
    );
  }
}

class _AbsInequalityDiagramPainter extends CustomPainter {
  _AbsInequalityDiagramPainter(this.data);

  final AbsInequalityDiagramData data;

  static const _sColor = Color(0xFF4FC3F7);
  static const _rhsColor = Color(0xFFFFB74D);
  static const _ixColor = Color(0xFFFF8A80);
  static const _centerColor = Color(0xFF80CBC4);

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 36.0;
    const padR = 12.0;
    const padT = 14.0;
    const padB = 28.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padT - padB;

    double tx(double x) =>
        padL + (x - data.xMin) / (data.xMax - data.xMin) * plotW;
    double ty(double y) =>
        padT + plotH - (y - data.yMin) / (data.yMax - data.yMin) * plotH;

    final axisPaint = Paint()
      ..color = Colors.white30
      ..strokeWidth = 1;
    final zeroY = ty(0).clamp(padT, padT + plotH);
    canvas.drawLine(
      Offset(padL, zeroY),
      Offset(padL + plotW, zeroY),
      axisPaint,
    );
    canvas.drawLine(
      Offset(tx(0).clamp(padL, padL + plotW), padT),
      Offset(tx(0).clamp(padL, padL + plotW), padT + plotH),
      axisPaint,
    );

    final centerPaint = Paint()
      ..color = _centerColor.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (final c in data.centers) {
      final x = tx(c);
      canvas.drawLine(Offset(x, padT), Offset(x, padT + plotH), centerPaint);
      _drawLabel(canvas, Offset(x, padT + plotH + 4), 'x=${_fmtX(c)}', 9);
    }

    final rhsPath = Path();
    var rhsStarted = false;
    for (var i = 0; i <= 40; i++) {
      final x = data.xMin + (data.xMax - data.xMin) * i / 40;
      final y = data.rhs.valueAt(x);
      final p = Offset(tx(x), ty(y));
      if (!rhsStarted) {
        rhsPath.moveTo(p.dx, p.dy);
        rhsStarted = true;
      } else {
        rhsPath.lineTo(p.dx, p.dy);
      }
    }
    canvas.drawPath(
      rhsPath,
      Paint()
        ..color = _rhsColor
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    final sPaint = Paint()
      ..color = _sColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (final piece in data.pieces) {
      final p1 = Offset(tx(piece.xStart), ty(piece.yAt(piece.xStart)));
      final p2 = Offset(tx(piece.xEnd), ty(piece.yAt(piece.xEnd)));
      canvas.drawLine(p1, p2, sPaint);
    }

    for (final ix in data.intersections) {
      final sy = _evalAt(ix);
      final ry = data.rhs.valueAt(ix);
      final p = Offset(tx(ix), ty((sy + ry) / 2));
      canvas.drawCircle(
        p,
        5,
        Paint()..color = _ixColor.withValues(alpha: 0.35),
      );
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..color = _ixColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      _drawLabel(
        canvas,
        Offset(p.dx, p.dy - 12),
        '(${_fmtX(ix)}, ${_fmtNum((sy + ry) / 2)})',
        9,
        color: _ixColor,
      );
    }

    _drawLabel(canvas, Offset(padL - 4, padT - 2), 'y', 10);
    _drawLabel(canvas, Offset(padL + plotW - 8, zeroY + 4), 'x', 10);
  }

  double _evalAt(double x) {
    for (final piece in data.pieces) {
      if (x >= piece.xStart - 1e-6 && x <= piece.xEnd + 1e-6) {
        return piece.yAt(x);
      }
    }
    return data.pieces.first.yAt(x);
  }

  void _drawLabel(
    Canvas canvas,
    Offset at,
    String text,
    double size, {
    Color color = Colors.white54,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, 0));
  }

  @override
  bool shouldRepaint(covariant _AbsInequalityDiagramPainter old) =>
      old.data != data;
}

String _fmtX(double x) {
  if (x == x.roundToDouble()) return '${x.toInt()}';
  return x.toStringAsFixed(1);
}

String _fmtNum(double v) {
  if (v == v.roundToDouble()) return '${v.toInt()}';
  return v.toStringAsFixed(1);
}
