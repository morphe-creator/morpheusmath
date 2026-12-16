/// 초3 과학 관찰 그림 소품(추가분). 이모지로 또렷하게 나타내기 어려운 사물을 `CustomPaint`로 그린다.
///
/// 문항 그림에서는 기존 소품과 똑같이 `@코드`로 적는다(예: `st('@spring', 0.5, 0.5, 0.3)`).
/// - 기본 소품 표([ElemSciProp.aspects])는 초1 그림 검사(「모든 소품이 실제로 그려진다」)가
///   그대로 통과하도록 건드리지 않고, 초3 소품은 이 파일의 [kElemSciG3PropAspects]에 따로 둔다.
/// - [ElemSciProp.widthFor]·[ElemSciPropPainter]는 기본 표에 없는 코드를 이 파일에서 찾는다.
/// - 소품에는 글자·숫자·화살표·정답 표시를 넣지 않는다(눈금은 선으로만 그린다).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 초3 소품과 가로:세로 비율.
const kElemSciG3PropAspects = <String, double>{
  'spring': 0.45,
  'springscale': 0.42,
  'beaker': 0.85,
  'pupa': 0.55,
  'beanpod': 1.7,
  'bean': 1.35,
  'tadpole': 1.4,
  'frogeggs': 1.3,
  'cabbageegg': 1.1,
  'stringphone': 2.6,
  'tuningfork': 0.5,
};

/// 초3 소품 [code]를 그린다. 모르는 코드면 아무것도 그리지 않고 false.
bool paintElemSciG3Prop(Canvas canvas, Size size, String code) {
  if (size.isEmpty) return false;
  switch (code) {
    case 'spring':
      _spring(canvas, size);
      return true;
    case 'springscale':
      _springScale(canvas, size);
      return true;
    case 'beaker':
      _beaker(canvas, size);
      return true;
    case 'pupa':
      _pupa(canvas, size);
      return true;
    case 'beanpod':
      _beanPod(canvas, size);
      return true;
    case 'bean':
      _bean(canvas, size);
      return true;
    case 'tadpole':
      _tadpole(canvas, size);
      return true;
    case 'frogeggs':
      _frogEggs(canvas, size);
      return true;
    case 'cabbageegg':
      _cabbageEgg(canvas, size);
      return true;
    case 'stringphone':
      _stringPhone(canvas, size);
      return true;
    case 'tuningfork':
      _tuningFork(canvas, size);
      return true;
  }
  return false;
}

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// 용수철 코일을 [top]~[bottom] 사이에 [turns]번 감아 그린다(용수철저울·게임 무대에서도 쓴다).
void paintElemSciCoil(Canvas c, Offset top, double bottom, double halfWidth, {int turns = 8, double stroke = 3}) {
  final len = bottom - top.dy;
  if (len <= 0) return;
  final back = _stroke(const Color(0xFF78909C), stroke);
  final front = _stroke(const Color(0xFFB0BEC5), stroke);
  final step = len / turns;
  for (var i = 0; i < turns; i++) {
    final y = top.dy + i * step;
    // 뒤쪽 반 바퀴(어둡게) → 앞쪽 반 바퀴(밝게).
    c.drawLine(Offset(top.dx + halfWidth, y), Offset(top.dx - halfWidth, y + step * 0.5), back);
    c.drawLine(Offset(top.dx - halfWidth, y + step * 0.5), Offset(top.dx + halfWidth, y + step), front);
  }
}

/// 위아래에 고리가 달린 용수철.
void _spring(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final hook = _stroke(const Color(0xFF607D8B), math.max(2, w * 0.08));
  c.drawArc(Rect.fromCircle(center: Offset(w / 2, h * 0.07), radius: w * 0.14), math.pi * 0.1, math.pi * 1.8, false, hook);
  c.drawLine(Offset(w / 2, h * 0.13), Offset(w / 2, h * 0.17), hook);
  paintElemSciCoil(c, Offset(w / 2, h * 0.17), h * 0.83, w * 0.36, turns: 9, stroke: math.max(2, w * 0.07));
  c.drawLine(Offset(w / 2, h * 0.83), Offset(w / 2, h * 0.87), hook);
  c.drawArc(Rect.fromCircle(center: Offset(w / 2, h * 0.92), radius: w * 0.14), -math.pi * 0.9, math.pi * 1.8, false, hook);
}

