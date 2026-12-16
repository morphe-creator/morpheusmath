/// 초5 과학 관찰 그림 소품(추가분). 이모지로 또렷하게 나타내기 어려운 사물을 `CustomPaint`로 그린다.
///
/// 문항 그림에서는 기존 소품과 똑같이 `@코드`로 적는다(예: `st('@thermo', 0.5, 0.5, 0.2)`).
/// - 기본 소품 표([ElemSciProp.aspects])는 건드리지 않고, 초5 소품은 [kElemSciG5PropAspects]에 따로 둔다.
/// - [ElemSciProp.widthFor]·[ElemSciPropPainter]는 기본 표 → 초3 → 초4 → 초5 순서로 코드를 찾는다.
/// - 소품에는 글자·숫자·화살표·정답 표시를 넣지 않는다. 온도계·습도계 눈금은 짧은 선으로만 그린다.
/// - 리트머스 종이와 지시약은 "아직 반응하지 않은" 처음 색으로만 그려 정답을 드러내지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 초5 소품과 가로:세로 비율.
const kElemSciG5PropAspects = <String, double>{
  'thermo': 0.3,
  'alcohollamp': 0.9,
  'dropper': 0.35,
  'litmusred': 0.45,
  'litmusblue': 0.45,
  'redcabbage': 1.1,
  'crystal': 1.2,
  'mercury': 1.0,
  'venus': 1.0,
  'mars': 1.0,
  'jupiter': 1.0,
  'saturn': 1.9,
  'uranus': 1.0,
  'neptune': 1.0,
  'hygrometer': 0.9,
  'crosswalk': 1.8,
  'thermos': 0.5,
};

/// 초5 소품 [code]를 그린다. 모르는 코드면 아무것도 그리지 않고 false.
bool paintElemSciG5Prop(Canvas canvas, Size size, String code) {
  if (size.isEmpty) return false;
  switch (code) {
    case 'thermo':
      paintElemSciThermometer(canvas, Rect.fromLTWH(size.width * 0.18, size.height * 0.03, size.width * 0.64, size.height * 0.94), level: 0.55);
      return true;
    case 'alcohollamp':
      _alcoholLamp(canvas, size);
      return true;
    case 'dropper':
      _dropper(canvas, size);
      return true;
    case 'litmusred':
      _litmus(canvas, size, const Color(0xFFF48FB1));
      return true;
    case 'litmusblue':
      _litmus(canvas, size, const Color(0xFF90CAF9));
      return true;
    case 'redcabbage':
      _redCabbage(canvas, size);
      return true;
    case 'crystal':
      _crystal(canvas, size);
      return true;
    case 'mercury':
    case 'venus':
    case 'mars':
    case 'jupiter':
    case 'uranus':
    case 'neptune':
      paintElemSciPlanet(canvas, Offset(size.width / 2, size.height / 2), math.min(size.width, size.height) * 0.46, code);
      return true;
    case 'saturn':
      paintElemSciPlanet(canvas, Offset(size.width / 2, size.height / 2), size.height * 0.4, 'saturn');
      return true;
    case 'hygrometer':
      _hygrometer(canvas, size);
      return true;
    case 'crosswalk':
      _crosswalk(canvas, size);
      return true;
    case 'thermos':
      _thermos(canvas, size);
      return true;
  }
  return false;
}

