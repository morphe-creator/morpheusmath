/// 초6 과학 관찰 그림 소품(추가분). 이모지로 또렷하게 나타내기 어려운 사물을 `CustomPaint`로 그린다.
///
/// 문항 그림에서는 기존 소품과 똑같이 `@코드`로 적는다(예: `st('@convexlens', 0.5, 0.5, 0.2)`).
/// - 기본 소품 표([ElemSciProp.aspects])는 건드리지 않고, 초6 소품은 [kElemSciG6PropAspects]에 따로 둔다.
/// - [ElemSciProp.widthFor]·[ElemSciPropPainter]는 기본 표 → 초3 → 초4 → 초5 → 초6 순서로 코드를 찾는다.
/// - 소품에는 글자·숫자·화살표·+/- 기호·정답 표시를 넣지 않는다.
/// - 석회수·프리즘·볼록 렌즈는 "실험하기 전" 모습으로만 그린다(뿌연 석회수·무지개 띠·모인 빛 점 없음).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 초6 소품과 가로:세로 비율.
const kElemSciG6PropAspects = <String, double>{
  'globetilt': 0.9,
  'gnomon': 1.2,
  'gasjar': 0.7,
  'limewater': 0.55,
  'syringe': 2.2,
  'flask': 0.85,
  'roothair': 0.8,
  'stemcut': 1.0,
  'leafcut': 1.3,
  'stoma': 1.0,
  'convexlens': 0.45,
  'prism': 1.15,
  'battery': 0.45,
  'bulbholder': 0.75,
  'electromagnet': 1.7,
  'knifeswitch': 1.5,
};

/// 초6 소품 [code]를 그린다. 모르는 코드면 아무것도 그리지 않고 false.
bool paintElemSciG6Prop(Canvas canvas, Size size, String code) {
  if (size.isEmpty) return false;
  switch (code) {
    case 'globetilt':
      _globeTilt(canvas, size);
      return true;
    case 'gnomon':
      _gnomon(canvas, size);
      return true;
    case 'gasjar':
      _gasJar(canvas, size);
      return true;
    case 'limewater':
      _limewater(canvas, size);
      return true;
    case 'syringe':
      _syringe(canvas, size);
      return true;
    case 'flask':
      _flask(canvas, size);
      return true;
    case 'roothair':
      _rootHair(canvas, size);
      return true;
    case 'stemcut':
      _stemCut(canvas, size);
      return true;
    case 'leafcut':
      _leaf(canvas, size);
      return true;
    case 'stoma':
      _stoma(canvas, size);
      return true;
    case 'convexlens':
      _convexLens(canvas, size);
      return true;
    case 'prism':
      _prism(canvas, size);
      return true;
    case 'battery':
      _battery(canvas, size);
      return true;
    case 'bulbholder':
      _bulbHolder(canvas, size);
      return true;
    case 'electromagnet':
      _electromagnet(canvas, size);
      return true;
    case 'knifeswitch':
      _knifeSwitch(canvas, size);
      return true;
  }
  return false;
}

const _ink = Color(0xFF37474F);
const _glassTint = Color(0x5590CAF9);

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

double _line(Size s) => math.max(1.5, math.min(s.width, s.height) * 0.04);

/// 기울어진 자전축이 꽂힌 지구본(받침 포함). 낮·밤 경계는 그리지 않는다.
void _globeTilt(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final r = math.min(w, h) * 0.36;
  final o = Offset(w * 0.5, h * 0.42);
  // 받침
  c.drawLine(Offset(w * 0.5, o.dy + r), Offset(w * 0.5, h * 0.92), _stroke(_ink, _line(s)));
  c.drawOval(Rect.fromCenter(center: Offset(w * 0.5, h * 0.94), width: w * 0.6, height: h * 0.08), _fill(const Color(0xFF8D6E63)));
  // 지구
  c.drawCircle(o, r, Paint()..shader = const RadialGradient(colors: [Color(0xFF4FC3F7), Color(0xFF0277BD)]).createShader(Rect.fromCircle(center: o, radius: r)));
  final land = _fill(const Color(0xFF66BB6A));
  c.drawOval(Rect.fromCenter(center: o + Offset(-r * 0.3, -r * 0.2), width: r * 0.7, height: r * 0.5), land);
  c.drawOval(Rect.fromCenter(center: o + Offset(r * 0.35, r * 0.3), width: r * 0.5, height: r * 0.6), land);
  c.drawCircle(o, r, _stroke(_ink, _line(s)));
  // 자전축(약 23.5도 기울기)
  const tilt = 23.5 * math.pi / 180;
  final d = Offset(math.sin(tilt), -math.cos(tilt)) * (r * 1.25);
  c.drawLine(o - d, o + d, _stroke(const Color(0xFFB71C1C), _line(s) * 0.9));
}

