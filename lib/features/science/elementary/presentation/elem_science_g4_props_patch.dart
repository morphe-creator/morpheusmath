/// 초4 과학 관찰 그림 소품(추가분). 이모지로 또렷하게 나타내기 어려운 사물을 `CustomPaint`로 그린다.
///
/// 문항 그림에서는 기존 소품과 똑같이 `@코드`로 적는다(예: `st('@barmagnet', 0.5, 0.5, 0.2)`).
/// - 기본 소품 표([ElemSciProp.aspects])는 건드리지 않고, 초4 소품은 [kElemSciG4PropAspects]에 따로 둔다.
/// - [ElemSciProp.widthFor]·[ElemSciPropPainter]는 기본 표 → 초3 → 초4 순서로 코드를 찾는다.
/// - 소품에는 글자·숫자·화살표·정답 표시를 넣지 않는다. 자석의 극은 색(N 빨강 · S 파랑)으로만 나타낸다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// 초4 소품과 가로:세로 비율.
const kElemSciG4PropAspects = <String, double>{
  'barmagnet': 3.0,
  'roundmagnet': 1.0,
  'ringmagnet': 1.5,
  'strata': 1.5,
  'fossil': 1.2,
  'basalt': 1.3,
  'granite': 1.3,
  'mold': 1.6,
  'paramecium': 1.8,
  'spirogyra': 2.2,
  'amoeba': 1.2,
  'euglena': 1.8,
  'dipper': 1.6,
  'cassiopeia': 1.8,
};

/// 초4 소품 [code]를 그린다. 모르는 코드면 아무것도 그리지 않고 false.
bool paintElemSciG4Prop(Canvas canvas, Size size, String code) {
  if (size.isEmpty) return false;
  switch (code) {
    case 'barmagnet':
      _barMagnet(canvas, size);
      return true;
    case 'roundmagnet':
      _roundMagnet(canvas, size);
      return true;
    case 'ringmagnet':
      _ringMagnet(canvas, size);
      return true;
    case 'strata':
      _strata(canvas, size);
      return true;
    case 'fossil':
      _fossil(canvas, size);
      return true;
    case 'basalt':
      _basalt(canvas, size);
      return true;
    case 'granite':
      _granite(canvas, size);
      return true;
    case 'mold':
      _mold(canvas, size);
      return true;
    case 'paramecium':
      _paramecium(canvas, size);
      return true;
    case 'spirogyra':
      _spirogyra(canvas, size);
      return true;
    case 'amoeba':
      _amoeba(canvas, size);
      return true;
    case 'euglena':
      _euglena(canvas, size);
      return true;
    case 'dipper':
      _stars(canvas, size, const [
        Offset(0.06, 0.42), Offset(0.22, 0.36), Offset(0.38, 0.42), Offset(0.52, 0.56),
        Offset(0.56, 0.86), Offset(0.88, 0.86), Offset(0.92, 0.56),
      ], closeFrom: 3);
      return true;
    case 'cassiopeia':
      _stars(canvas, size, const [
        Offset(0.05, 0.22), Offset(0.27, 0.78), Offset(0.5, 0.4), Offset(0.73, 0.82), Offset(0.95, 0.2),
      ]);
      return true;
  }
  return false;
}

const kElemSciNorthRed = Color(0xFFE53935);
const kElemSciSouthBlue = Color(0xFF1E88E5);

Paint _fill(Color c) => Paint()..color = c;

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

/// 막대자석: 왼쪽 빨강 · 오른쪽 파랑, 윗면 반사광. 게임 무대에서도 쓴다.
void paintElemSciBarMagnet(Canvas c, Rect r, {Color north = kElemSciNorthRed, Color south = kElemSciSouthBlue}) {
  final rad = Radius.circular(r.height * 0.18);
  final body = RRect.fromRectAndRadius(r, rad);
  c.save();
  c.clipRRect(body);
  c.drawRect(Rect.fromLTRB(r.left, r.top, r.center.dx, r.bottom), _fill(north));
  c.drawRect(Rect.fromLTRB(r.center.dx, r.top, r.right, r.bottom), _fill(south));
  c.drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + r.height * 0.22), _fill(Colors.white.withValues(alpha: 0.3)));
  c.restore();
  c.drawRRect(body, _stroke(const Color(0xFF37474F), math.max(1.5, r.height * 0.06)));
  c.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), _stroke(const Color(0x8037474F), math.max(1, r.height * 0.04)));
}

void _barMagnet(Canvas c, Size s) => paintElemSciBarMagnet(c, Rect.fromLTWH(s.width * 0.03, s.height * 0.2, s.width * 0.94, s.height * 0.6));