/// 용수철저울: 위 고리 · 투명한 통 안의 용수철 · 눈금 선(숫자 없음) · 바늘 · 아래 고리.
void _springScale(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final metal = _stroke(const Color(0xFF546E7A), math.max(2, w * 0.07));
  c.drawArc(Rect.fromCircle(center: Offset(w / 2, h * 0.05), radius: w * 0.13), math.pi * 0.1, math.pi * 1.8, false, metal);
  final tube = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.18, h * 0.1, w * 0.82, h * 0.84), Radius.circular(w * 0.18));
  c.drawRRect(tube, _fill(const Color(0xFFE3F2FD).withValues(alpha: 0.85)));
  c.drawRRect(tube, _stroke(const Color(0xFF1E88E5), math.max(2, w * 0.05)));
  final tick = _stroke(const Color(0xFF90A4AE), math.max(1, w * 0.025));
  for (var i = 0; i <= 8; i++) {
    final y = h * (0.16 + 0.08 * i);
    c.drawLine(Offset(w * 0.64, y), Offset(w * (i.isEven ? 0.78 : 0.73), y), tick);
  }
  paintElemSciCoil(c, Offset(w * 0.42, h * 0.14), h * 0.5, w * 0.14, turns: 7, stroke: math.max(1.5, w * 0.04));
  c.drawLine(Offset(w * 0.42, h * 0.5), Offset(w * 0.42, h * 0.88), metal);
  c.drawLine(Offset(w * 0.42, h * 0.5), Offset(w * 0.62, h * 0.5), _stroke(const Color(0xFFE53935), math.max(2, w * 0.05)));
  c.drawArc(Rect.fromCircle(center: Offset(w * 0.42, h * 0.93), radius: w * 0.12), -math.pi * 0.9, math.pi * 1.8, false, metal);
}

/// 눈금 비커: 투명한 몸통 · 따르는 입 · 파란 물 · 눈금 선.
void _beaker(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final body = Path()
    ..moveTo(w * 0.04, h * 0.06)
    ..lineTo(w * 0.16, h * 0.12)
    ..lineTo(w * 0.16, h * 0.9)
    ..quadraticBezierTo(w * 0.16, h * 0.97, w * 0.26, h * 0.97)
    ..lineTo(w * 0.86, h * 0.97)
    ..quadraticBezierTo(w * 0.96, h * 0.97, w * 0.96, h * 0.9)
    ..lineTo(w * 0.96, h * 0.06);
  final water = Rect.fromLTRB(w * 0.17, h * 0.52, w * 0.95, h * 0.96);
  c.drawRect(water, _fill(const Color(0xFF4FC3F7).withValues(alpha: 0.75)));
  c.drawLine(Offset(water.left, water.top), Offset(water.right, water.top), _stroke(const Color(0xFF0288D1), math.max(1.5, h * 0.02)));
  c.drawPath(body, _stroke(const Color(0xFF78909C), math.max(2, w * 0.04)));
  final tick = _stroke(const Color(0xFF607D8B), math.max(1, w * 0.02));
  for (var i = 1; i <= 4; i++) {
    final y = h * (0.18 + 0.17 * i);
    c.drawLine(Offset(w * 0.7, y), Offset(w * 0.9, y), tick);
  }
  c.drawLine(Offset(w * 0.3, h * 0.2), Offset(w * 0.3, h * 0.46), _stroke(Colors.white.withValues(alpha: 0.85), math.max(2, w * 0.05)));
}

/// 줄기에 실로 붙은 연둣빛 번데기.
void _pupa(Canvas c, Size s) {
  final w = s.width, h = s.height;
  c.drawLine(Offset(w * 0.05, h * 0.06), Offset(w * 0.95, h * 0.02), _stroke(const Color(0xFF6D4C41), math.max(2, w * 0.08)));
  c.drawLine(Offset(w * 0.5, h * 0.05), Offset(w * 0.5, h * 0.16), _stroke(const Color(0xFFBDBDBD), math.max(1, w * 0.03)));
  final body = Path()
    ..moveTo(w * 0.5, h * 0.14)
    ..cubicTo(w * 0.92, h * 0.28, w * 0.86, h * 0.72, w * 0.52, h * 0.97)
    ..cubicTo(w * 0.16, h * 0.72, w * 0.1, h * 0.3, w * 0.5, h * 0.14)
    ..close();
  c.drawPath(body, _fill(const Color(0xFFAED581)));
  c.drawPath(body, _stroke(const Color(0xFF689F38), math.max(1.5, w * 0.05)));
  final ridge = _stroke(const Color(0xFF7CB342), math.max(1, w * 0.035));
  for (var i = 1; i <= 3; i++) {
    final y = h * (0.35 + 0.15 * i);
    c.drawLine(Offset(w * (0.3 + 0.04 * i), y), Offset(w * (0.72 - 0.04 * i), y), ridge);
  }
}