const _ink = Color(0xFF37474F);

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// 알코올 온도계: 유리관 · 붉은 액체 기둥([level] 0~1) · 아래 둥근 구 · 숫자 없는 눈금.
void paintElemSciThermometer(Canvas c, Rect r, {double level = 0.5, Color liquid = const Color(0xFFE53935)}) {
  final w = r.width;
  final bulbR = w * 0.42;
  final bulb = Offset(r.center.dx, r.bottom - bulbR);
  final tubeW = w * 0.36;
  final tube = RRect.fromRectAndRadius(
    Rect.fromLTRB(r.center.dx - tubeW / 2, r.top, r.center.dx + tubeW / 2, bulb.dy),
    Radius.circular(tubeW / 2),
  );
  final line = math.max(1.2, w * 0.07);
  c.drawRRect(tube, _fill(Colors.white));
  final top = bulb.dy - (bulb.dy - r.top - tubeW * 0.6) * level.clamp(0.0, 1.0);
  c.drawRect(Rect.fromLTRB(r.center.dx - tubeW * 0.2, top, r.center.dx + tubeW * 0.2, bulb.dy), _fill(liquid));
  c.drawCircle(bulb, bulbR, _fill(liquid));
  c.drawRRect(tube, _stroke(_ink, line));
  c.drawCircle(bulb, bulbR, _stroke(_ink, line));
  final tick = _stroke(_ink.withValues(alpha: 0.6), line * 0.6);
  for (var i = 1; i <= 6; i++) {
    final y = bulb.dy - bulbR - (bulb.dy - bulbR - r.top - tubeW * 0.5) * i / 7;
    final len = i.isEven ? tubeW * 0.9 : tubeW * 0.55;
    c.drawLine(Offset(r.center.dx + tubeW / 2, y), Offset(r.center.dx + tubeW / 2 + len, y), tick);
  }
  c.drawLine(Offset(r.center.dx - tubeW * 0.3, r.top + tubeW), Offset(r.center.dx - tubeW * 0.3, bulb.dy - bulbR), _stroke(Colors.white.withValues(alpha: 0.7), line * 0.6));
}

void _alcoholLamp(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  // 불꽃.
  final flame = Path()
    ..moveTo(w * 0.5, h * 0.02)
    ..quadraticBezierTo(w * 0.66, h * 0.22, w * 0.6, h * 0.34)
    ..quadraticBezierTo(w * 0.5, h * 0.42, w * 0.4, h * 0.34)
    ..quadraticBezierTo(w * 0.34, h * 0.22, w * 0.5, h * 0.02)
    ..close();
  c.drawPath(flame, _fill(const Color(0xFFFFB74D)));
  c.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h * 0.3), width: w * 0.1, height: h * 0.12), _fill(const Color(0xFF64B5F6)));
  // 심지 꽂이.
  c.drawRect(Rect.fromLTRB(w * 0.42, h * 0.38, w * 0.58, h * 0.48), _fill(const Color(0xFF9E9E9E)));
  // 유리 몸통.
  final body = Path()
    ..moveTo(w * 0.4, h * 0.48)
    ..lineTo(w * 0.6, h * 0.48)
    ..quadraticBezierTo(w * 0.98, h * 0.62, w * 0.94, h * 0.96)
    ..lineTo(w * 0.06, h * 0.96)
    ..quadraticBezierTo(w * 0.02, h * 0.62, w * 0.4, h * 0.48)
    ..close();
  c.drawPath(body, _fill(const Color(0xFFE3F2FD)));
  c.save();
  c.clipPath(body);
  c.drawRect(Rect.fromLTRB(0, h * 0.72, w, h), _fill(const Color(0xFFBBDEFB)));
  c.restore();
  c.drawPath(body, _stroke(_ink, math.max(1.5, w * 0.03)));
}

void _dropper(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final bulb = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.1, h * 0.02, w * 0.9, h * 0.34), Radius.circular(w * 0.4));
  c.drawRRect(bulb, _fill(const Color(0xFFFF8A65)));
  c.drawRRect(bulb, _stroke(_ink, math.max(1.2, w * 0.06)));
  final tube = Path()
    ..moveTo(w * 0.28, h * 0.34)
    ..lineTo(w * 0.72, h * 0.34)
    ..lineTo(w * 0.56, h * 0.96)
    ..lineTo(w * 0.44, h * 0.96)
    ..close();
  c.drawPath(tube, _fill(const Color(0xFFE1F5FE)));
  c.drawPath(tube, _stroke(_ink, math.max(1.2, w * 0.06)));
}

void _litmus(Canvas c, Size s, Color tone) {
  final r = RRect.fromRectAndRadius(Rect.fromLTWH(s.width * 0.12, s.height * 0.04, s.width * 0.76, s.height * 0.92), Radius.circular(s.width * 0.1));
  c.drawRRect(r, _fill(tone));
  final grain = _stroke(Colors.white.withValues(alpha: 0.35), math.max(1, s.width * 0.04));
  for (var i = 1; i < 6; i++) {
    final y = s.height * (0.04 + 0.92 * i / 6);
    c.drawLine(Offset(s.width * 0.2, y), Offset(s.width * 0.8, y + s.height * 0.02), grain);
  }
  c.drawRRect(r, _stroke(_ink.withValues(alpha: 0.7), math.max(1.2, s.width * 0.05)));
}

