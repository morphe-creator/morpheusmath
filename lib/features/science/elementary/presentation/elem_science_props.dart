/// 초등 과학 관찰 그림 소품. 이모지로는 또렷하게 나타내기 어려운 사물을
/// `CustomPaint`로 그린다. 문항 그림에서는 스티커 이름을 `@코드`로 적는다
/// (예: `st('@glass', 0.5, 0.6, 0.24)`).
///
/// 소품에는 글자·화살표·정답 표시를 넣지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g3_props_patch.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g4_props_patch.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g5_props_patch.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_g6_props_patch.dart';

class ElemSciProp extends StatelessWidget {
  const ElemSciProp(this.code, {super.key});

  /// `@` 없는 소품 이름.
  final String code;

  /// 그릴 수 있는 소품과 가로:세로 비율.
  static const aspects = <String, double>{
    'glass': 0.8,
    'wood': 1.25,
    'board': 1.9,
    'towel': 1.4,
    'ironball': 1.0,
    'nail': 1.0,
    'xylo': 1.9,
    'band': 2.1,
    'waves': 0.8,
    'cotton': 0.7,
    'skies': 3.2,
  };

  /// 스티커 이름이 소품(`@코드`)인지.
  static bool isProp(String sticker) => sticker.startsWith('@');

  static String codeOf(String sticker) => sticker.substring(1);

  /// 높이 [height]일 때 소품 너비.
  static double widthFor(String sticker, double height) => height * aspectOf(codeOf(sticker));

  /// 기본 소품 → 초3([kElemSciG3PropAspects]) → 초4([kElemSciG4PropAspects]) → 초5([kElemSciG5PropAspects]) → 초6([kElemSciG6PropAspects]) 순서로 찾은 가로:세로 비율.
  static double aspectOf(String code) => aspects[code] ?? kElemSciG3PropAspects[code] ?? kElemSciG4PropAspects[code] ?? kElemSciG5PropAspects[code] ??
      kElemSciG6PropAspects[code] ?? 1.0;

  /// 기본·초3·초4·초5·초6 소품 가운데 그릴 수 있는지.
  static bool canDraw(String code) =>
      aspects.containsKey(code) || kElemSciG3PropAspects.containsKey(code) ||
      kElemSciG4PropAspects.containsKey(code) ||
      kElemSciG5PropAspects.containsKey(code) ||
      kElemSciG6PropAspects.containsKey(code);

  @override
  Widget build(BuildContext context) => CustomPaint(painter: ElemSciPropPainter(code));
}

class ElemSciPropPainter extends CustomPainter {
  ElemSciPropPainter(this.code);

