import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';

/// 수직선에서 내분점 P 위치를 터치로 고르는 패널.
///
/// A·B 좌표와 비 m:n 이 주어지고, 정수 눈금 중 올바른 P를 탭한다.
class NumberLineDivisionTouchPanel extends StatelessWidget {
  const NumberLineDivisionTouchPanel({
    super.key,
    required this.a,
    required this.b,
    required this.m,
    required this.n,
    required this.correctP,
    required this.lineMin,
    required this.lineMax,
    required this.enabled,
    required this.selectedP,
    required this.answered,
    required this.onSelected,
  });

  final int a;
  final int b;
  final int m;
  final int n;
  final int correctP;
  final int lineMin;
  final int lineMax;
  final bool enabled;
  final int? selectedP;
  final bool answered;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final height = responsiveValue(context: context, phone: 168.0, tablet: 210.0);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, height);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: enabled
                ? (details) {
                    final hit = _hitCoord(details.localPosition, size);
                    if (hit != null) onSelected(hit);
                  }
                : null,
            child: CustomPaint(
              painter: _NumberLineDivisionPainter(
                a: a,
                b: b,
                m: m,
                n: n,
                correctP: correctP,
                lineMin: lineMin,
                lineMax: lineMax,
                selectedP: selectedP,
                answered: answered,
              ),
              child: const SizedBox.expand(),
            ),
          );
        },
      ),
    );
  }

  int? _hitCoord(Offset p, Size size) {
    final layout = _LineLayout.from(size, lineMin, lineMax);
    // 가장 가까운 정수 눈금 (A·B 제외 가능 — 내분점은 사이이므로 A·B 제외)
    var best = lineMin;
    var bestDist = double.infinity;
    for (var x = lineMin; x <= lineMax; x++) {
      if (x == a || x == b) continue;
      final sx = layout.toScreen(x);
      final d = (p.dx - sx).abs();
      // 수직선 근처만 허용
      if ((p.dy - layout.y).abs() > 48) continue;
      if (d < bestDist) {
        bestDist = d;
        best = x;
      }
    }
    if (bestDist > layout.unit * 0.55) return null;
    return best;
  }
}

class _LineLayout {
  _LineLayout({
    required this.left,
    required this.right,
    required this.y,
    required this.lineMin,
    required this.unit,
  });

  final double left;
  final double right;
  final double y;
  final int lineMin;
  final double unit;

  factory _LineLayout.from(Size size, int lineMin, int lineMax) {
    final padL = 28.0;
    final padR = 28.0;
    final left = padL;
    final right = size.width - padR;
    final span = math.max(1, lineMax - lineMin).toDouble();
    final unit = (right - left) / span;
    final y = size.height * 0.52;
    return _LineLayout(
      left: left,
      right: right,
      y: y,
      lineMin: lineMin,
      unit: unit,
    );
  }

  double toScreen(int x) => left + (x - lineMin) * unit;
}

class _NumberLineDivisionPainter extends CustomPainter {
  _NumberLineDivisionPainter({
    required this.a,
    required this.b,
    required this.m,
    required this.n,
    required this.correctP,
    required this.lineMin,
    required this.lineMax,
    required this.selectedP,
    required this.answered,
  });

  final int a;
  final int b;
  final int m;
  final int n;
  final int correctP;
  final int lineMin;
  final int lineMax;
  final int? selectedP;
  final bool answered;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _LineLayout.from(size, lineMin, lineMax);
    final y = layout.y;