void _roundMagnet(Canvas c, Size s) {
  final r = Rect.fromLTWH(s.width * 0.06, s.height * 0.06, s.width * 0.88, s.height * 0.88);
  c.drawArc(r, math.pi, math.pi, true, _fill(kElemSciNorthRed));
  c.drawArc(r, 0, math.pi, true, _fill(kElemSciSouthBlue));
  c.drawOval(r.deflate(r.width * 0.32), _fill(Colors.white.withValues(alpha: 0.25)));
  c.drawOval(r, _stroke(const Color(0xFF37474F), math.max(1.5, s.width * 0.05)));
}

void _ringMagnet(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final top = Rect.fromLTWH(w * 0.04, h * 0.12, w * 0.92, h * 0.56);
  final bottom = top.translate(0, h * 0.22);
  // 옆면.
  final side = Path()
    ..moveTo(top.left, top.center.dy)
    ..lineTo(bottom.left, bottom.center.dy)
    ..arcTo(bottom, math.pi, -math.pi, false)
    ..lineTo(top.right, top.center.dy)
    ..close();
  c.drawPath(side, _fill(const Color(0xFF546E7A)));
  c.drawOval(top, _fill(const Color(0xFF78909C)));
  c.drawArc(top, math.pi, math.pi, false, _stroke(kElemSciNorthRed, math.max(2, h * 0.07)));
  final hole = top.deflate(math.min(top.width, top.height) * 0.28);
  c.drawOval(hole, _fill(const Color(0xFF263238)));
  c.drawOval(top, _stroke(const Color(0xFF37474F), math.max(1.2, h * 0.04)));
}

void _strata(Canvas c, Size s) {
  final w = s.width, h = s.height;
  const colors = [Color(0xFFBCAAA4), Color(0xFFFFCC80), Color(0xFF8D6E63), Color(0xFFE0E0E0), Color(0xFFA1887F), Color(0xFF6D4C41)];
  final cliff = Path()
    ..moveTo(0, h)
    ..lineTo(0, h * 0.12)
    ..quadraticBezierTo(w * 0.3, 0, w * 0.6, h * 0.08)
    ..lineTo(w, h * 0.2)
    ..lineTo(w, h)
    ..close();
  c.save();
  c.clipPath(cliff);
  for (var i = 0; i < colors.length; i++) {
    final y0 = h * (i / colors.length);
    final band = Path()..moveTo(0, y0);
    for (var x = 0.0; x <= w; x += w / 12) {
      band.lineTo(x, y0 + math.sin(x / w * math.pi * 2 + i) * h * 0.02);
    }
    band
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(band, _fill(colors[i]));
  }
  // 자갈 알갱이.
  final pebble = _fill(const Color(0xFF795548));
  for (var i = 0; i < 9; i++) {
    c.drawCircle(Offset(w * (0.08 + i * 0.1), h * 0.9), h * 0.025, pebble);
  }
  c.restore();
  c.drawPath(cliff, _stroke(const Color(0xFF4E342E), math.max(1.5, h * 0.02)));
}

void _rock(Canvas c, Size s, Color fill, Color edge) {
  final w = s.width, h = s.height;
  final p = Path()
    ..moveTo(w * 0.1, h * 0.55)
    ..lineTo(w * 0.22, h * 0.18)
    ..lineTo(w * 0.55, h * 0.08)
    ..lineTo(w * 0.86, h * 0.22)
    ..lineTo(w * 0.95, h * 0.62)
    ..lineTo(w * 0.72, h * 0.92)
    ..lineTo(w * 0.3, h * 0.9)
    ..close();
  c.drawPath(p, _fill(fill));
  c.drawPath(p, _stroke(edge, math.max(1.5, h * 0.04)));
}

void _fossil(Canvas c, Size s) {
  _rock(c, s, const Color(0xFFD7CCC8), const Color(0xFF8D6E63));
  final center = Offset(s.width * 0.52, s.height * 0.5);
  final spiral = Path()..moveTo(center.dx, center.dy);
  for (var t = 0.0; t < math.pi * 5; t += 0.2) {
    final r = s.height * 0.035 * t;
    spiral.lineTo(center.dx + math.cos(t) * r, center.dy + math.sin(t) * r);
  }
  c.drawPath(spiral, _stroke(const Color(0xFF6D4C41), math.max(1.5, s.height * 0.035)));
  // 껍데기 마디선.
  final rib = _stroke(const Color(0xFF8D6E63), math.max(1, s.height * 0.015));
  for (var t = 1.5; t < math.pi * 5; t += 0.7) {
    final r = s.height * 0.035 * t;
    c.drawLine(center + Offset(math.cos(t), math.sin(t)) * (r * 0.75), center + Offset(math.cos(t), math.sin(t)) * r, rib);
  }
}