void _redCabbage(Canvas c, Size s) {
  final center = Offset(s.width / 2, s.height * 0.54);
  final rad = s.height * 0.44;
  const tones = [Color(0xFF4A148C), Color(0xFF6A1B9A), Color(0xFF8E24AA), Color(0xFFAB47BC)];
  for (var i = 0; i < tones.length; i++) {
    final k = 1 - i * 0.2;
    c.drawOval(Rect.fromCenter(center: center.translate(0, -rad * 0.06 * i), width: rad * 2.2 * k, height: rad * 2 * k), _fill(tones[i]));
  }
  final vein = _stroke(const Color(0xFFE1BEE7).withValues(alpha: 0.8), math.max(1, s.height * 0.025));
  for (var i = 0; i < 5; i++) {
    final a = math.pi * (0.15 + 0.175 * i);
    c.drawLine(center, center + Offset(-math.cos(a) * rad, -math.sin(a) * rad * 0.9), vein);
  }
  c.drawOval(Rect.fromCenter(center: center, width: rad * 2.2, height: rad * 2), _stroke(_ink.withValues(alpha: 0.6), math.max(1.2, s.height * 0.03)));
}

void _crystal(Canvas c, Size s) {
  void gem(Offset o, double r) {
    final p = Path()
      ..moveTo(o.dx, o.dy - r)
      ..lineTo(o.dx + r * 0.8, o.dy)
      ..lineTo(o.dx, o.dy + r)
      ..lineTo(o.dx - r * 0.8, o.dy)
      ..close();
    c.drawPath(p, _fill(const Color(0xFFE0F7FA).withValues(alpha: 0.95)));
    c.drawPath(Path()
      ..moveTo(o.dx, o.dy - r)
      ..lineTo(o.dx + r * 0.8, o.dy)
      ..lineTo(o.dx, o.dy + r)
      ..close(), _fill(const Color(0xFFB2EBF2)));
    c.drawLine(Offset(o.dx - r * 0.8, o.dy), Offset(o.dx + r * 0.8, o.dy), _stroke(const Color(0xFF80DEEA), math.max(1, r * 0.08)));
    c.drawPath(p, _stroke(const Color(0xFF00838F), math.max(1.2, r * 0.1)));
  }

  final h = s.height;
  gem(Offset(s.width * 0.5, h * 0.48), h * 0.42);
  gem(Offset(s.width * 0.2, h * 0.68), h * 0.26);
  gem(Offset(s.width * 0.82, h * 0.7), h * 0.22);
}

/// 행성 하나를 그린다([code]: mercury · venus · earth 없음 · mars · jupiter · saturn · uranus · neptune).
/// 게임 무대와 보기 단추에서도 쓴다. 글자 없이 색과 무늬로만 구별한다.
void paintElemSciPlanet(Canvas c, Offset o, double r, String code) {
  final rect = Rect.fromCircle(center: o, radius: r);
  Color base;
  Color dark;
  switch (code) {
    case 'mercury':
      base = const Color(0xFFBDBDBD);
      dark = const Color(0xFF757575);
    case 'venus':
      base = const Color(0xFFFFE082);
      dark = const Color(0xFFD7A64A);
    case 'mars':
      base = const Color(0xFFFF7043);
      dark = const Color(0xFFBF360C);
    case 'jupiter':
      base = const Color(0xFFFFCC80);
      dark = const Color(0xFFA1887F);
    case 'saturn':
      base = const Color(0xFFFFE0B2);
      dark = const Color(0xFFC8A165);
    case 'uranus':
      base = const Color(0xFF80DEEA);
      dark = const Color(0xFF26A69A);
    default:
      base = const Color(0xFF5C6BC0);
      dark = const Color(0xFF283593);
  }
  if (code == 'saturn') {
    // 뒤쪽 고리.
    c.drawArc(Rect.fromCenter(center: o, width: r * 4.4, height: r * 1.1), math.pi, math.pi, false, _stroke(const Color(0xFFD7CCC8), r * 0.28));
  }
  c.drawCircle(o, r, Paint()..shader = RadialGradient(center: const Alignment(-0.35, -0.35), colors: [Color.lerp(base, Colors.white, 0.35)!, base, dark]).createShader(rect));
  c.save();
  c.clipPath(Path()..addOval(rect));
  if (code == 'jupiter' || code == 'saturn') {
    final band = _fill(dark.withValues(alpha: 0.45));
    for (final k in [-0.45, -0.1, 0.3]) {
      c.drawRect(Rect.fromLTRB(o.dx - r, o.dy + r * k, o.dx + r, o.dy + r * (k + 0.14)), band);
    }
    if (code == 'jupiter') {
      c.drawOval(Rect.fromCenter(center: o.translate(r * 0.35, r * 0.42), width: r * 0.42, height: r * 0.24), _fill(const Color(0xFFD84315)));
    }
  } else if (code == 'mercury') {
    final crater = _fill(dark.withValues(alpha: 0.5));
    c.drawCircle(o.translate(-r * 0.3, -r * 0.2), r * 0.18, crater);
    c.drawCircle(o.translate(r * 0.35, r * 0.25), r * 0.13, crater);
    c.drawCircle(o.translate(-r * 0.1, r * 0.5), r * 0.1, crater);
  } else if (code == 'mars') {
    c.drawOval(Rect.fromCenter(center: o.translate(0, -r * 0.86), width: r * 0.8, height: r * 0.3), _fill(Colors.white.withValues(alpha: 0.85)));
  }
  c.restore();
  c.drawCircle(o, r, _stroke(_ink.withValues(alpha: 0.55), math.max(1, r * 0.06)));
  if (code == 'saturn') {
    // 앞쪽 고리.
    c.drawArc(Rect.fromCenter(center: o, width: r * 4.4, height: r * 1.1), 0, math.pi, false, _stroke(const Color(0xFFBCAAA4), r * 0.28));
  }
}