  final String code;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (code) {
      case 'glass':
        _glass(canvas, size);
      case 'wood':
        _wood(canvas, size);
      case 'board':
        _board(canvas, size);
      case 'towel':
        _towel(canvas, size);
      case 'ironball':
        _ironBall(canvas, size);
      case 'nail':
        _nail(canvas, size);
      case 'xylo':
        _xylophone(canvas, size);
      case 'band':
        _rubberBand(canvas, size);
      case 'waves':
        _waves(canvas, size);
      case 'cotton':
        _cottonCandy(canvas, size);
      case 'skies':
        _skies(canvas, size);
      default:
        if (!paintElemSciG3Prop(canvas, size, code) &&
            !paintElemSciG4Prop(canvas, size, code) &&
            !paintElemSciG5Prop(canvas, size, code)) {
          paintElemSciG6Prop(canvas, size, code);
        }
    }
  }

  static Paint _fill(Color c) => Paint()..color = c;

  static Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// 투명한 유리컵: 속이 비치는 연한 몸통 + 테두리 + 반사광.
  void _glass(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final cup = Path()
      ..moveTo(w * 0.08, h * 0.06)
      ..lineTo(w * 0.92, h * 0.06)
      ..lineTo(w * 0.8, h * 0.95)
      ..quadraticBezierTo(w * 0.5, h * 1.0, w * 0.2, h * 0.95)
      ..close();
    c.drawPath(cup, _fill(const Color(0xFFE1F5FE).withValues(alpha: 0.45)));
    c.drawPath(cup, _stroke(const Color(0xFF4FC3F7), math.max(2, w * 0.05)));
    c.drawOval(Rect.fromLTRB(w * 0.08, h * 0.01, w * 0.92, h * 0.11), _stroke(const Color(0xFF81D4FA), math.max(1.5, w * 0.035)));
    c.drawLine(Offset(w * 0.24, h * 0.18), Offset(w * 0.3, h * 0.78), _stroke(Colors.white.withValues(alpha: 0.9), math.max(2, w * 0.06)));
    c.drawLine(Offset(w * 0.38, h * 0.2), Offset(w * 0.4, h * 0.4), _stroke(Colors.white.withValues(alpha: 0.7), math.max(1.5, w * 0.035)));
  }

  /// 나무 블록(나무토막): 윗면이 보이는 입체 + 나뭇결.
  void _wood(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final front = Rect.fromLTRB(w * 0.04, h * 0.3, w * 0.8, h * 0.96);
    final top = Path()
      ..moveTo(front.left, front.top)
      ..lineTo(w * 0.22, h * 0.06)
      ..lineTo(w * 0.98, h * 0.06)
      ..lineTo(front.right, front.top)
      ..close();
    final side = Path()
      ..moveTo(front.right, front.top)
      ..lineTo(w * 0.98, h * 0.06)
      ..lineTo(w * 0.98, h * 0.72)
      ..lineTo(front.right, front.bottom)
      ..close();
    c.drawRect(front, _fill(const Color(0xFFD7A86E)));
    c.drawPath(top, _fill(const Color(0xFFE8C496)));
    c.drawPath(side, _fill(const Color(0xFFB9854F)));
    final grain = _stroke(const Color(0xFF9C6B3C).withValues(alpha: 0.7), math.max(1.2, h * 0.025));
    for (var i = 1; i <= 3; i++) {
      final y = front.top + front.height * i / 4;
      c.drawPath(
        Path()
          ..moveTo(front.left + w * 0.04, y)
          ..quadraticBezierTo(front.center.dx, y - h * 0.06, front.right - w * 0.04, y + h * 0.02),
        grain,
      );
    }
    c.drawRect(front, _stroke(const Color(0xFF8D5A2B), math.max(1.2, h * 0.02)));
  }

  /// 나무 도마: 손잡이 구멍이 있는 둥근 판 + 나뭇결.
  void _board(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final body = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.02, h * 0.12, w * 0.98, h * 0.92), Radius.circular(h * 0.22));
    c.drawRRect(body.shift(Offset(0, h * 0.06)), _fill(const Color(0xFF8D5A2B)));
    c.drawRRect(body, _fill(const Color(0xFFDDB07A)));
    final grain = _stroke(const Color(0xFFB07B45).withValues(alpha: 0.8), math.max(1.2, h * 0.03));
    for (var i = 1; i <= 3; i++) {
      final y = h * (0.12 + 0.8 * i / 4);
      c.drawPath(
        Path()
          ..moveTo(w * 0.1, y)
          ..cubicTo(w * 0.3, y - h * 0.06, w * 0.5, y + h * 0.06, w * 0.76, y),
        grain,
      );
    }
    c.drawCircle(Offset(w * 0.88, h * 0.5), h * 0.08, _fill(const Color(0xFF6D4C41)));
  }

  /// 접힌 천 수건 두 장.
  void _towel(Canvas c, Size s) {
    final w = s.width, h = s.height;
    void layer(Rect r, Color base, Color stripe) {
      final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height * 0.3));
      c.drawRRect(rr, _fill(base));
      final p = _stroke(stripe, math.max(1.5, r.height * 0.1));
      c.drawLine(Offset(r.left + r.width * 0.06, r.top + r.height * 0.3), Offset(r.right - r.width * 0.06, r.top + r.height * 0.3), p);
      c.drawLine(Offset(r.left + r.width * 0.06, r.top + r.height * 0.7), Offset(r.right - r.width * 0.06, r.top + r.height * 0.7), p);
    }

    layer(Rect.fromLTRB(w * 0.04, h * 0.5, w * 0.96, h * 0.96), const Color(0xFF4DB6AC), const Color(0xFFB2DFDB));
    layer(Rect.fromLTRB(w * 0.1, h * 0.06, w * 0.9, h * 0.52), const Color(0xFFFFB74D), const Color(0xFFFFE0B2));
  }

  /// 무거운 쇠공: 회색 금속 구 + 반사광.
  void _ironBall(Canvas c, Size s) {
    final r = math.min(s.width, s.height) * 0.46;
    final o = Offset(s.width / 2, s.height / 2);
    c.drawCircle(
      o,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.0,
          colors: const [Color(0xFFECEFF1), Color(0xFF90A4AE), Color(0xFF455A64)],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: o, radius: r)),
    );
    c.drawCircle(o, r, _stroke(const Color(0xFF37474F), math.max(1.2, r * 0.06)));
  }

  /// 쇠못: 납작한 머리 + 긴 몸통 + 뾰족한 끝(비스듬히).
  void _nail(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.save();
    c.translate(w / 2, h / 2);
    c.rotate(-math.pi / 4);
    final len = math.min(w, h) * 1.15;
    final th = len * 0.09;
    final metal = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFCFD8DC), Color(0xFF78909C)],
      ).createShader(Rect.fromLTWH(-len / 2, -th, len, th * 2));
    final shaft = Path()
      ..moveTo(-len * 0.4, -th / 2)
      ..lineTo(len * 0.32, -th / 2)
      ..lineTo(len * 0.48, 0)
      ..lineTo(len * 0.32, th / 2)
      ..lineTo(-len * 0.4, th / 2)
      ..close();
    c.drawPath(shaft, metal);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(-len * 0.44, 0), width: th * 0.9, height: th * 3), Radius.circular(th * 0.3)),
      _fill(const Color(0xFF90A4AE)),
    );
    c.drawPath(shaft, _stroke(const Color(0xFF546E7A), math.max(1, th * 0.12)));
    c.restore();
  }

  /// 실로폰: 틀 위에 길이가 다른 막대 6개 + 채 두 개.
  void _xylophone(Canvas c, Size s) {
    final w = s.width, h = s.height;
    const colors = [
      Color(0xFFE53935),
      Color(0xFFFB8C00),
      Color(0xFFFDD835),
      Color(0xFF43A047),
      Color(0xFF1E88E5),
      Color(0xFF8E24AA),
    ];
    final rail = _stroke(const Color(0xFF6D4C41), math.max(2, h * 0.05));
    c.drawLine(Offset(w * 0.06, h * 0.22), Offset(w * 0.94, h * 0.36), rail);
    c.drawLine(Offset(w * 0.06, h * 0.86), Offset(w * 0.94, h * 0.7), rail);
    final barW = w * 0.12;
    for (var i = 0; i < colors.length; i++) {
      final x = w * 0.1 + i * w * 0.137;
      final t = i / (colors.length - 1);
      final top = h * (0.12 + 0.18 * t);
      final bottom = h * (0.96 - 0.18 * t);
      final r = RRect.fromRectAndRadius(Rect.fromLTRB(x, top, x + barW, bottom), Radius.circular(barW * 0.25));
      c.drawRRect(r, _fill(colors[i]));
      c.drawRRect(r, _stroke(Colors.black.withValues(alpha: 0.18), math.max(1, w * 0.006)));
      final dot = _fill(const Color(0xFFECEFF1));
      c.drawCircle(Offset(x + barW / 2, top + h * 0.08), barW * 0.12, dot);
      c.drawCircle(Offset(x + barW / 2, bottom - h * 0.08), barW * 0.12, dot);
    }
  }

  /// 판에 박힌 못 두 개 사이에 걸린 고무줄.
  void _rubberBand(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final board = RRect.fromRectAndRadius(Rect.fromLTRB(w * 0.02, h * 0.3, w * 0.98, h * 0.94), Radius.circular(h * 0.12));
    c.drawRRect(board, _fill(const Color(0xFFD7A86E)));
    c.drawRRect(board, _stroke(const Color(0xFF8D5A2B), math.max(1.2, h * 0.025)));
    final a = Offset(w * 0.12, h * 0.6);
    final b = Offset(w * 0.88, h * 0.6);
    final band = _stroke(const Color(0xFFE53935), math.max(2, h * 0.05));
    c.drawLine(a.translate(0, -h * 0.06), b.translate(0, -h * 0.06), band);
    c.drawLine(a.translate(0, h * 0.06), b.translate(0, h * 0.06), band);
    final peg = _fill(const Color(0xFF78909C));
    c.drawCircle(a, h * 0.08, peg);
    c.drawCircle(b, h * 0.08, peg);
  }

  /// 소리가 퍼지는 물결(동그라미 조각 세 겹).
  void _waves(Canvas c, Size s) {
    final h = s.height;
    final o = Offset(0, h / 2);
    for (var i = 1; i <= 3; i++) {
      final r = s.width * 0.3 * i;
      c.drawArc(
        Rect.fromCircle(center: o, radius: r),
        -math.pi / 4,
        math.pi / 2,
        false,
        _stroke(const Color(0xFF7E57C2).withValues(alpha: 1.0 - i * 0.2), math.max(2, h * 0.06)),
      );
    }
  }

  /// 막대에 꽂힌 분홍 솜사탕.
  void _cottonCandy(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawLine(Offset(w * 0.5, h * 0.55), Offset(w * 0.5, h * 0.98), _stroke(const Color(0xFFBCAAA4), math.max(2, w * 0.06)));
    final pink = _fill(const Color(0xFFF8BBD0));
    final deep = _fill(const Color(0xFFF48FB1));
    final r = w * 0.24;
    const spots = [(0.3, 0.3), (0.7, 0.3), (0.5, 0.18), (0.24, 0.48), (0.76, 0.48), (0.5, 0.42)];
    for (final (x, y) in spots) {
      c.drawCircle(Offset(w * x, h * y), r, deep);
    }
    for (final (x, y) in spots) {
      c.drawCircle(Offset(w * x - r * 0.12, h * y - r * 0.12), r * 0.82, pink);
    }
  }

  /// 하늘 세 칸(별 뜬 밤 · 구름 낀 하늘 · 해가 뜬 맑은 하늘). 보기와 순서를 맞추지 않는다.
  void _skies(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final pw = w / 3 - w * 0.02;
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(i * (w / 3) + w * 0.01, h * 0.04, pw, h * 0.92);
      final rr = RRect.fromRectAndRadius(r, Radius.circular(h * 0.12));
      c.save();
      c.clipRRect(rr);
      switch (i) {
        case 0:
          c.drawRect(r, _fill(const Color(0xFF1A237E)));
          final rnd = math.Random(7);
          for (var k = 0; k < 9; k++) {
            c.drawCircle(
              Offset(r.left + rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height),
              math.max(1.2, h * 0.025),
              _fill(const Color(0xFFFFF8E1)),
            );
          }
        case 1:
          c.drawRect(r, _fill(const Color(0xFFB0BEC5)));
          final cloud = _fill(const Color(0xFF78909C));
          for (final (x, y, k) in const [(0.3, 0.35, 0.22), (0.62, 0.3, 0.26), (0.45, 0.65, 0.28), (0.8, 0.7, 0.2)]) {
            c.drawCircle(Offset(r.left + r.width * x, r.top + r.height * y), r.width * k, cloud);
          }
        default:
          c.drawRect(r, _fill(const Color(0xFF64B5F6)));
          c.drawCircle(Offset(r.left + r.width * 0.5, r.top + r.height * 0.45), r.height * 0.2, _fill(const Color(0xFFFFD54F)));
      }
      c.restore();
      c.drawRRect(rr, _stroke(Colors.white, math.max(2, h * 0.04)));
    }
  }

  @override
  bool shouldRepaint(covariant ElemSciPropPainter old) => old.code != code;
}