void _basalt(Canvas c, Size s) {
  _rock(c, s, const Color(0xFF424242), const Color(0xFF212121));
  final hole = _fill(const Color(0xFF212121));
  final rim = _stroke(const Color(0xFF616161), math.max(0.8, s.height * 0.012));
  const spots = [(0.3, 0.35, 0.05), (0.5, 0.28, 0.035), (0.68, 0.4, 0.055), (0.42, 0.6, 0.06), (0.65, 0.68, 0.04), (0.25, 0.62, 0.035), (0.8, 0.55, 0.03)];
  for (final (x, y, r) in spots) {
    c.drawCircle(Offset(s.width * x, s.height * y), s.height * r, hole);
    c.drawCircle(Offset(s.width * x, s.height * y), s.height * r, rim);
  }
}

void _granite(Canvas c, Size s) {
  _rock(c, s, const Color(0xFFE0E0E0), const Color(0xFF9E9E9E));
  final rnd = math.Random(7);
  const colors = [Color(0xFF212121), Color(0xFFF8BBD0), Color(0xFFFFFFFF), Color(0xFF757575)];
  for (var i = 0; i < 46; i++) {
    final x = s.width * (0.2 + rnd.nextDouble() * 0.62);
    final y = s.height * (0.2 + rnd.nextDouble() * 0.62);
    c.drawCircle(Offset(x, y), s.height * (0.018 + rnd.nextDouble() * 0.02), _fill(colors[i % colors.length]));
  }
}

void _mold(Canvas c, Size s) {
  final w = s.width, h = s.height;
  const blobs = [(0.25, 0.55, 0.3), (0.5, 0.42, 0.36), (0.75, 0.58, 0.28)];
  for (final (x, y, r) in blobs) {
    c.drawCircle(Offset(w * x, h * y), h * r, _fill(const Color(0xFF80CBC4)));
  }
  final rnd = math.Random(3);
  for (var i = 0; i < 40; i++) {
    final a = rnd.nextDouble() * math.pi * 2;
    final (bx, by, br) = blobs[i % 3];
    final d = rnd.nextDouble() * br * h;
    final p = Offset(w * bx + math.cos(a) * d, h * by + math.sin(a) * d);
    c.drawCircle(p, h * 0.03, _fill(i.isEven ? const Color(0xFF00695C) : const Color(0xFFE0F2F1)));
  }
}

void _paramecium(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final body = Path()
    ..moveTo(w * 0.08, h * 0.5)
    ..cubicTo(w * 0.1, h * 0.12, w * 0.6, h * 0.1, w * 0.92, h * 0.42)
    ..cubicTo(w * 0.95, h * 0.7, w * 0.55, h * 0.62, w * 0.5, h * 0.78)
    ..cubicTo(w * 0.4, h * 0.92, w * 0.06, h * 0.82, w * 0.08, h * 0.5)
    ..close();
  // 섬모.
  final cilia = _stroke(const Color(0xFF7CB342), math.max(1, h * 0.02));
  final metric = body.computeMetrics().first;
  for (var d = 0.0; d < metric.length; d += metric.length / 46) {
    final t = metric.getTangentForOffset(d)!;
    final n = Offset(-t.vector.dy, t.vector.dx);
    c.drawLine(t.position, t.position - n * h * 0.07, cilia);
  }
  c.drawPath(body, _fill(const Color(0xFFDCEDC8)));
  c.drawPath(body, _stroke(const Color(0xFF558B2F), math.max(1.5, h * 0.035)));
  c.drawOval(Rect.fromCenter(center: Offset(w * 0.45, h * 0.45), width: w * 0.16, height: h * 0.2), _fill(const Color(0xFF9575CD)));
  c.drawCircle(Offset(w * 0.68, h * 0.42), h * 0.06, _fill(const Color(0xFFAED581)));
  c.drawCircle(Offset(w * 0.25, h * 0.55), h * 0.05, _fill(const Color(0xFFAED581)));
}