/// 평평한 땅에 세운 막대(그림자는 그리지 않는다).
void _gnomon(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, h * 0.78, w * 0.92, h * 0.18), Radius.circular(h * 0.06)), _fill(const Color(0xFFD7CCC8)));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.04, h * 0.78, w * 0.92, h * 0.18), Radius.circular(h * 0.06)), _stroke(_ink, _line(s) * 0.7));
  c.drawLine(Offset(w * 0.5, h * 0.8), Offset(w * 0.5, h * 0.08), _stroke(const Color(0xFF6D4C41), w * 0.06));
  c.drawCircle(Offset(w * 0.5, h * 0.08), w * 0.04, _fill(const Color(0xFFFFB300)));
}

/// 유리 뚜껑을 얹은 집기병(빈 병).
void _gasJar(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final body = RRect.fromRectAndCorners(Rect.fromLTRB(w * 0.1, h * 0.12, w * 0.9, h * 0.96), bottomLeft: Radius.circular(w * 0.12), bottomRight: Radius.circular(w * 0.12));
  c.drawRRect(body, _fill(_glassTint));
  c.drawRRect(body, _stroke(_ink, _line(s)));
  c.drawLine(Offset(w * 0.24, h * 0.22), Offset(w * 0.24, h * 0.8), _stroke(Colors.white.withValues(alpha: 0.8), _line(s)));
  final lid = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.02, h * 0.03, w * 0.98, h * 0.11), Radius.circular(h * 0.03));
  c.drawRRect(lid, _fill(const Color(0x88B3E5FC)));
  c.drawRRect(lid, _stroke(_ink, _line(s) * 0.8));
}

/// 맑은 석회수가 든 시약병(아직 흐려지지 않은 모습).
void _limewater(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final cap = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.3, h * 0.02, w * 0.7, h * 0.16), Radius.circular(w * 0.06));
  final neck = Rect.fromLTRB(w * 0.36, h * 0.14, w * 0.64, h * 0.26);
  final body = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.08, h * 0.24, w * 0.92, h * 0.98), Radius.circular(w * 0.18));
  c.drawRRect(body, _fill(const Color(0x33B2EBF2)));
  c.drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(w * 0.08, h * 0.5, w * 0.92, h * 0.98), bottomLeft: Radius.circular(w * 0.18), bottomRight: Radius.circular(w * 0.18)), _fill(const Color(0x6680DEEA)));
  c.drawRRect(body, _stroke(_ink, _line(s)));
  c.drawRect(neck, _fill(const Color(0x33B2EBF2)));
  c.drawRect(neck, _stroke(_ink, _line(s) * 0.8));
  c.drawRRect(cap, _fill(const Color(0xFF795548)));
  c.drawRRect(cap, _stroke(_ink, _line(s) * 0.8));
}

/// 입구를 막은 플라스틱 주사기(바늘 없음).
void _syringe(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final barrel = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.12, h * 0.25, w * 0.7, h * 0.75), Radius.circular(h * 0.1));
  c.drawRRect(barrel, _fill(const Color(0x66E1F5FE)));
  for (var i = 1; i < 6; i++) {
    final x = w * (0.12 + 0.58 * i / 6);
    c.drawLine(Offset(x, h * 0.25), Offset(x, h * 0.38), _stroke(_ink.withValues(alpha: 0.6), _line(s) * 0.5));
  }
  c.drawRRect(barrel, _stroke(_ink, _line(s)));
  // 막힌 입구
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.02, h * 0.38, w * 0.13, h * 0.62), Radius.circular(h * 0.06)), _fill(const Color(0xFFEF5350)));
  // 피스톤
  c.drawRect(Rect.fromLTRB(w * 0.5, h * 0.3, w * 0.56, h * 0.7), _fill(const Color(0xFF546E7A)));
  c.drawLine(Offset(w * 0.56, h * 0.5), Offset(w * 0.9, h * 0.5), _stroke(_ink, h * 0.12));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.88, h * 0.12, w * 0.96, h * 0.88), Radius.circular(w * 0.02)), _fill(_ink));
  c.drawLine(Offset(w * 0.7, h * 0.12), Offset(w * 0.7, h * 0.88), _stroke(_ink, _line(s)));
}