void _hygrometer(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final board = RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, h * 0.02, w * 0.92, h * 0.96), Radius.circular(w * 0.08));
  c.drawRRect(board, _fill(const Color(0xFFD7CCC8)));
  c.drawRRect(board, _stroke(_ink, math.max(1.5, w * 0.03)));
  paintElemSciThermometer(c, Rect.fromLTWH(w * 0.16, h * 0.08, w * 0.22, h * 0.7), level: 0.6);
  paintElemSciThermometer(c, Rect.fromLTWH(w * 0.6, h * 0.08, w * 0.22, h * 0.7), level: 0.45);
  // 젖은 헝겊과 물통(오른쪽 온도계).
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.6, h * 0.62, w * 0.22, h * 0.14), Radius.circular(w * 0.04)), _fill(const Color(0xFF90CAF9)));
  c.drawLine(Offset(w * 0.71, h * 0.76), Offset(w * 0.71, h * 0.86), _stroke(const Color(0xFF90CAF9), w * 0.04));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.56, h * 0.84, w * 0.3, h * 0.1), Radius.circular(w * 0.03)), _fill(const Color(0xFF4FC3F7)));
}

void _crosswalk(Canvas c, Size s) {
  final road = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.height * 0.08));
  c.drawRRect(road, _fill(const Color(0xFF616161)));
  final stripe = _fill(Colors.white.withValues(alpha: 0.95));
  const n = 6;
  final sw = s.width / (n * 2 - 1) * 0.92;
  for (var i = 0; i < n; i++) {
    final x = s.width * 0.04 + i * sw * 2;
    c.drawRect(Rect.fromLTWH(x, s.height * 0.12, sw, s.height * 0.76), stripe);
  }
}

void _thermos(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final cap = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.18, h * 0.02, w * 0.82, h * 0.2), Radius.circular(w * 0.12));
  final body = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.08, h * 0.18, w * 0.92, h * 0.98), Radius.circular(w * 0.2));
  c.drawRRect(body, Paint()..shader = const LinearGradient(colors: [Color(0xFF90A4AE), Color(0xFFECEFF1), Color(0xFF78909C)]).createShader(body.outerRect));
  c.drawRRect(cap, _fill(const Color(0xFF26A69A)));
  c.drawRect(Rect.fromLTRB(w * 0.08, h * 0.5, w * 0.92, h * 0.58), _fill(const Color(0xFF26A69A).withValues(alpha: 0.8)));
  c.drawRRect(body, _stroke(_ink, math.max(1.5, w * 0.05)));
  c.drawRRect(cap, _stroke(_ink, math.max(1.5, w * 0.05)));
}