void _spirogyra(Canvas c, Size s) {
  final w = s.width, h = s.height;
  for (var k = 0; k < 2; k++) {
    final y = h * (0.32 + k * 0.38);
    final tube = Rect.fromLTWH(w * 0.03, y - h * 0.12, w * 0.94, h * 0.24);
    c.drawRRect(RRect.fromRectAndRadius(tube, Radius.circular(h * 0.12)), _fill(const Color(0xFFE8F5E9)));
    final spiral = Path()..moveTo(tube.left + 4, y);
    for (var x = 0.0; x <= tube.width - 8; x += 2) {
      spiral.lineTo(tube.left + 4 + x, y + math.sin(x / tube.width * math.pi * 10 + k) * h * 0.08);
    }
    c.drawPath(spiral, _stroke(const Color(0xFF43A047), math.max(1.5, h * 0.05)));
    c.drawRRect(RRect.fromRectAndRadius(tube, Radius.circular(h * 0.12)), _stroke(const Color(0xFF2E7D32), math.max(1, h * 0.025)));
    for (var i = 1; i < 4; i++) {
      final x = tube.left + tube.width * i / 4;
      c.drawLine(Offset(x, tube.top), Offset(x, tube.bottom), _stroke(const Color(0xFF81C784), math.max(1, h * 0.02)));
    }
  }
}

void _amoeba(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final p = Path()
    ..moveTo(w * 0.5, h * 0.1)
    ..cubicTo(w * 0.7, h * 0.05, w * 0.72, h * 0.3, w * 0.95, h * 0.32)
    ..cubicTo(w * 0.98, h * 0.5, w * 0.72, h * 0.5, w * 0.78, h * 0.75)
    ..cubicTo(w * 0.82, h * 0.98, w * 0.45, h * 0.9, w * 0.38, h * 0.82)
    ..cubicTo(w * 0.2, h * 0.92, w * 0.02, h * 0.75, w * 0.12, h * 0.55)
    ..cubicTo(w * 0.0, h * 0.35, w * 0.3, h * 0.38, w * 0.5, h * 0.1)
    ..close();
  c.drawPath(p, _fill(const Color(0xFFE1F5FE)));
  c.drawPath(p, _stroke(const Color(0xFF0288D1), math.max(1.5, h * 0.035)));
  c.drawCircle(Offset(w * 0.5, h * 0.52), h * 0.1, _fill(const Color(0xFF7986CB)));
  c.drawCircle(Offset(w * 0.68, h * 0.62), h * 0.05, _fill(const Color(0xFFB3E5FC)));
}

void _euglena(Canvas c, Size s) {
  final w = s.width, h = s.height;
  final body = Path()
    ..moveTo(w * 0.28, h * 0.5)
    ..cubicTo(w * 0.36, h * 0.18, w * 0.8, h * 0.22, w * 0.96, h * 0.5)
    ..cubicTo(w * 0.8, h * 0.78, w * 0.36, h * 0.82, w * 0.28, h * 0.5)
    ..close();
  final flag = Path()..moveTo(w * 0.28, h * 0.5);
  for (var x = 0.0; x <= w * 0.26; x += 2) {
    flag.lineTo(w * 0.28 - x, h * 0.5 + math.sin(x / (w * 0.26) * math.pi * 3) * h * 0.12);
  }
  c.drawPath(flag, _stroke(const Color(0xFF558B2F), math.max(1.2, h * 0.03)));
  c.drawPath(body, _fill(const Color(0xFFC5E1A5)));
  c.drawPath(body, _stroke(const Color(0xFF33691E), math.max(1.5, h * 0.035)));
  for (var i = 0; i < 5; i++) {
    c.drawCircle(Offset(w * (0.5 + i * 0.08), h * (0.45 + (i.isEven ? 0.08 : -0.02))), h * 0.05, _fill(const Color(0xFF7CB342)));
  }
  c.drawCircle(Offset(w * 0.36, h * 0.46), h * 0.045, _fill(const Color(0xFFE53935)));
}

void _stars(Canvas c, Size s, List<Offset> pts, {int? closeFrom}) {
  final at = [for (final p in pts) Offset(p.dx * s.width, p.dy * s.height)];
  final line = _stroke(const Color(0xB3FFF59D), math.max(1, s.height * 0.025));
  for (var i = 0; i < at.length - 1; i++) {
    c.drawLine(at[i], at[i + 1], line);
  }
  if (closeFrom != null) c.drawLine(at.last, at[closeFrom], line);
  final glow = _fill(const Color(0x55FFF59D));
  final star = _fill(const Color(0xFFFFF176));
  final r = math.max(2.0, s.height * 0.06);
  for (final p in at) {
    c.drawCircle(p, r * 1.8, glow);
    final path = Path();
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4 - math.pi / 2;
      final rr = k.isEven ? r * 1.4 : r * 0.5;
      final q = p + Offset(math.cos(a), math.sin(a)) * rr;
      if (k == 0) {
        path.moveTo(q.dx, q.dy);
      } else {
        path.lineTo(q.dx, q.dy);
      }
    }
    path.close();
    c.drawPath(path, star);
  }
}