/// 고무마개와 유리관이 달린 삼각 플라스크(기체 발생 장치).
void _flask(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final body = Path()
    ..moveTo(w * 0.38, h * 0.3)
    ..lineTo(w * 0.38, h * 0.48)
    ..lineTo(w * 0.06, h * 0.94)
    ..lineTo(w * 0.94, h * 0.94)
    ..lineTo(w * 0.62, h * 0.48)
    ..lineTo(w * 0.62, h * 0.3)
    ..close();
  c.drawPath(body, _fill(_glassTint));
  final liquid = Path()
    ..moveTo(w * 0.22, h * 0.72)
    ..lineTo(w * 0.06, h * 0.94)
    ..lineTo(w * 0.94, h * 0.94)
    ..lineTo(w * 0.78, h * 0.72)
    ..close();
  c.drawPath(liquid, _fill(const Color(0x8890CAF9)));
  c.drawPath(body, _stroke(_ink, _line(s)));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.34, h * 0.2, w * 0.66, h * 0.32), Radius.circular(w * 0.04)), _fill(const Color(0xFF8D6E63)));
  final tube = Path()
    ..moveTo(w * 0.5, h * 0.24)
    ..lineTo(w * 0.5, h * 0.06)
    ..lineTo(w * 0.92, h * 0.06);
  c.drawPath(tube, _stroke(const Color(0xFF90A4AE), _line(s) * 1.2));
}

/// 뿌리털이 보송한 어린 뿌리.
void _rootHair(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  c.drawRect(Rect.fromLTWH(0, h * 0.18, w, h * 0.82), _fill(const Color(0x338D6E63)));
  final stem = _stroke(const Color(0xFF43A047), w * 0.08);
  c.drawLine(Offset(w * 0.5, h * 0.02), Offset(w * 0.5, h * 0.2), stem);
  c.drawOval(Rect.fromCenter(center: Offset(w * 0.36, h * 0.06), width: w * 0.26, height: h * 0.07), _fill(const Color(0xFF66BB6A)));
  c.drawOval(Rect.fromCenter(center: Offset(w * 0.64, h * 0.06), width: w * 0.26, height: h * 0.07), _fill(const Color(0xFF66BB6A)));
  final root = _stroke(const Color(0xFFBCAAA4), w * 0.06);
  final hair = _stroke(const Color(0xFFD7CCC8), math.max(1.0, w * 0.012));
  void branch(Offset a, Offset b) {
    c.drawLine(a, b, root);
    for (var i = 1; i < 8; i++) {
      final p = Offset.lerp(a, b, i / 8)!;
      c.drawLine(p, p + Offset(-w * 0.07, h * 0.02), hair);
      c.drawLine(p, p + Offset(w * 0.07, h * 0.02), hair);
    }
  }

  branch(Offset(w * 0.5, h * 0.2), Offset(w * 0.5, h * 0.96));
  branch(Offset(w * 0.5, h * 0.4), Offset(w * 0.18, h * 0.8));
  branch(Offset(w * 0.5, h * 0.5), Offset(w * 0.82, h * 0.86));
}

/// 줄기 가로 단면: 둥근 단면 안에 관다발이 고리 모양(물들이기 전 연한 색).
void _stemCut(Canvas c, Size s) {
  final o = Offset(s.width / 2, s.height / 2);
  final r = math.min(s.width, s.height) * 0.46;
  c.drawCircle(o, r, _fill(const Color(0xFFC5E1A5)));
  c.drawCircle(o, r, _stroke(const Color(0xFF558B2F), _line(s)));
  c.drawCircle(o, r * 0.45, _fill(const Color(0xFFF1F8E9)));
  for (var i = 0; i < 10; i++) {
    final a = i / 10 * math.pi * 2;
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * 0.68, r * 0.1, _fill(const Color(0xFF9CCC65)));
    c.drawCircle(o + Offset(math.cos(a), math.sin(a)) * r * 0.68, r * 0.1, _stroke(const Color(0xFF558B2F), _line(s) * 0.5));
  }
}

