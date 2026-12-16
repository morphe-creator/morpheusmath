import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/social/high_v2/common.dart';
import 'package:morpheusmath/features/social/high_v2/template/spec.dart';

/// 장면 일러스트 레지스트리: SceneSpec.kind → 그림. 새 장면은 여기에 키만 추가.
final Map<String, CustomPainter Function()> sceneRegistry = {
  'subway_vs_bike': () => _SubwayVsBikePainter(),
};

class SceneCard extends StatelessWidget {
  const SceneCard(this.spec, {super.key});
  final SceneSpec spec;
  @override
  Widget build(BuildContext context) {
    final painter = sceneRegistry[spec.kind]!();
    return Stack(children: [
      Positioned.fill(child: CustomPaint(painter: painter)),
      for (final t in spec.tags)
        Positioned(
          left: u(12),
          top: t.top ? u(10) : null,
          bottom: t.top ? null : u(10),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: u(9), vertical: u(4)),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(u(10)), border: Border.all(color: t.color, width: 1.6)),
            child: MT(t.text, size: 17, color: t.color, weight: FontWeight.w800, height: 1.25),
          ),
        ),
    ]);
  }
}

class _SubwayVsBikePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, s.height), [const Color(0xFFDDEEFF), const Color(0xFFFFF4E0)]));
    final h = s.height;
    final lane1 = h * 0.40, lane2 = h * 0.88;
    c.drawRect(Rect.fromLTWH(0, lane1, s.width, u(5)), Paint()..color = const Color(0xFF8C8794));
    c.drawRect(Rect.fromLTWH(0, lane2, s.width, u(8)), Paint()..color = const Color(0xFF9E9AA6));
    var x = s.width * 0.28;
    final bw = s.width * 0.20;
    for (var i = 0; i < 2; i++) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, lane1 - h * 0.26, bw, h * 0.26), Radius.circular(u(12)));
      c.drawRRect(r, Paint()..color = const Color(0xFFF4F7FC));
      c.drawRRect(r, Paint()..color = kBlue..style = PaintingStyle.stroke..strokeWidth = u(2.5));
      c.drawRect(Rect.fromLTWH(x + 2, lane1 - h * 0.09, bw - 4, u(7)), Paint()..color = kBlue);
      for (var k = 0; k < 3; k++) {
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + bw * (0.09 + k * 0.30), lane1 - h * 0.22, bw * 0.22, h * 0.09), Radius.circular(u(4))), Paint()..color = const Color(0xFF9CC8F5));
      }
      for (final wx in [0.2, 0.8]) {
        c.drawCircle(Offset(x + bw * wx, lane1 - u(1)), u(7), Paint()..color = kInk);
      }
      x += bw + u(6);
    }
    final ap = Paint()..color = kBlue..strokeWidth = u(4)..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final ax = s.width * 0.04 + i * 0.07 * s.width;
      c.drawLine(Offset(ax, lane1 - h * 0.13), Offset(ax + s.width * 0.05, lane1 - h * 0.13), ap);
    }
    final bx = s.width * 0.62, by = lane2 - u(2);
    final rr = h * 0.115;
    final bp = Paint()..color = kInk..style = PaintingStyle.stroke..strokeWidth = u(3.2)..strokeCap = StrokeCap.round;
    c.drawCircle(Offset(bx, by - rr), rr, bp);
    c.drawCircle(Offset(bx + rr * 2.6, by - rr), rr, bp);
    final seat = Offset(bx + rr * 1.0, by - rr * 2.2), mid = Offset(bx + rr * 1.5, by - rr), hand = Offset(bx + rr * 2.3, by - rr * 2.3);
    c.drawLine(Offset(bx, by - rr), mid, bp);
    c.drawLine(mid, seat, bp);
    c.drawLine(seat, hand, bp);
    c.drawLine(mid, Offset(bx + rr * 2.6, by - rr), bp);
    c.drawLine(hand, Offset(bx + rr * 2.6, by - rr), bp);
    final body = Paint()..color = kOrange..style = PaintingStyle.stroke..strokeWidth = u(5)..strokeCap = StrokeCap.round;
    c.drawLine(seat, seat + Offset(rr * .5, -rr * 1.2), body);
    c.drawLine(seat + Offset(rr * .5, -rr * 1.2), hand, body);
    c.drawCircle(seat + Offset(rr * .62, -rr * 1.65), rr * .38, Paint()..color = const Color(0xFFFFD3A8));
    final sp = Paint()..color = kOrange..strokeWidth = u(4)..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final len = u(14) + i * u(20);
      final y = by - rr * (0.6 + i * 0.55);
      c.drawLine(Offset(bx - u(12), y), Offset(bx - u(12) - len, y), sp);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