/// 초록 강낭콩 꼬투리(볼록한 씨 자리 네 개).
void _beanPod(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final pod = Path()
    ..moveTo(w * 0.04, h * 0.5)
    ..cubicTo(w * 0.2, h * 0.02, w * 0.78, h * 0.02, w * 0.97, h * 0.3)
    ..cubicTo(w * 0.8, h * 0.98, w * 0.22, h * 0.98, w * 0.04, h * 0.5)
    ..close();
  c.drawPath(pod, _fill(const Color(0xFF8BC34A)));
  for (var i = 0; i < 4; i++) {
    c.drawOval(Rect.fromCenter(center: Offset(w * (0.24 + i * 0.18), h * 0.48), width: w * 0.15, height: h * 0.42), _fill(const Color(0xFF9CCC65)));
  }
  c.drawPath(pod, _stroke(const Color(0xFF558B2F), math.max(1.5, h * 0.06)));
  c.drawLine(Offset(w * 0.97, h * 0.3), Offset(w * 0.99, h * 0.1), _stroke(const Color(0xFF558B2F), math.max(1.5, h * 0.06)));
}

/// 콩팥 모양 강낭콩 씨.
void _bean(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final bean = Path()
    ..moveTo(w * 0.1, h * 0.5)
    ..cubicTo(w * 0.05, h * 0.05, w * 0.95, h * 0.0, w * 0.95, h * 0.5)
    ..cubicTo(w * 0.95, h * 0.95, w * 0.62, h * 0.98, w * 0.5, h * 0.72)
    ..cubicTo(w * 0.4, h * 0.98, w * 0.12, h * 0.95, w * 0.1, h * 0.5)
    ..close();
  c.drawPath(bean, _fill(const Color(0xFFB0413E)));
  c.drawPath(bean, _stroke(const Color(0xFF7B1F1C), math.max(1.2, h * 0.05)));
  c.drawOval(Rect.fromCenter(center: Offset(w * 0.36, h * 0.32), width: w * 0.22, height: h * 0.16), _fill(Colors.white.withValues(alpha: 0.45)));
}

/// 올챙이(동그란 머리 + 꼬리).
void _tadpole(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final head = Offset(w * 0.32, h * 0.5);
  final tail = Path()
    ..moveTo(head.dx + w * 0.12, head.dy - h * 0.08)
    ..quadraticBezierTo(w * 0.62, h * 0.2, w * 0.78, h * 0.45)
    ..quadraticBezierTo(w * 0.9, h * 0.62, w * 0.98, h * 0.5)
    ..quadraticBezierTo(w * 0.86, h * 0.8, w * 0.66, h * 0.62)
    ..quadraticBezierTo(w * 0.52, h * 0.56, head.dx + w * 0.12, head.dy + h * 0.1)
    ..close();
  c.drawPath(tail, _fill(const Color(0xFF546E7A)));
  c.drawOval(Rect.fromCenter(center: head, width: w * 0.5, height: h * 0.62), _fill(const Color(0xFF37474F)));
  c.drawCircle(head.translate(-w * 0.08, -h * 0.1), w * 0.06, _fill(Colors.white));
  c.drawCircle(head.translate(-w * 0.08, -h * 0.1), w * 0.03, _fill(Colors.black));
}

