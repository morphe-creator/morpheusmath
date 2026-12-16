/// 초1 도형 문항용 일상 물건 아이콘. 이미지 파일 없이 CustomPainter 로 그린다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const Color _ink = Color(0xFF2A241C);

/// 물건 그림 위젯. [ElemFigureView] 에서만 부른다.
Widget elemObjectsFigureView(ElemObjectsFigure f) => _ObjectsView(f);

class _ObjectsView extends StatelessWidget {
  const _ObjectsView(this.f);

  final ElemObjectsFigure f;

  @override
  Widget build(BuildContext context) {
    final n = f.items.length;
    if (n == 0) return const SizedBox(width: 90, height: 60);
    final cell = n == 1 ? 150.0 : 114.0;
    final cols = math.min(n, 5);
    return SizedBox(
      width: cols * (cell + 16),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 14,
        runSpacing: 12,
        children: [
          for (final o in f.items)
            SizedBox(
              width: cell + 6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: cell, height: cell, child: CustomPaint(painter: ElemObjectPainter(o))),
                  if (f.labels)
                    Text(
                      o.labelKo,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: o.labelKo.length >= 6 ? 16 : 20,
                        color: _ink,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 물건 하나. 해당 모양(상자·둥근기둥·공·세모·네모·원)이 분명히 보이게 그린다.
class ElemObjectPainter extends CustomPainter {
  const ElemObjectPainter(this.item);

  final ElemEverydayObject item;

  Paint _stroke(double w) => Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(2.0, w * 0.028)
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.shortestSide;
    final origin = Offset((size.width - w) / 2, (size.height - w) / 2);
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    final s = Size(w, w);
    switch (item) {
      case ElemEverydayObject.dice:
        _dice(canvas, s);
      case ElemEverydayObject.tissueBox:
        _tissueBox(canvas, s);
      case ElemEverydayObject.giftBox:
        _giftBox(canvas, s);
      case ElemEverydayObject.pencilCase:
        _pencilCase(canvas, s);
      case ElemEverydayObject.fridge:
        _fridge(canvas, s);
      case ElemEverydayObject.drinkCan:
        _drinkCan(canvas, s);
      case ElemEverydayObject.toiletPaper:
        _toiletPaper(canvas, s);
      case ElemEverydayObject.glueStick:
        _glueStick(canvas, s);
      case ElemEverydayObject.drum:
        _drum(canvas, s);
      case ElemEverydayObject.pencilHolder:
        _pencilHolder(canvas, s);
      case ElemEverydayObject.soccerBall:
        _soccerBall(canvas, s);
      case ElemEverydayObject.marble:
        _marble(canvas, s);
      case ElemEverydayObject.watermelon:
        _watermelon(canvas, s);
      case ElemEverydayObject.basketball:
        _basketball(canvas, s);
      case ElemEverydayObject.baseball:
        _baseball(canvas, s);
      case ElemEverydayObject.setSquare:
        _setSquare(canvas, s);
      case ElemEverydayObject.sandwich:
        _sandwich(canvas, s);
      case ElemEverydayObject.triangleKimbap:
        _kimbap(canvas, s);
      case ElemEverydayObject.trafficSign:
        _trafficSign(canvas, s);
      case ElemEverydayObject.notebook:
        _notebook(canvas, s);
      case ElemEverydayObject.window:
        _window(canvas, s);
      case ElemEverydayObject.frame:
        _frame(canvas, s);
      case ElemEverydayObject.sketchbook:
        _sketchbook(canvas, s);
      case ElemEverydayObject.coin:
        _coin(canvas, s);
      case ElemEverydayObject.plate:
        _plate(canvas, s);
      case ElemEverydayObject.clock:
        _roundClock(canvas, s);
      case ElemEverydayObject.button:
        _button(canvas, s);
    }
    canvas.restore();
  }

  void _fillStroke(Canvas canvas, Path path, Color fill, double w) {
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(path, _stroke(w));
  }

  /// 상자 모양(직육면체). 앞·위·옆 면.
  ({Rect front, Path top, Path side}) _cuboid(
    Canvas canvas,
    Size s, {
    required Color front,
    required Color top,
    required Color side,
    double x = 0.12,
    double y = 0.30,
    double bw = 0.58,
    double bh = 0.55,
    double d = 0.18,
  }) {
    final w = s.width;
    final frontR = Rect.fromLTWH(w * x, w * y, w * bw, w * bh);
    final topP = Path()
      ..moveTo(frontR.left, frontR.top)
      ..lineTo(frontR.left + w * d, frontR.top - w * d)
      ..lineTo(frontR.right + w * d, frontR.top - w * d)
      ..lineTo(frontR.right, frontR.top)
      ..close();
    final sideP = Path()
      ..moveTo(frontR.right, frontR.top)
      ..lineTo(frontR.right + w * d, frontR.top - w * d)
      ..lineTo(frontR.right + w * d, frontR.bottom - w * d)
      ..lineTo(frontR.right, frontR.bottom)
      ..close();
    canvas.drawRect(frontR, Paint()..color = front);
    canvas.drawPath(topP, Paint()..color = top);
    canvas.drawPath(sideP, Paint()..color = side);
    canvas.drawRect(frontR, _stroke(w));
    canvas.drawPath(topP, _stroke(w));
    canvas.drawPath(sideP, _stroke(w));
    return (front: frontR, top: topP, side: sideP);
  }

  /// 둥근기둥. [openTop] 이면 위 면을 안쪽으로 들어가 보이게 한다.
  void _cylinder(
    Canvas canvas,
    Size s, {
    required Color body,
    required Color lid,
    required Color shade,
    double x = 0.22,
    double y = 0.16,
    double bw = 0.56,
    double bh = 0.64,
    double cap = 0.16,
    bool openTop = false,
  }) {
    final w = s.width;
    final top = Rect.fromLTWH(w * x, w * y, w * bw, w * cap);
    final bot = Rect.fromLTWH(w * x, w * (y + bh), w * bw, w * cap);
    final bodyRect = Rect.fromLTRB(w * x, top.center.dy, w * (x + bw), bot.center.dy);
    canvas.drawRect(bodyRect, Paint()..color = body);
    canvas.drawOval(bot, Paint()..color = shade);
    canvas.drawLine(Offset(bodyRect.left, bodyRect.top), Offset(bodyRect.left, bodyRect.bottom), _stroke(w));
    canvas.drawLine(Offset(bodyRect.right, bodyRect.top), Offset(bodyRect.right, bodyRect.bottom), _stroke(w));
    canvas.drawArc(bot, 0, math.pi, false, _stroke(w));
    if (openTop) {
      canvas.drawOval(top, Paint()..color = shade);
      canvas.drawOval(top, _stroke(w));
      final inner = top.deflate(w * 0.045);
      canvas.drawOval(inner, Paint()..color = const Color(0xFFE8D7B8));
      canvas.drawOval(inner, _stroke(w));
    } else {
      canvas.drawOval(top, Paint()..color = lid);
      canvas.drawOval(top, _stroke(w));
    }
  }

  void _dice(Canvas canvas, Size s) {
    final box = _cuboid(
      canvas,
      s,
      front: const Color(0xFFFFF8EE),
      top: const Color(0xFFFFFDF8),
      side: const Color(0xFFE8D9C4),
      x: 0.16,
      y: 0.30,
      bw: 0.52,
      bh: 0.52,
      d: 0.18,
    );
    final w = s.width;
    final r = w * 0.038;
    final ink = Paint()..color = _ink;
    void pip(double fx, double fy) =>
        canvas.drawCircle(Offset(box.front.left + box.front.width * fx, box.front.top + box.front.height * fy), r, ink);
    pip(0.25, 0.25);
    pip(0.75, 0.25);
    pip(0.5, 0.5);
    pip(0.25, 0.75);
    pip(0.75, 0.75);
    // 옆면 3, 윗면 1
    final sideC = Offset(box.front.right + w * 0.09, box.front.center.dy - w * 0.06);
    canvas.drawCircle(sideC.translate(0, -w * 0.12), r * 0.85, ink);
    canvas.drawCircle(sideC, r * 0.85, ink);
    canvas.drawCircle(sideC.translate(0, w * 0.12), r * 0.85, ink);
    canvas.drawCircle(Offset(box.front.center.dx + w * 0.09, box.front.top - w * 0.09), r * 0.9, ink);
  }

  void _tissueBox(Canvas canvas, Size s) {
    final box = _cuboid(
      canvas,
      s,
      front: const Color(0xFFF4C1C8),
      top: const Color(0xFFF8D6DB),
      side: const Color(0xFFD99AA3),
      x: 0.10,
      y: 0.38,
      bw: 0.62,
      bh: 0.42,
      d: 0.18,
    );
    final w = s.width;
    // 윗면 타원 입구와 뽑힌 휴지
    final oval = Rect.fromCenter(
      center: Offset(box.front.center.dx + w * 0.08, box.front.top - w * 0.09),
      width: w * 0.28,
      height: w * 0.10,
    );
    canvas.drawOval(oval, Paint()..color = const Color(0xFFB06B75));
    canvas.drawOval(oval, _stroke(w));
    final tissue = Path()
      ..moveTo(oval.center.dx - w * 0.05, oval.center.dy)
      ..quadraticBezierTo(oval.center.dx - w * 0.08, oval.center.dy - w * 0.16, oval.center.dx, oval.center.dy - w * 0.22)
      ..quadraticBezierTo(oval.center.dx + w * 0.08, oval.center.dy - w * 0.16, oval.center.dx + w * 0.05, oval.center.dy)
      ..close();
    _fillStroke(canvas, tissue, const Color(0xFFFFFDF8), w);
  }

  void _giftBox(Canvas canvas, Size s) {
    final box = _cuboid(
      canvas,
      s,
      front: const Color(0xFFE25B6A),
      top: const Color(0xFFF07A86),
      side: const Color(0xFFC44755),
      x: 0.16,
      y: 0.32,
      bw: 0.52,
      bh: 0.50,
      d: 0.18,
    );
    final w = s.width;
    final ribbon = Paint()..color = const Color(0xFFF7D56A);
    // 앞면 십자 리본
    canvas.drawRect(
      Rect.fromCenter(center: box.front.center, width: w * 0.09, height: box.front.height),
      ribbon,
    );
    canvas.drawRect(
      Rect.fromCenter(center: box.front.center, width: box.front.width, height: w * 0.08),
      ribbon,
    );
    canvas.drawRect(
      Rect.fromCenter(center: box.front.center, width: w * 0.09, height: box.front.height),
      _stroke(w)..style = PaintingStyle.stroke,
    );
    // 윗면 리본
    final topMid = Offset(box.front.center.dx + w * 0.09, box.front.top - w * 0.09);
    canvas.drawRect(Rect.fromCenter(center: topMid, width: w * 0.08, height: w * 0.16), ribbon);
    // 리본 매듭
    final bowL = Path()
      ..addOval(Rect.fromCenter(center: topMid.translate(-w * 0.08, -w * 0.02), width: w * 0.14, height: w * 0.10));
    final bowR = Path()
      ..addOval(Rect.fromCenter(center: topMid.translate(w * 0.08, -w * 0.02), width: w * 0.14, height: w * 0.10));
    _fillStroke(canvas, bowL, const Color(0xFFFFE58A), w);
    _fillStroke(canvas, bowR, const Color(0xFFFFE58A), w);
    canvas.drawCircle(topMid, w * 0.035, Paint()..color = const Color(0xFFF0C84A));
    canvas.drawCircle(topMid, w * 0.035, _stroke(w));
  }

  void _pencilCase(Canvas canvas, Size s) {
    // 단단한 직사각 필통(상자 모양). 주머니 모양이 아니게 그린다.
    final box = _cuboid(
      canvas,
      s,
      front: const Color(0xFF3F9E8A),
      top: const Color(0xFF6BC4AF),
      side: const Color(0xFF2E7A6A),
      x: 0.06,
      y: 0.40,
      bw: 0.70,
      bh: 0.32,
      d: 0.16,
    );
    final w = s.width;
    // 잠금쇠와 가로 홈
    final latch = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(box.front.center.dx, box.front.top + box.front.height * 0.22), width: w * 0.14, height: w * 0.08),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(latch, Paint()..color = const Color(0xFFF2D36B));
    canvas.drawRRect(latch, _stroke(w));
    canvas.drawLine(
      Offset(box.front.left + w * 0.06, box.front.center.dy),
      Offset(box.front.right - w * 0.06, box.front.center.dy),
      _stroke(w),
    );
  }

  void _fridge(Canvas canvas, Size s) {
    final box = _cuboid(
      canvas,
      s,
      front: const Color(0xFFE8F1F8),
      top: const Color(0xFFF4F8FB),
      side: const Color(0xFFC5D3DE),
      x: 0.26,
      y: 0.22,
      bw: 0.38,
      bh: 0.68,
      d: 0.14,
    );
    final w = s.width;
    // 냉동실 구분선
    final splitY = box.front.top + box.front.height * 0.32;
    canvas.drawLine(Offset(box.front.left, splitY), Offset(box.front.right, splitY), _stroke(w));
    // 손잡이
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(box.front.right - w * 0.10, box.front.top + box.front.height * 0.42, w * 0.045, w * 0.22),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(handle, Paint()..color = const Color(0xFF7A8B98));
    canvas.drawRRect(handle, _stroke(w));
  }

  void _drinkCan(Canvas canvas, Size s) {
    _cylinder(
      canvas,
      s,
      body: const Color(0xFFE24B4B),
      lid: const Color(0xFFD0D5DA),
      shade: const Color(0xFFB83A3A),
      x: 0.28,
      y: 0.14,
      bw: 0.44,
      bh: 0.62,
      cap: 0.14,
    );
    final w = s.width;
    // 라벨 띠
    canvas.drawRect(Rect.fromLTWH(w * 0.28, w * 0.40, w * 0.44, w * 0.18), Paint()..color = const Color(0xFFFFF6C8));
    canvas.drawRect(Rect.fromLTWH(w * 0.28, w * 0.40, w * 0.44, w * 0.18), _stroke(w));
    // 위 따개
    final tab = Path()
      ..addOval(Rect.fromCenter(center: Offset(w * 0.50, w * 0.20), width: w * 0.10, height: w * 0.06));
    canvas.drawPath(tab, Paint()..color = const Color(0xFF9AA3AB));
    canvas.drawPath(tab, _stroke(w));
  }

  void _toiletPaper(Canvas canvas, Size s) {
    _cylinder(
      canvas,
      s,
      body: const Color(0xFFFFFDF8),
      lid: const Color(0xFFF3EEE4),
      shade: const Color(0xFFE4D9C8),
      x: 0.22,
      y: 0.16,
      bw: 0.56,
      bh: 0.56,
      cap: 0.20,
    );
    final w = s.width;
    // 속 심
    final hole = Rect.fromCenter(center: Offset(w * 0.50, w * 0.26), width: w * 0.18, height: w * 0.08);
    canvas.drawOval(hole, Paint()..color = const Color(0xFFD2A679));
    canvas.drawOval(hole, _stroke(w));
    // 늘어진 휴지
    final sheet = Path()
      ..moveTo(w * 0.78, w * 0.36)
      ..lineTo(w * 0.92, w * 0.40)
      ..lineTo(w * 0.90, w * 0.72)
      ..lineTo(w * 0.76, w * 0.70)
      ..close();
    _fillStroke(canvas, sheet, const Color(0xFFFFFDF8), w);
    canvas.drawLine(Offset(w * 0.80, w * 0.46), Offset(w * 0.90, w * 0.48), _stroke(w)..strokeWidth = 1.4);
    canvas.drawLine(Offset(w * 0.80, w * 0.56), Offset(w * 0.89, w * 0.58), _stroke(w)..strokeWidth = 1.4);
  }

  void _glueStick(Canvas canvas, Size s) {
    _cylinder(
      canvas,
      s,
      body: const Color(0xFF7B5DAF),
      lid: const Color(0xFFF4F0EA),
      shade: const Color(0xFF5E4588),
      x: 0.32,
      y: 0.10,
      bw: 0.36,
      bh: 0.68,
      cap: 0.12,
    );
    final w = s.width;
    // 나온 딱풀
    final glue = Rect.fromLTWH(w * 0.36, w * 0.07, w * 0.28, w * 0.10);
    canvas.drawOval(Rect.fromLTWH(glue.left, glue.top, glue.width, w * 0.07), Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawRect(Rect.fromLTWH(glue.left, w * 0.10, glue.width, w * 0.08), Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawOval(Rect.fromLTWH(glue.left, glue.top, glue.width, w * 0.07), _stroke(w));
    canvas.drawLine(Offset(glue.left, w * 0.10), Offset(glue.left, w * 0.16), _stroke(w));
    canvas.drawLine(Offset(glue.right, w * 0.10), Offset(glue.right, w * 0.16), _stroke(w));
    // 몸통 띠
    canvas.drawRect(Rect.fromLTWH(w * 0.32, w * 0.46, w * 0.36, w * 0.10), Paint()..color = const Color(0xFFE7D26A));
  }

  void _drum(Canvas canvas, Size s) {
    _cylinder(
      canvas,
      s,
      body: const Color(0xFFD94A3A),
      lid: const Color(0xFFF6E7C8),
      shade: const Color(0xFFB33A2D),
      x: 0.16,
      y: 0.22,
      bw: 0.68,
      bh: 0.42,
      cap: 0.20,
    );
    final w = s.width;
    canvas.drawOval(Rect.fromLTWH(w * 0.28, w * 0.28, w * 0.44, w * 0.10), Paint()..color = const Color(0xFFE9D3A8));
    // 북채
    final stick = Paint()
      ..color = const Color(0xFF8A5A2B)
      ..strokeWidth = math.max(3.0, w * 0.03)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.18, w * 0.18), Offset(w * 0.42, w * 0.32), stick);
    canvas.drawLine(Offset(w * 0.86, w * 0.16), Offset(w * 0.62, w * 0.34), stick);
    canvas.drawCircle(Offset(w * 0.18, w * 0.18), w * 0.035, Paint()..color = const Color(0xFFE8D9C4));
    canvas.drawCircle(Offset(w * 0.18, w * 0.18), w * 0.035, _stroke(w));
    canvas.drawCircle(Offset(w * 0.86, w * 0.16), w * 0.035, Paint()..color = const Color(0xFFE8D9C4));
    canvas.drawCircle(Offset(w * 0.86, w * 0.16), w * 0.035, _stroke(w));
  }

  void _pencilHolder(Canvas canvas, Size s) {
    // 둥근 연필꽂이 통. 네모 컵이 아니게 그린다.
    final w = s.width;
    _drawPencil(canvas, s, Offset(w * 0.38, w * 0.08), -0.25, const Color(0xFFE24B4B));
    _drawPencil(canvas, s, Offset(w * 0.50, w * 0.02), 0.05, const Color(0xFF3F7CC4));
    _drawPencil(canvas, s, Offset(w * 0.62, w * 0.08), 0.28, const Color(0xFFE0A800));
    _cylinder(
      canvas,
      s,
      body: const Color(0xFFE8A05A),
      lid: const Color(0xFFD4893E),
      shade: const Color(0xFFC47A36),
      x: 0.22,
      y: 0.36,
      bw: 0.56,
      bh: 0.42,
      cap: 0.18,
      openTop: true,
    );
  }

  void _drawPencil(Canvas canvas, Size s, Offset top, double tilt, Color color) {
    final w = s.width;
    canvas.save();
    canvas.translate(top.dx, top.dy);
    canvas.rotate(tilt);
    final body = RRect.fromRectAndRadius(Rect.fromLTWH(-w * 0.045, w * 0.07, w * 0.09, w * 0.36), Radius.circular(w * 0.012));
    canvas.drawRRect(body, Paint()..color = color);
    canvas.drawRRect(body, _stroke(w));
    final wood = Path()
      ..moveTo(-w * 0.045, w * 0.07)
      ..lineTo(0, 0)
      ..lineTo(w * 0.045, w * 0.07)
      ..close();
    _fillStroke(canvas, wood, const Color(0xFFF3D7A4), w);
    final tip = Path()
      ..moveTo(-w * 0.016, w * 0.03)
      ..lineTo(0, 0)
      ..lineTo(w * 0.016, w * 0.03)
      ..close();
    canvas.drawPath(tip, Paint()..color = const Color(0xFF4A3728));
    canvas.restore();
  }

  void _soccerBall(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.38;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawCircle(c, r, _stroke(w));
    Path pentagon(Offset center, double pr) {
      final p = Path();
      for (var i = 0; i < 5; i++) {
        final a = -math.pi / 2 + i * 2 * math.pi / 5;
        final pt = center + Offset(math.cos(a) * pr, math.sin(a) * pr);
        if (i == 0) {
          p.moveTo(pt.dx, pt.dy);
        } else {
          p.lineTo(pt.dx, pt.dy);
        }
      }
      p.close();
      return p;
    }

    _fillStroke(canvas, pentagon(c, w * 0.13), _ink, w);
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      final mid = c + Offset(math.cos(a) * w * 0.13, math.sin(a) * w * 0.13);
      final far = c + Offset(math.cos(a) * r * 0.92, math.sin(a) * r * 0.92);
      canvas.drawLine(mid, far, _stroke(w));
    }
  }

  void _marble(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.28;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFE8FFF8), Color(0xFF3CB8A0), Color(0xFF1E7A6A)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(rect),
    );
    final swirl = Path()
      ..moveTo(c.dx - r * 0.4, c.dy)
      ..cubicTo(c.dx - r * 0.1, c.dy - r * 0.5, c.dx + r * 0.2, c.dy + r * 0.4, c.dx + r * 0.45, c.dy);
    canvas.drawPath(
      swirl,
      Paint()
        ..color = const Color(0x88FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.04
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, r, _stroke(w));
    canvas.drawCircle(c + Offset(-r * 0.35, -r * 0.35), r * 0.16, Paint()..color = const Color(0xCCFFFFFF));
  }

  void _watermelon(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w * 0.54);
    final r = w * 0.38;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF5EAF4A));
    final stripe = Paint()
      ..color = const Color(0xFF3E7A32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.05
      ..strokeCap = StrokeCap.round;
    for (final dx in [-0.22, 0.0, 0.22]) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: r * 0.82), math.pi * (0.15 + dx * 0.15), math.pi * 0.7, false, stripe);
    }
    canvas.drawCircle(c, r, _stroke(w));
    // 꼭지
    final stem = Path()
      ..moveTo(c.dx - w * 0.03, c.dy - r + w * 0.02)
      ..lineTo(c.dx, c.dy - r - w * 0.08)
      ..lineTo(c.dx + w * 0.03, c.dy - r + w * 0.02)
      ..close();
    _fillStroke(canvas, stem, const Color(0xFF6B8F3A), w);
    canvas.drawCircle(c + Offset(-r * 0.35, -r * 0.35), r * 0.12, Paint()..color = const Color(0x55FFFFFF));
  }

  void _basketball(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.38;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFE07A2A));
    canvas.drawCircle(c, r, _stroke(w));
    canvas.drawLine(Offset(c.dx - r, c.dy), Offset(c.dx + r, c.dy), _stroke(w));
    canvas.drawLine(Offset(c.dx, c.dy - r), Offset(c.dx, c.dy + r), _stroke(w));
    canvas.drawArc(Rect.fromCenter(center: Offset(c.dx - r * 0.95, c.dy), width: r * 1.15, height: r * 1.8), -1.0, 2.0, false, _stroke(w));
    canvas.drawArc(Rect.fromCenter(center: Offset(c.dx + r * 0.95, c.dy), width: r * 1.15, height: r * 1.8), math.pi - 1.0, 2.0, false, _stroke(w));
  }

  void _baseball(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.38;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawCircle(c, r, _stroke(w));
    final stitch = Paint()
      ..color = const Color(0xFFD43B3B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, w * 0.022)
      ..strokeCap = StrokeCap.round;
    final left = Path()
      ..moveTo(c.dx - r * 0.15, c.dy - r * 0.85)
      ..cubicTo(c.dx - r * 0.85, c.dy - r * 0.35, c.dx - r * 0.85, c.dy + r * 0.35, c.dx - r * 0.15, c.dy + r * 0.85);
    final right = Path()
      ..moveTo(c.dx + r * 0.15, c.dy - r * 0.85)
      ..cubicTo(c.dx + r * 0.85, c.dy - r * 0.35, c.dx + r * 0.85, c.dy + r * 0.35, c.dx + r * 0.15, c.dy + r * 0.85);
    canvas.drawPath(left, stitch);
    canvas.drawPath(right, stitch);
  }

  void _setSquare(Canvas canvas, Size s) {
    final w = s.width;
    final outer = Path()
      ..moveTo(w * 0.14, w * 0.86)
      ..lineTo(w * 0.14, w * 0.16)
      ..lineTo(w * 0.86, w * 0.86)
      ..close();
    _fillStroke(canvas, outer, const Color(0xAA7BC97B), w);
    final inner = Path()
      ..moveTo(w * 0.28, w * 0.74)
      ..lineTo(w * 0.28, w * 0.40)
      ..lineTo(w * 0.62, w * 0.74)
      ..close();
    canvas.drawPath(inner, Paint()..color = const Color(0x66FFFFFF));
    canvas.drawPath(inner, _stroke(w));
    final tick = _stroke(w)..strokeWidth = math.max(1.2, w * 0.016);
    for (var i = 1; i <= 5; i++) {
      final y = w * (0.86 - 0.11 * i);
      canvas.drawLine(Offset(w * 0.14, y), Offset(w * 0.20, y), tick);
      final x = w * (0.14 + 0.12 * i);
      canvas.drawLine(Offset(x, w * 0.86), Offset(x, w * 0.80), tick);
    }
  }

  void _sandwich(Canvas canvas, Size s) {
    final w = s.width;
    Path tri(double ox, double oy) => Path()
      ..moveTo(w * 0.50 + ox, w * 0.12 + oy)
      ..lineTo(w * 0.88 + ox, w * 0.78 + oy)
      ..lineTo(w * 0.12 + ox, w * 0.78 + oy)
      ..close();
    _fillStroke(canvas, tri(0, w * 0.12), const Color(0xFFE8C07A), w);
    final ham = Path()
      ..moveTo(w * 0.14, w * 0.76)
      ..lineTo(w * 0.86, w * 0.76)
      ..lineTo(w * 0.90, w * 0.86)
      ..lineTo(w * 0.10, w * 0.86)
      ..close();
    canvas.drawPath(ham, Paint()..color = const Color(0xFFE07A8A));
    canvas.drawPath(ham, _stroke(w));
    final lettuce = Path()
      ..moveTo(w * 0.10, w * 0.80)
      ..quadraticBezierTo(w * 0.22, w * 0.72, w * 0.34, w * 0.80)
      ..quadraticBezierTo(w * 0.50, w * 0.70, w * 0.66, w * 0.80)
      ..quadraticBezierTo(w * 0.78, w * 0.72, w * 0.90, w * 0.80)
      ..lineTo(w * 0.88, w * 0.88)
      ..lineTo(w * 0.12, w * 0.88)
      ..close();
    canvas.drawPath(lettuce, Paint()..color = const Color(0xFF7BC45A));
    canvas.drawPath(lettuce, _stroke(w));
    _fillStroke(canvas, tri(0, 0), const Color(0xFFF3D7A4), w);
  }

  void _kimbap(Canvas canvas, Size s) {
    final w = s.width;
    final wrap = Path()
      ..moveTo(w * 0.50, w * 0.12)
      ..lineTo(w * 0.90, w * 0.86)
      ..lineTo(w * 0.10, w * 0.86)
      ..close();
    _fillStroke(canvas, wrap, const Color(0xFF2A4A38), w);
    // 위쪽 밥이 보이는 모서리
    final rice = Path()
      ..moveTo(w * 0.50, w * 0.20)
      ..lineTo(w * 0.68, w * 0.52)
      ..lineTo(w * 0.32, w * 0.52)
      ..close();
    _fillStroke(canvas, rice, const Color(0xFFFFF7E8), w);
    canvas.drawCircle(Offset(w * 0.50, w * 0.40), w * 0.035, Paint()..color = const Color(0xFFE24B4B));
    canvas.drawCircle(Offset(w * 0.44, w * 0.44), w * 0.02, Paint()..color = const Color(0xFFFFB040));
  }

  void _trafficSign(Canvas canvas, Size s) {
    final w = s.width;
    // 기둥
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.46, w * 0.62, w * 0.08, w * 0.30), Radius.circular(w * 0.01)),
      Paint()..color = const Color(0xFF8A8F96),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.46, w * 0.62, w * 0.08, w * 0.30), Radius.circular(w * 0.01)),
      _stroke(w),
    );
    final outer = Path()
      ..moveTo(w * 0.50, w * 0.10)
      ..lineTo(w * 0.88, w * 0.72)
      ..lineTo(w * 0.12, w * 0.72)
      ..close();
    _fillStroke(canvas, outer, const Color(0xFFE24B4B), w);
    final inner = Path()
      ..moveTo(w * 0.50, w * 0.22)
      ..lineTo(w * 0.78, w * 0.66)
      ..lineTo(w * 0.22, w * 0.66)
      ..close();
    _fillStroke(canvas, inner, const Color(0xFFFFFDF8), w);
    // 느낌표
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(w * 0.50, w * 0.44), width: w * 0.06, height: w * 0.20), Radius.circular(w * 0.02)),
      Paint()..color = _ink,
    );
    canvas.drawCircle(Offset(w * 0.50, w * 0.60), w * 0.035, Paint()..color = _ink);
  }

  void _notebook(Canvas canvas, Size s) {
    final w = s.width;
    final page = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.16, w * 0.12, w * 0.68, w * 0.76), Radius.circular(w * 0.02));
    canvas.drawRRect(page, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawRRect(page, _stroke(w));
    // 왼쪽 제본
    canvas.drawRect(Rect.fromLTWH(w * 0.16, w * 0.12, w * 0.10, w * 0.76), Paint()..color = const Color(0xFF3F7CC4));
    canvas.drawRect(Rect.fromLTWH(w * 0.16, w * 0.12, w * 0.10, w * 0.76), _stroke(w));
    final line = _stroke(w)
      ..color = const Color(0xFF9DB7F0)
      ..strokeWidth = math.max(1.2, w * 0.016);
    for (var i = 0; i < 5; i++) {
      final y = w * (0.30 + i * 0.10);
      canvas.drawLine(Offset(w * 0.32, y), Offset(w * 0.78, y), line);
    }
  }

  void _window(Canvas canvas, Size s) {
    final w = s.width;
    final frame = Rect.fromLTWH(w * 0.14, w * 0.14, w * 0.72, w * 0.72);
    canvas.drawRect(frame, Paint()..color = const Color(0xFFB7E3F7));
    canvas.drawRect(frame, _stroke(w)..strokeWidth = math.max(4.0, w * 0.05));
    canvas.drawLine(Offset(frame.center.dx, frame.top), Offset(frame.center.dx, frame.bottom), _stroke(w)..strokeWidth = math.max(3.0, w * 0.036));
    canvas.drawLine(Offset(frame.left, frame.center.dy), Offset(frame.right, frame.center.dy), _stroke(w)..strokeWidth = math.max(3.0, w * 0.036));
    canvas.drawCircle(Offset(w * 0.32, w * 0.32), w * 0.05, Paint()..color = const Color(0x66FFFFFF));
  }

  void _frame(Canvas canvas, Size s) {
    final w = s.width;
    final outer = Rect.fromLTWH(w * 0.12, w * 0.12, w * 0.76, w * 0.76);
    canvas.drawRect(outer, Paint()..color = const Color(0xFFC9A05A));
    canvas.drawRect(outer, _stroke(w));
    final inner = outer.deflate(w * 0.08);
    canvas.drawRect(inner, Paint()..color = const Color(0xFF9ED7F0));
    canvas.drawRect(inner, _stroke(w));
    // 해와 언덕
    canvas.drawCircle(Offset(inner.left + inner.width * 0.70, inner.top + inner.height * 0.32), w * 0.08, Paint()..color = const Color(0xFFF0C84A));
    final hill = Path()
      ..moveTo(inner.left, inner.bottom)
      ..quadraticBezierTo(inner.center.dx, inner.center.dy, inner.right, inner.bottom)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF6BBF6B));
  }

  void _sketchbook(Canvas canvas, Size s) {
    final w = s.width;
    final cover = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.14, w * 0.18, w * 0.72, w * 0.70), Radius.circular(w * 0.02));
    canvas.drawRRect(cover, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawRRect(cover, _stroke(w));
    // 위 스프링
    final ring = Paint()
      ..color = const Color(0xFF7A8B98)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.0, w * 0.022);
    for (var i = 0; i < 6; i++) {
      final x = w * (0.24 + i * 0.10);
      canvas.drawArc(Rect.fromCenter(center: Offset(x, w * 0.18), width: w * 0.07, height: w * 0.10), math.pi, math.pi, false, ring);
    }
    // 표지 낙서(색 동그라미)
    canvas.drawCircle(Offset(w * 0.38, w * 0.48), w * 0.08, Paint()..color = const Color(0x66E24B4B));
    canvas.drawCircle(Offset(w * 0.58, w * 0.58), w * 0.10, Paint()..color = const Color(0x663F7CC4));
    canvas.drawCircle(Offset(w * 0.50, w * 0.68), w * 0.07, Paint()..color = const Color(0x66E0A800));
  }

  void _coin(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.36;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFE0B84A));
    canvas.drawCircle(c, r, _stroke(w));
    canvas.drawCircle(c, r * 0.78, _stroke(w)..strokeWidth = math.max(1.6, w * 0.02));
    // 간단한 꽃
    for (var i = 0; i < 5; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      canvas.drawCircle(c + Offset(math.cos(a) * r * 0.32, math.sin(a) * r * 0.32), r * 0.14, Paint()..color = const Color(0xFFF0D278));
      canvas.drawCircle(c + Offset(math.cos(a) * r * 0.32, math.sin(a) * r * 0.32), r * 0.14, _stroke(w)..strokeWidth = 1.4);
    }
    canvas.drawCircle(c, r * 0.16, Paint()..color = const Color(0xFFC9962A));
    canvas.drawCircle(c, r * 0.16, _stroke(w));
  }

  void _plate(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.40;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFF4F1EA));
    canvas.drawCircle(c, r, _stroke(w));
    canvas.drawCircle(c, r * 0.68, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawCircle(c, r * 0.68, _stroke(w));
    canvas.drawCircle(c, r * 0.18, Paint()..color = const Color(0x33B7D6E8));
  }

  void _roundClock(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.38;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFFFFFDF8));
    canvas.drawCircle(c, r, _stroke(w));
    canvas.drawCircle(c, r * 0.88, _stroke(w)..strokeWidth = math.max(1.4, w * 0.018));
    for (var i = 0; i < 12; i++) {
      final a = -math.pi / 2 + i * math.pi / 6;
      final long = i % 3 == 0;
      final p1 = c + Offset(math.cos(a) * r * (long ? 0.70 : 0.78), math.sin(a) * r * (long ? 0.70 : 0.78));
      final p2 = c + Offset(math.cos(a) * r * 0.86, math.sin(a) * r * 0.86);
      canvas.drawLine(p1, p2, _stroke(w)..strokeWidth = long ? math.max(2.2, w * 0.028) : math.max(1.4, w * 0.016));
    }
    // 3시
    canvas.drawLine(c, c + Offset(r * 0.50, 0), _stroke(w)..strokeWidth = math.max(2.4, w * 0.032));
    canvas.drawLine(c, c + Offset(0, -r * 0.28), _stroke(w)..strokeWidth = math.max(3.0, w * 0.04));
    canvas.drawCircle(c, w * 0.025, Paint()..color = _ink);
  }

  void _button(Canvas canvas, Size s) {
    final w = s.width;
    final c = Offset(w / 2, w / 2);
    final r = w * 0.34;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF3F7CC4));
    canvas.drawCircle(c, r, _stroke(w));
    canvas.drawCircle(c, r * 0.82, _stroke(w)..strokeWidth = math.max(1.6, w * 0.02));
    const offsets = [(-0.22, -0.22), (0.22, -0.22), (-0.22, 0.22), (0.22, 0.22)];
    for (final (dx, dy) in offsets) {
      canvas.drawCircle(c + Offset(r * dx, r * dy), r * 0.12, Paint()..color = const Color(0xFFE8F1FA));
      canvas.drawCircle(c + Offset(r * dx, r * dy), r * 0.12, _stroke(w));
    }
    final thread = Paint()
      ..color = const Color(0xFFFFF6C8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, w * 0.02);
    canvas.drawLine(c + Offset(-r * 0.22, -r * 0.22), c + Offset(r * 0.22, r * 0.22), thread);
    canvas.drawLine(c + Offset(r * 0.22, -r * 0.22), c + Offset(-r * 0.22, r * 0.22), thread);
  }

  @override
  bool shouldRepaint(covariant ElemObjectPainter old) => old.item != item;
}