/// 잎맥이 보이는 넓은 잎 한 장.
void _leaf(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final leaf = Path()
    ..moveTo(w * 0.06, h * 0.5)
    ..quadraticBezierTo(w * 0.45, h * -0.05, w * 0.94, h * 0.5)
    ..quadraticBezierTo(w * 0.45, h * 1.05, w * 0.06, h * 0.5)
    ..close();
  c.drawPath(leaf, Paint()..shader = const LinearGradient(colors: [Color(0xFF81C784), Color(0xFF388E3C)]).createShader(Offset.zero & s));
  c.drawPath(leaf, _stroke(const Color(0xFF1B5E20), _line(s)));
  final vein = _stroke(const Color(0xFFC8E6C9), _line(s) * 0.7);
  c.drawLine(Offset(w * 0.06, h * 0.5), Offset(w * 0.9, h * 0.5), vein);
  for (var i = 1; i < 5; i++) {
    final x = w * (0.12 + i * 0.15);
    c.drawLine(Offset(x, h * 0.5), Offset(x + w * 0.1, h * 0.26), vein);
    c.drawLine(Offset(x, h * 0.5), Offset(x + w * 0.1, h * 0.74), vein);
  }
}

/// 현미경으로 본 잎 표피와 기공(공변세포 한 쌍).
void _stoma(Canvas c, Size s) {
  final o = Offset(s.width / 2, s.height / 2);
  final r = math.min(s.width, s.height) * 0.47;
  c.drawCircle(o, r, _fill(const Color(0xFFF1F8E9)));
  final cell = _stroke(const Color(0xFFAED581), _line(s) * 0.6);
  for (var i = -2; i <= 2; i++) {
    c.drawLine(o + Offset(-r, i * r * 0.38), o + Offset(r, i * r * 0.38 + r * 0.1), cell);
  }
  final guard = _fill(const Color(0xFF7CB342));
  c.drawOval(Rect.fromCenter(center: o + Offset(-r * 0.14, 0), width: r * 0.32, height: r * 0.8), guard);
  c.drawOval(Rect.fromCenter(center: o + Offset(r * 0.14, 0), width: r * 0.32, height: r * 0.8), guard);
  c.drawOval(Rect.fromCenter(center: o, width: r * 0.08, height: r * 0.5), _fill(const Color(0xFF33691E)));
  c.drawCircle(o, r, _stroke(_ink, _line(s)));
}

/// 옆에서 본 볼록 렌즈(손잡이 없음, 모인 빛 없음).
void _convexLens(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final lens = Path()
    ..moveTo(w * 0.5, h * 0.02)
    ..quadraticBezierTo(w * 1.02, h * 0.5, w * 0.5, h * 0.98)
    ..quadraticBezierTo(w * -0.02, h * 0.5, w * 0.5, h * 0.02)
    ..close();
  c.drawPath(lens, _fill(const Color(0x8881D4FA)));
  c.drawPath(lens, _stroke(const Color(0xFF0277BD), _line(s)));
  c.drawLine(Offset(w * 0.38, h * 0.25), Offset(w * 0.36, h * 0.5), _stroke(Colors.white.withValues(alpha: 0.85), _line(s)));
}

/// 투명한 삼각 프리즘(무지개 띠 없음).
void _prism(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final front = Path()
    ..moveTo(w * 0.36, h * 0.06)
    ..lineTo(w * 0.04, h * 0.94)
    ..lineTo(w * 0.68, h * 0.94)
    ..close();
  final side = Path()
    ..moveTo(w * 0.36, h * 0.06)
    ..lineTo(w * 0.68, h * 0.94)
    ..lineTo(w * 0.96, h * 0.8)
    ..lineTo(w * 0.64, h * 0.02)
    ..close();
  c.drawPath(side, _fill(const Color(0x66B3E5FC)));
  c.drawPath(front, _fill(const Color(0x99E1F5FE)));
  c.drawPath(side, _stroke(_ink, _line(s)));
  c.drawPath(front, _stroke(_ink, _line(s)));
}