/// 투명한 우무 속 까만 점이 박힌 개구리 알 덩어리.
void _frogEggs(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final r = math.min(w, h) * 0.13;
  final rnd = math.Random(11);
  final jelly = _fill(const Color(0xFFE0F7FA).withValues(alpha: 0.85));
  final rim = _stroke(const Color(0xFF80DEEA), math.max(1, r * 0.12));
  final centers = <Offset>[];
  for (var row = 0; row < 3; row++) {
    for (var col = 0; col < 4; col++) {
      centers.add(Offset(w * (0.17 + col * 0.22) + (row.isOdd ? r * 0.9 : 0), h * (0.24 + row * 0.26) + rnd.nextDouble() * r * 0.3));
    }
  }
  for (final o in centers) {
    c.drawCircle(o, r, jelly);
    c.drawCircle(o, r, rim);
  }
  for (final o in centers) {
    c.drawCircle(o, r * 0.32, _fill(const Color(0xFF263238)));
  }
}

/// 배춧잎 조각 위의 작고 노란 배추흰나비 알.
void _cabbageEgg(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final leaf = Path()
    ..moveTo(w * 0.04, h * 0.6)
    ..cubicTo(w * 0.1, h * 0.04, w * 0.9, h * 0.02, w * 0.96, h * 0.42)
    ..cubicTo(w * 0.9, h * 0.96, w * 0.2, h * 0.98, w * 0.04, h * 0.6)
    ..close();
  c.drawPath(leaf, _fill(const Color(0xFFC5E1A5)));
  c.drawPath(leaf, _stroke(const Color(0xFF7CB342), math.max(1.5, w * 0.03)));
  c.drawLine(Offset(w * 0.06, h * 0.6), Offset(w * 0.9, h * 0.44), _stroke(const Color(0xFFF1F8E9), math.max(2, w * 0.04)));
  final egg = _fill(const Color(0xFFFFD54F));
  final edge = _stroke(const Color(0xFFF9A825), math.max(0.8, w * 0.012));
  for (final (x, y) in const [(0.32, 0.36), (0.46, 0.3), (0.58, 0.66), (0.72, 0.58)]) {
    final r = Rect.fromCenter(center: Offset(w * x, h * y), width: w * 0.06, height: h * 0.16);
    c.drawOval(r, egg);
    c.drawOval(r, edge);
  }
}

/// 종이컵 두 개를 팽팽한 실로 이은 실 전화기.
void _stringPhone(Canvas c, Size s) {
  final w = s.width, h = s.height;
  void cup(double cx, bool facingRight) {
    final mouth = facingRight ? cx + w * 0.07 : cx - w * 0.07;
    final base = facingRight ? cx - w * 0.07 : cx + w * 0.07;
    final p = Path()
      ..moveTo(base, h * 0.32)
      ..lineTo(mouth, h * 0.12)
      ..lineTo(mouth, h * 0.88)
      ..lineTo(base, h * 0.68)
      ..close();
    c.drawPath(p, _fill(const Color(0xFFFFF3E0)));
    c.drawPath(p, _stroke(const Color(0xFFFF8A65), math.max(1.5, h * 0.04)));
    c.drawLine(Offset(mouth, h * 0.12), Offset(mouth, h * 0.88), _stroke(const Color(0xFFFFAB91), math.max(2, h * 0.06)));
  }

  c.drawLine(Offset(w * 0.1, h * 0.5), Offset(w * 0.9, h * 0.5), _stroke(const Color(0xFF8D6E63), math.max(1.2, h * 0.025)));
  cup(w * 0.1, false);
  cup(w * 0.9, true);
}

/// 소리굽쇠: 두 갈래 쇠막대 + 손잡이.
void _tuningFork(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final metal = _stroke(const Color(0xFF90A4AE), math.max(3, w * 0.14));
  final shine = _stroke(const Color(0xFFECEFF1), math.max(1, w * 0.04));
  final fork = Path()
    ..moveTo(w * 0.25, h * 0.04)
    ..lineTo(w * 0.25, h * 0.5)
    ..quadraticBezierTo(w * 0.25, h * 0.64, w * 0.5, h * 0.64)
    ..quadraticBezierTo(w * 0.75, h * 0.64, w * 0.75, h * 0.5)
    ..lineTo(w * 0.75, h * 0.04);
  c.drawPath(fork, metal);
  c.drawLine(Offset(w * 0.22, h * 0.08), Offset(w * 0.22, h * 0.45), shine);
  c.drawLine(Offset(w * 0.5, h * 0.64), Offset(w * 0.5, h * 0.96), _stroke(const Color(0xFF607D8B), math.max(3, w * 0.16)));
}