    // 배경 카드
    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(4, 4, size.width - 8, size.height - 8),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      bg,
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );

    // 안내 문구
    _text(
      canvas,
      'AP : PB = $m : $n   ·   내분점 P를 터치하세요',
      Offset(size.width * 0.5, 18),
      Colors.amberAccent.withValues(alpha: 0.95),
      fontSize: 12,
      center: true,
    );

    // 수직선
    final axis = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(layout.left - 6, y), Offset(layout.right + 6, y), axis);
    // 화살표
    final tip = Offset(layout.right + 10, y);
    canvas.drawLine(tip, Offset(tip.dx - 10, tip.dy - 5), axis);
    canvas.drawLine(tip, Offset(tip.dx - 10, tip.dy + 5), axis);

    // 눈금 + 터치 후보 점
    for (var x = lineMin; x <= lineMax; x++) {
      final sx = layout.toScreen(x);
      final isEnd = x == a || x == b;
      final isCandidate = !isEnd;
      canvas.drawLine(
        Offset(sx, y - (isEnd ? 10 : 7)),
        Offset(sx, y + (isEnd ? 10 : 7)),
        Paint()
          ..color = Colors.white70
          ..strokeWidth = isEnd ? 2 : 1.2,
      );
      _text(
        canvas,
        '$x',
        Offset(sx, y + 18),
        Colors.white54,
        fontSize: 10,
        center: true,
      );
      if (isCandidate) {
        canvas.drawCircle(
          Offset(sx, y),
          7,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.12)
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          Offset(sx, y),
          7,
          Paint()
            ..color = Colors.cyanAccent.withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
    }

    // A, B
    _drawEndpoint(canvas, layout.toScreen(a), y, 'A', Colors.lightBlueAccent);
    _drawEndpoint(canvas, layout.toScreen(b), y, 'B', Colors.orangeAccent);

    // 선택 / 정답 표시
    if (selectedP != null) {
      final ok = selectedP == correctP;
      final color = answered
          ? (ok ? Colors.greenAccent : Colors.redAccent)
          : Colors.amberAccent;
      final sx = layout.toScreen(selectedP!);
      canvas.drawCircle(Offset(sx, y), 11, Paint()..color = color);
      _text(
        canvas,
        'P',
        Offset(sx, y - 28),
        color,
        fontSize: 14,
        center: true,
        bold: true,
      );
    }
    if (answered && selectedP != correctP) {
      final sx = layout.toScreen(correctP);
      canvas.drawCircle(
        Offset(sx, y),
        11,
        Paint()..color = Colors.greenAccent.withValues(alpha: 0.9),
      );
      _text(
        canvas,
        'P',
        Offset(sx, y - 28),
        Colors.greenAccent,
        fontSize: 14,
        center: true,
        bold: true,
      );
    }

    // 비율 감각: A—P—B 구간 표시 (정답 후 또는 힌트)
    if (answered) {
      final sa = layout.toScreen(a);
      final sb = layout.toScreen(b);
      final sp = layout.toScreen(correctP);
      final ratioY = y + 42;
      canvas.drawLine(
        Offset(sa, ratioY),
        Offset(sp, ratioY),
        Paint()
          ..color = Colors.lightBlueAccent.withValues(alpha: 0.7)
          ..strokeWidth = 2,
      );
      canvas.drawLine(
        Offset(sp, ratioY),
        Offset(sb, ratioY),
        Paint()
          ..color = Colors.orangeAccent.withValues(alpha: 0.7)
          ..strokeWidth = 2,
      );
      _text(
        canvas,
        'm=$m',
        Offset((sa + sp) / 2, ratioY + 12),
        Colors.lightBlueAccent,
        fontSize: 11,
        center: true,
      );
      _text(
        canvas,
        'n=$n',
        Offset((sp + sb) / 2, ratioY + 12),
        Colors.orangeAccent,
        fontSize: 11,
        center: true,
      );
    }
  }

  void _drawEndpoint(
    Canvas canvas,
    double sx,
    double y,
    String label,
    Color color,
  ) {
    canvas.drawCircle(Offset(sx, y), 10, Paint()..color = color);
    _text(
      canvas,
      label,
      Offset(sx, y - 28),
      color,
      fontSize: 15,
      center: true,
      bold: true,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    Offset pos,
    Color color, {
    double fontSize = 12,
    bool center = false,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final o = center
        ? Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2)
        : pos;
    tp.paint(canvas, o);
  }

  @override
  bool shouldRepaint(covariant _NumberLineDivisionPainter oldDelegate) {
    return oldDelegate.selectedP != selectedP ||
        oldDelegate.answered != answered ||
        oldDelegate.correctP != correctP ||
        oldDelegate.a != a ||
        oldDelegate.b != b;
  }
}