/// 원통형 건전지(기호·글자 없음).
void _battery(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.36, h * 0.02, w * 0.64, h * 0.1), Radius.circular(w * 0.05)), _fill(const Color(0xFF90A4AE)));
  final body = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.1, h * 0.08, w * 0.9, h * 0.98), Radius.circular(w * 0.14));
  c.drawRRect(body, _fill(const Color(0xFF263238)));
  c.drawRect(Rect.fromLTRB(w * 0.1, h * 0.08, w * 0.9, h * 0.34), _fill(const Color(0xFFFFB300)));
  c.drawRRect(body, _stroke(_ink, _line(s)));
}

/// 전구 끼우개에 끼운 꼬마전구(꺼진 모습).
void _bulbHolder(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final glass = Offset(w * 0.5, h * 0.3);
  final r = w * 0.32;
  c.drawCircle(glass, r, _fill(const Color(0x55FFF9C4)));
  c.drawCircle(glass, r, _stroke(_ink, _line(s)));
  final fil = Path()
    ..moveTo(w * 0.4, h * 0.46)
    ..lineTo(w * 0.42, h * 0.28)
    ..lineTo(w * 0.5, h * 0.34)
    ..lineTo(w * 0.58, h * 0.28)
    ..lineTo(w * 0.6, h * 0.46);
  c.drawPath(fil, _stroke(const Color(0xFF8D6E63), _line(s) * 0.6));
  c.drawRect(Rect.fromLTRB(w * 0.34, h * 0.52, w * 0.66, h * 0.66), _fill(const Color(0xFFB0BEC5)));
  final base = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.08, h * 0.64, w * 0.92, h * 0.86), Radius.circular(w * 0.06));
  c.drawRRect(base, _fill(const Color(0xFF1E88E5)));
  c.drawRRect(base, _stroke(_ink, _line(s)));
  c.drawLine(Offset(w * 0.2, h * 0.86), Offset(w * 0.12, h * 0.98), _stroke(const Color(0xFFE53935), _line(s)));
  c.drawLine(Offset(w * 0.8, h * 0.86), Offset(w * 0.88, h * 0.98), _stroke(const Color(0xFF1565C0), _line(s)));
}

/// 에나멜선을 감은 쇠못(전자석). 극 표시 없음.
void _electromagnet(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.04, h * 0.4, w * 0.86, h * 0.6), Radius.circular(h * 0.05)), _fill(const Color(0xFF9E9E9E)));
  final tip = Path()
    ..moveTo(w * 0.86, h * 0.4)
    ..lineTo(w * 0.98, h * 0.5)
    ..lineTo(w * 0.86, h * 0.6)
    ..close();
  c.drawPath(tip, _fill(const Color(0xFF9E9E9E)));
  c.drawRect(Rect.fromLTRB(w * 0.02, h * 0.3, w * 0.07, h * 0.7), _fill(const Color(0xFF757575)));
  final coil = _stroke(const Color(0xFFD84315), w * 0.025);
  for (var i = 0; i < 12; i++) {
    final x = w * (0.16 + i * 0.055);
    c.drawLine(Offset(x, h * 0.32), Offset(x + w * 0.03, h * 0.68), coil);
  }
  c.drawLine(Offset(w * 0.16, h * 0.68), Offset(w * 0.1, h * 0.96), coil);
  c.drawLine(Offset(w * 0.8, h * 0.68), Offset(w * 0.86, h * 0.96), coil);
}

/// 받침 위 칼날 스위치(열린 상태).
void _knifeSwitch(Canvas c, Size s) {
  final w = s.width;
  final h = s.height;
  final base = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.04, h * 0.62, w * 0.96, h * 0.94), Radius.circular(h * 0.08));
  c.drawRRect(base, _fill(const Color(0xFFBCAAA4)));
  c.drawRRect(base, _stroke(_ink, _line(s)));
  final metal = _fill(const Color(0xFF90A4AE));
  c.drawRect(Rect.fromLTRB(w * 0.14, h * 0.48, w * 0.24, h * 0.64), metal);
  c.drawRect(Rect.fromLTRB(w * 0.74, h * 0.48, w * 0.84, h * 0.64), metal);
  c.drawLine(Offset(w * 0.19, h * 0.52), Offset(w * 0.66, h * 0.12), _stroke(const Color(0xFF78909C), h * 0.08));
  c.drawCircle(Offset(w * 0.68, h * 0.1), h * 0.08, _fill(const Color(0xFF212121)));
}
