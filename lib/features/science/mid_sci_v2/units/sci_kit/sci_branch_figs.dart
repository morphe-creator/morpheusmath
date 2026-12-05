/// 갈림(짧은 흐름)에서 쓰는 생활 속 비교 그림 14장 — 모두 정지 그림(CustomPainter), 400 × 250 좌표.
///
/// 이름은 단원 앞말로 시작한다: u03_br_pad · u03_br_cup · u05_br_newton · u05_br_height · u05_br_box · u08_br_bottle ·
/// u11_br_balloon · u11_br_jam · u11_br_shell · u14_br_dir · u14_br_coil · u21_br_pair · u21_br_coin · u21_br_dist.
/// 각 단원 그림 등록 함수가 [registerSciBranchFigures] 를 불러 한 번에 등록한다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';

import 'sci_fig_kit.dart';

const kSciBranchFigureNames = [
  'u03_br_pad', 'u03_br_cup', 'u05_br_newton', 'u05_br_height', 'u05_br_box', 'u08_br_bottle',
  'u11_br_balloon', 'u11_br_jam', 'u11_br_shell', 'u21_br_dist', 'u14_br_dir', 'u14_br_coil', 'u21_br_pair', 'u21_br_coin',
];

bool _done = false;

/// 단원 그림 등록 함수에서 불러도 된다(여러 번 불러도 한 번만 등록).
void registerSciBranchFigures() {
  if (_done) return;
  _done = true;
  void reg(String n, CustomPainter Function(ElemExternalFigure f) p) =>
      ElemExternalFigures.register(n, (c, f) => SciStill(painter: p(f), h: 250));
  reg('u03_br_pad', (f) => _PadPainter(sciInt(f, 0, 0) == 1));
  reg('u03_br_cup', (f) => const _CupPainter());
  reg('u05_br_newton', (f) => _NewtonPainter(sciInt(f, 0, 0) == 1));
  reg('u05_br_height', (f) => _HeightPainter(sciInt(f, 0, 0) == 1));
  reg('u05_br_box', (f) => _BoxPainter(sciInt(f, 0, 0) == 1));
  reg('u08_br_bottle', (f) => const _BottlePainter());
  reg('u11_br_balloon', (f) => const _BalloonPainter());
  reg('u11_br_jam', (f) => const _JamPainter());
  reg('u11_br_shell', (f) => _ShellPainter(sciArg(f, 0, 'ne') == 'ion'));
  reg('u21_br_dist', (f) => _DistPainter(sciInt(f, 0, 0) == 1));
  reg('u14_br_dir', (f) => _DirPainter(sciInt(f, 0, 0) == 1));
  reg('u14_br_coil', (f) => _CoilPainter(sciInt(f, 0, 2)));
  reg('u21_br_pair', (f) => _PairPainter(sciInt(f, 0, 1) == 1));
  reg('u21_br_coin', (f) => _CoinPainter(sciInt(f, 0, 1) == 1));
}

const _air = Color(0xFFD6E9FA);
const _skin = Color(0xFFF3D2B3);
const _bodyWarm = Color(0xFFFBD9C4);
const _outCold = Color(0xFFE3EEFB);

abstract class _Still extends CustomPainter {
  const _Still();
  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────── 겨울 패딩 단면: 부푼 / 납작한 ─────────────
class _PadPainter extends _Still {
  const _PadPainter(this.explain);
  final bool explain;
  @override
  void paint(Canvas c, Size s) {
    void panel(double x0, double top, String name, bool puffed) {
      const w = 170.0;
      sciBox(c, Rect.fromLTWH(x0, 22, w, 168), _outCold, radius: 10);
      sciText(c, '바깥 (차가워요)', Offset(x0 + w / 2, 36), size: 11, color: kSciCold);
      sciBox(c, Rect.fromLTWH(x0, 190, w, 30), _bodyWarm, radius: 8);
      sciText(c, '몸 (따뜻해요)', Offset(x0 + w / 2, 205), size: 11, color: kSciHot);
      // 패딩 단면: 겉감 + 칸마다 깃털
      final h = 190 - top;
      sciBox(c, Rect.fromLTWH(x0 + 8, top, w - 16, h), const Color(0xFF8E9BB0), radius: 9);
      const n = 4;
      final cw = (w - 16 - 10 - (n - 1) * 5) / n;
      for (var i = 0; i < n; i++) {
        final r = Rect.fromLTWH(x0 + 13 + i * (cw + 5), top + 5, cw, h - 10);
        sciBox(c, r, explain ? _air : const Color(0xFFFFF3DA), radius: 7);
        if (!explain) {
          // 깃털 덩어리(타원 몇 개)
          for (var k = 0; k < (puffed ? 4 : 1); k++) {
            final p = Offset(r.center.dx + (k.isEven ? -4 : 5), r.top + 14 + k * (h - 28) / 4);
            c.drawOval(Rect.fromCenter(center: p, width: cw * .6, height: 9), sciFill(const Color(0xFFE9D4A4)));
          }
        }
      }
      if (explain) {
        final arrowW = puffed ? 3.0 : 9.0;
        sciArrow(c, Offset(x0 + w / 2, 186), Offset(x0 + w / 2, 52), kSciHot.withValues(alpha: .85), w: arrowW);
        sciPill(c, puffed ? '열이 조금 빠져나가요' : '열이 많이 빠져나가요', Offset(x0 + w / 2, puffed ? 96 : 100), kSciHot, size: 11, w: 150, filled: true);
      }
      sciText(c, name, Offset(x0 + w / 2, 236), size: 13, color: kSciInk, maxW: w);
    }

    panel(18, 56, '부푼 패딩 · 따뜻해요', true);
    panel(212, 140, '납작한 패딩 · 덜 따뜻해요', false);
  }
}

// ───────────── 컵 물과 욕조 물 ─────────────
class _CupPainter extends _Still {
  const _CupPainter();
  @override
  void paint(Canvas c, Size s) {
    // 컵
    final cup = Path()
      ..moveTo(60, 100)
      ..lineTo(140, 100)
      ..lineTo(130, 180)
      ..quadraticBezierTo(100, 192, 70, 180)
      ..close();
    c.drawPath(cup, sciFill(const Color(0xFFF1B79B)));
    c.drawPath(cup, sciStroke(kSciSoft, 2));
    c.drawLine(const Offset(60, 100), const Offset(140, 100), sciStroke(kSciSoft, 3));
    sciText(c, '80 °C', const Offset(100, 140), size: 16, color: kSciHot);
    // 욕조
    final tub = Path()
      ..moveTo(210, 100)
      ..lineTo(380, 100)
      ..lineTo(374, 175)
      ..quadraticBezierTo(364, 200, 340, 200)
      ..lineTo(250, 200)
      ..quadraticBezierTo(226, 200, 216, 175)
      ..close();
    c.drawPath(tub, sciFill(const Color(0xFFF1B79B)));
    c.drawPath(tub, sciStroke(kSciSoft, 2));
    c.drawLine(const Offset(210, 100), const Offset(380, 100), sciStroke(kSciSoft, 3));
    c.drawLine(const Offset(250, 200), const Offset(244, 212), sciStroke(kSciSoft, 3));
    c.drawLine(const Offset(340, 200), const Offset(346, 212), sciStroke(kSciSoft, 3));
    sciText(c, '80 °C', const Offset(295, 150), size: 16, color: kSciHot);
    sciText(c, '컵 물 (질량 작음)', const Offset(100, 232), size: 13, maxW: 150);
    sciText(c, '욕조 물 (질량 큼)', const Offset(295, 232), size: 13, maxW: 170);
    // 1 °C 내려가며 내보내는 열
    sciArrow(c, const Offset(100, 92), const Offset(100, 46), kSciHot, w: 3);
    sciArrow(c, const Offset(295, 92), const Offset(295, 40), kSciHot, w: 11);
    sciText(c, '1 °C 내려갈 때 내보낼 열', const Offset(200, 14), size: 11, color: kSciSoft);
    sciText(c, '조금', const Offset(138, 62), size: 13, color: kSciHot);
    sciText(c, '많이', const Offset(345, 62), size: 13, color: kSciHot);
  }
}

// ───────────── 1 N 느낌: 손바닥 위 사과 / 용수철에 매단 100 g ─────────────
class _NewtonPainter extends _Still {
  const _NewtonPainter(this.spring);
  final bool spring;
  @override
  void paint(Canvas c, Size s) {
    if (!spring) {
      // 손바닥(둥근 판) 위 작은 사과
      sciBox(c, const Rect.fromLTWH(110, 176, 180, 34), _skin, line: const Color(0xFFC9946B), radius: 17);
      for (var i = 0; i < 4; i++) {
        sciBox(c, Rect.fromLTWH(118.0 + i * 38, 168, 30, 16), _skin, line: const Color(0xFFC9946B), radius: 8);
      }
      c.drawCircle(const Offset(200, 140), 30, sciFill(const Color(0xFFD9442B)));
      c.drawCircle(const Offset(190, 132), 7, sciFill(Colors.white.withValues(alpha: .35)));
      c.drawLine(const Offset(200, 111), const Offset(204, 96), sciStroke(const Color(0xFF6B4A2B), 3));
      final leaf = Path()
        ..moveTo(204, 100)
        ..quadraticBezierTo(222, 88, 232, 100)
        ..quadraticBezierTo(218, 112, 204, 100);
      c.drawPath(leaf, sciFill(kSciGreen));
      sciArrow(c, const Offset(200, 56), const Offset(200, 106), kSciInk, w: 4);
      sciText(c, '아래로 누르는 느낌', const Offset(200, 36), size: 15);
      sciText(c, '작은 사과 한 개(약 100 g)', const Offset(200, 232), size: 13, color: kSciSoft);
    } else {
      // 용수철저울: 고리 · 용수철 · 100 g 추 · 화살표
      c.drawLine(const Offset(150, 12), const Offset(250, 12), sciStroke(kSciInk, 5));
      final sp = Path()..moveTo(200, 12);
      for (var i = 0; i < 9; i++) {
        sp.lineTo(i.isEven ? 184 : 216, 24 + i * 9.0);
      }
      sp.lineTo(200, 112);
      c.drawPath(sp, sciStroke(kSciSoft, 3));
      c.drawLine(const Offset(200, 112), const Offset(200, 130), sciStroke(kSciSoft, 3));
      sciBox(c, const Rect.fromLTWH(160, 130, 80, 44), const Color(0xFF8E9BB0), line: kSciInk, radius: 6);
      sciText(c, '약 100 g', const Offset(200, 152), size: 15, color: Colors.white, maxW: 74);
      sciArrow(c, const Offset(200, 178), const Offset(200, 228), kSciHot, w: 6);
      sciText(c, '지구가 당기는 힘 약 1 N', const Offset(300, 204), size: 13, color: kSciHot, maxW: 160);
      sciText(c, '용수철이 늘어나요', const Offset(95, 70), size: 13, color: kSciSoft, maxW: 120);
    }
  }
}

// ───────────── 키 재기: 작년 150 cm → 올해 154 cm ─────────────
class _HeightPainter extends _Still {
  const _HeightPainter(this.reveal);
  final bool reveal;
  @override
  void paint(Canvas c, Size s) {
    const base = 212.0;
    double y(double cm) => base - (cm - 140) * 10;
    c.drawLine(const Offset(50, base), const Offset(350, base), sciStroke(kSciInk, 1.6));
    void bar(double x, double cm, String name) {
      sciBox(c, Rect.fromLTRB(x, y(cm), x + 80, base), const Color(0xFFB8CCE4), radius: 4);
      sciText(c, '${cm.round()} cm', Offset(x + 40, base - 18), size: 15, color: kSciInk);
      sciText(c, name, Offset(x + 40, base + 17), size: 13);
    }

    bar(80, 150, '작년 키');
    bar(220, 154, '올해 키');
    if (reveal) {
      sciBox(c, Rect.fromLTRB(220, y(154), 300, y(150)), kSciGreen.withValues(alpha: .75), radius: 4);
      c.drawLine(Offset(80, y(150)), Offset(300, y(150)), sciStroke(kSciSoft.withValues(alpha: .7), 1.2));
      sciText(c, '자란 키 = 올해 − 작년', Offset(312, y(152) - 4), size: 12, color: kSciGreen, center: false, maxW: 84);
    }
    sciText(c, '(세로축 140 cm부터)', const Offset(120, 14), size: 10, color: kSciSoft);
  }
}

// ───────────── 물속 상자: 윗면 · 아랫면 ─────────────
class _BoxPainter extends _Still {
  const _BoxPainter(this.arrows);
  final bool arrows;
  @override
  void paint(Canvas c, Size s) {
    sciBox(c, const Rect.fromLTWH(60, 52, 280, 188), const Color(0xFFD4E7F8), radius: 6);
    c.drawLine(const Offset(60, 52), const Offset(340, 52), sciStroke(kSciCold, 3));
    sciText(c, '수면', const Offset(36, 52), size: 11, color: kSciCold);
    sciBox(c, const Rect.fromLTWH(150, 108, 100, 70), const Color(0xFFBFA77D), line: kSciInk, radius: 4, w: 2.4);
    if (!arrows) {
      sciText(c, '윗면', const Offset(200, 94), size: 14);
      sciText(c, '아랫면', const Offset(200, 194), size: 14);
      sciText(c, '깊을수록 물이 미는 힘(수압)이 커져요', const Offset(200, 228), size: 12, color: kSciSoft, maxW: 260);
    } else {
      sciArrow(c, const Offset(185, 82), const Offset(185, 106), kSciCold, w: 3);
      sciArrow(c, const Offset(215, 82), const Offset(215, 106), kSciCold, w: 3);
      sciText(c, '윗면: 아래로 누르는 힘(작아요)', const Offset(120, 70), size: 11, color: kSciCold, maxW: 110);
      sciArrow(c, const Offset(172, 232), const Offset(172, 180), kSciHot, w: 5);
      sciArrow(c, const Offset(200, 232), const Offset(200, 180), kSciHot, w: 5);
      sciArrow(c, const Offset(228, 232), const Offset(228, 180), kSciHot, w: 5);
      sciText(c, '아랫면: 위로 미는 힘(커요)', const Offset(300, 210), size: 11, color: kSciHot, maxW: 100);
      sciArrow(c, const Offset(118, 143), const Offset(146, 143), kSciSoft, w: 3);
      sciArrow(c, const Offset(282, 143), const Offset(254, 143), kSciSoft, w: 3);
      sciText(c, '옆면은 서로 지워져요', const Offset(300, 120), size: 11, color: kSciSoft, maxW: 90);
      sciText(c, '차이 = 부력(위쪽)', const Offset(105, 190), size: 12, color: kSciHot, maxW: 100);
    }
  }
}

// ───────────── 500 mL 병에 300 mL → 더 작은 병 ─────────────
class _BottlePainter extends _Still {
  const _BottlePainter();
  @override
  void paint(Canvas c, Size s) {
    void bottle(double cx, double bodyW, double top, double bottom, double? waterTop, String name, {bool dashed = false}) {
      final r = Rect.fromLTRB(cx - bodyW / 2, top, cx + bodyW / 2, bottom);
      if (waterTop != null) sciBox(c, Rect.fromLTRB(r.left + 2, waterTop, r.right - 2, bottom - 2), const Color(0xFF9CCBF0), radius: 8);
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(12));
      c.drawRRect(rr, sciStroke(kSciSoft, dashed ? 2 : 2.6));
      sciBox(c, Rect.fromCenter(center: Offset(cx, top - 14), width: bodyW * .46, height: 28), Colors.white, line: kSciSoft, radius: 4);
      sciBox(c, Rect.fromCenter(center: Offset(cx, top - 30), width: bodyW * .55, height: 10), kSciSoft, radius: 3);
      sciText(c, name, Offset(cx, bottom + 18), size: 13);
    }

    bottle(95, 90, 58, 205, 124, '500 mL 병');
    sciText(c, '물 300 mL', const Offset(95, 165), size: 13, color: Colors.white);
    c.drawLine(const Offset(53, 58), const Offset(137, 58), sciStroke(kSciSoft.withValues(alpha: .5), 1));
    sciText(c, '500 mL', const Offset(160, 58), size: 10, color: kSciSoft, center: false, maxW: 50);
    bottle(305, 80, 80, 205, null, '400 mL 병', dashed: true);
    sciArrow(c, const Offset(160, 130), const Offset(255, 130), kSciInk, w: 4);
    sciText(c, '옮겨 담기', const Offset(207, 112), size: 14);
  }
}

// ───────────── 풍선과 머리카락 ─────────────
class _BalloonPainter extends _Still {
  const _BalloonPainter();
  @override
  void paint(Canvas c, Size s) {
    // 풍선
    c.drawOval(Rect.fromCenter(center: const Offset(110, 100), width: 100, height: 118), sciFill(const Color(0xFFF2A0B8)));
    c.drawOval(Rect.fromCenter(center: const Offset(90, 70), width: 22, height: 30), sciFill(Colors.white.withValues(alpha: .3)));
    final knot = Path()
      ..moveTo(110, 159)
      ..lineTo(103, 169)
      ..lineTo(117, 169)
      ..close();
    c.drawPath(knot, sciFill(const Color(0xFFD9748F)));
    final str = Path()
      ..moveTo(110, 169)
      ..quadraticBezierTo(98, 195, 112, 222);
    c.drawPath(str, sciStroke(kSciSoft, 1.6));
    for (final p in const [Offset(88, 100), Offset(112, 120), Offset(126, 90), Offset(100, 78), Offset(136, 116)]) {
      sciText(c, '−', p, size: 22, color: kSciCold);
    }
    // 머리카락(머리 윗부분 + 가닥)
    c.drawArc(Rect.fromCenter(center: const Offset(300, 262), width: 180, height: 120), math.pi, math.pi, false, sciStroke(const Color(0xFFC9946B), 6));
    for (var i = 0; i < 5; i++) {
      final x = 262.0 + i * 19;
      final p = Path()
        ..moveTo(x, 206 - (i == 2 ? 0 : (i - 2).abs() * 6.0))
        ..quadraticBezierTo(x - 22 - i * 3, 160, x - 52 + i * 4, 118 + i * 6);
      c.drawPath(p, sciStroke(const Color(0xFF5B4630), 2.6));
    }
    for (final p in const [Offset(232, 122), Offset(236, 140), Offset(240, 158), Offset(252, 128)]) {
      sciText(c, '+', p, size: 20, color: kSciHot);
    }
    sciArrow(c, const Offset(170, 100), const Offset(214, 100), kSciInk, w: 3);
    sciArrow(c, const Offset(210, 114), const Offset(166, 114), kSciInk, w: 3);
    sciText(c, '서로 끌어당겨요', const Offset(190, 78), size: 13, maxW: 110);
    sciText(c, '풍선 (−)', const Offset(105, 238), size: 14, color: kSciCold);
    sciText(c, '머리카락 (+)', const Offset(300, 238), size: 14, color: kSciHot);
  }
}

// ───────────── 막힌 길과 뚫린 길 ─────────────
class _JamPainter extends _Still {
  const _JamPainter();
  @override
  void paint(Canvas c, Size s) {
    void car(double x, double y, Color col) {
      sciBox(c, Rect.fromLTWH(x, y, 40, 17), col, radius: 5);
      sciBox(c, Rect.fromLTWH(x + 9, y - 9, 22, 11), col, radius: 4);
      sciBox(c, Rect.fromLTWH(x + 12, y - 7, 7, 6), Colors.white.withValues(alpha: .8), radius: 1);
      sciBox(c, Rect.fromLTWH(x + 21, y - 7, 7, 6), Colors.white.withValues(alpha: .8), radius: 1);
      c.drawCircle(Offset(x + 10, y + 17), 4.5, sciFill(kSciInk));
      c.drawCircle(Offset(x + 30, y + 17), 4.5, sciFill(kSciInk));
    }

    const cols = [Color(0xFFD9442B), Color(0xFF2F6FDE), Color(0xFFF2B620), Color(0xFF3E8E5A), Color(0xFF8E5BC9)];
    sciBox(c, const Rect.fromLTWH(20, 58, 360, 54), const Color(0xFFE2E0DA), radius: 6);
    sciBox(c, const Rect.fromLTWH(20, 148, 360, 54), const Color(0xFFE2E0DA), radius: 6);
    for (var i = 0; i < 8; i++) {
      car(26.0 + i * 43, 76, cols[i % 5]);
    }
    for (var i = 0; i < 3; i++) {
      car(34.0 + i * 118, 166, cols[(i + 2) % 5]);
      sciArrow(c, Offset(80.0 + i * 118, 190), Offset(120.0 + i * 118, 190), kSciGreen, w: 3);
    }
    sciText(c, '꽉 막힌 길: 꼼짝 못 해요', const Offset(200, 36), size: 14, color: kSciHot);
    sciText(c, '뚫린 길: 차가 흘러가요', const Offset(200, 128), size: 14, color: kSciGreen);
    sciText(c, '길이 뚫려야 차가 흘러가요', const Offset(200, 232), size: 12, color: kSciSoft);
  }
}

// ───────────── 전류 방향(약속)과 전자 이동 ─────────────
class _DirPainter extends _Still {
  const _DirPainter(this.electrons);
  final bool electrons;
  @override
  void paint(Canvas c, Size s) {
    final wire = sciStroke(kSciInk, 3);
    const l = 70.0, r = 330.0, t = 70.0, b = 190.0;
    c.drawLine(const Offset(l, t), const Offset(r, t), wire);
    c.drawLine(const Offset(l, b), const Offset(r, b), wire);
    c.drawLine(const Offset(l, t), const Offset(l, 108), wire);
    c.drawLine(const Offset(l, 142), const Offset(l, b), wire);
    c.drawLine(const Offset(r, t), const Offset(r, 100), wire);
    c.drawLine(const Offset(r, 140), const Offset(r, b), wire);
    // 전지: 긴 선(+) · 짧은 선(−)
    c.drawLine(const Offset(l - 18, 108), const Offset(l + 18, 108), sciStroke(kSciInk, 4));
    c.drawLine(const Offset(l - 9, 124), const Offset(l + 9, 124), sciStroke(kSciInk, 7));
    c.drawLine(const Offset(l, 124), const Offset(l, 142), wire);
    sciText(c, '(+)', const Offset(l - 34, 104), size: 14, color: kSciHot);
    sciText(c, '(−)', const Offset(l - 34, 134), size: 14, color: kSciCold);
    // 전구
    c.drawCircle(const Offset(r, 120), 20, sciFill(const Color(0xFFFFF0B3)));
    c.drawCircle(const Offset(r, 120), 20, sciStroke(kSciInk, 2.4));
    c.drawLine(const Offset(r - 9, 129), const Offset(r - 4, 113), sciStroke(kSciInk, 1.8));
    c.drawLine(const Offset(r - 4, 113), const Offset(r + 4, 127), sciStroke(kSciInk, 1.8));
    c.drawLine(const Offset(r + 4, 127), const Offset(r + 9, 111), sciStroke(kSciInk, 1.8));
    // 전류(바깥, 빨강) · 전자(안쪽, 파랑)
    sciArrow(c, const Offset(130, 46), const Offset(270, 46), kSciHot, w: 4);
    sciArrow(c, const Offset(270, 214), const Offset(130, 214), kSciHot, w: 4);
    if (electrons) {
      sciArrow(c, const Offset(270, 92), const Offset(130, 92), kSciCold, w: 3);
      sciArrow(c, const Offset(130, 168), const Offset(270, 168), kSciCold, w: 3);
    }
    sciText(c, '전류 방향(먼저 정한 약속): (+) → (−)', const Offset(200, 26), size: 13, color: kSciHot, maxW: 300);
    if (electrons) {
      sciText(c, '전자의 실제 이동: (−) → (+)', const Offset(200, 130), size: 12, color: kSciCold, maxW: 150);
      sciText(c, '두 방향은 늘 반대예요', const Offset(200, 238), size: 12, color: kSciSoft);
    }
  }
}

// ───────────── 정류자: 반 바퀴 뒤에도 같은 방향으로 힘 ─────────────
class _CoilPainter extends _Still {
  const _CoilPainter(this.stage);
  final int stage;
  @override
  void paint(Canvas c, Size s) {
    void panel(double cx, String title, bool rightOut, bool good, String result) {
      // 자석 N · S
      sciBox(c, Rect.fromLTWH(cx - 62, 78, 14, 64), const Color(0xFFD9442B), radius: 3);
      sciBox(c, Rect.fromLTWH(cx + 48, 78, 14, 64), const Color(0xFF2F6FDE), radius: 3);
      sciText(c, 'N', Offset(cx - 55, 110), size: 12, color: Colors.white);
      sciText(c, 'S', Offset(cx + 55, 110), size: 12, color: Colors.white);
      // 코일(옆에서 본 모습): 두 도선 단면
      c.drawLine(Offset(cx - 30, 110), Offset(cx + 30, 110), sciStroke(kSciSoft, 4));
      c.drawCircle(Offset(cx, 110), 3.5, sciFill(kSciInk));
      void wire(double x, bool out) {
        c.drawCircle(Offset(x, 110), 10, sciFill(Colors.white));
        c.drawCircle(Offset(x, 110), 10, sciStroke(kSciInk, 2.2));
        if (out) {
          c.drawCircle(Offset(x, 110), 3, sciFill(kSciInk));
        } else {
          c.drawLine(Offset(x - 5, 105), Offset(x + 5, 115), sciStroke(kSciInk, 2));
          c.drawLine(Offset(x - 5, 115), Offset(x + 5, 105), sciStroke(kSciInk, 2));
        }
        // 나오는 쪽(•)은 위로, 들어가는 쪽(×)은 아래로 힘을 받는다(자기장은 N → S).
        if (out) {
          sciArrow(c, Offset(x, 98), Offset(x, 56), kSciWarm, w: 4);
        } else {
          sciArrow(c, Offset(x, 122), Offset(x, 164), kSciWarm, w: 4);
        }
      }

      wire(cx + 30, rightOut);
      wire(cx - 30, !rightOut);
      sciText(c, title, Offset(cx, 24), size: 12, maxW: 124);
      sciText(c, result, Offset(cx, 200), size: 12, color: good ? kSciGreen : kSciHot, maxW: 124);
    }

    panel(stage == 0 ? 200 : 68, '① 돌기 시작', true, true, '오른쪽이 올라가\n돌아요');
    if (stage >= 1) panel(200, '② 반 바퀴 뒤\n(전류 그대로)', false, false, '힘이 거꾸로 걸려\n되돌아가요');
    if (stage >= 2) panel(332, '③ 정류자가\n전류를 바꿔 줘요', true, true, '다시 같은 방향\n계속 돌아요');
    sciText(c, '• 전류가 나오는 쪽  × 전류가 들어가는 쪽', const Offset(200, 238), size: 10, color: kSciSoft);
  }
}

// ───────────── 운동화 한 켤레 vs 붙여 둔 복사본 ─────────────
class _PairPainter extends _Still {
  const _PairPainter(this.both);
  final bool both;
  @override
  void paint(Canvas c, Size s) {
    void shoe(double x, double y, Color col, Color stripe, bool mirror) {
      c.save();
      c.translate(x, y);
      if (mirror) {
        c.scale(-1, 1);
        c.translate(-70, 0);
      }
      final up = Path()
        ..moveTo(2, 36)
        ..lineTo(4, 8)
        ..quadraticBezierTo(8, 0, 22, 2)
        ..lineTo(30, 16)
        ..quadraticBezierTo(52, 18, 66, 28)
        ..quadraticBezierTo(70, 32, 68, 36)
        ..close();
      c.drawPath(up, sciFill(col));
      c.drawPath(up, sciStroke(kSciInk, 2));
      sciBox(c, const Rect.fromLTWH(0, 36, 70, 9), Colors.white, line: kSciInk, radius: 4, w: 2);
      c.drawLine(const Offset(14, 20), const Offset(34, 30), sciStroke(stripe, 4));
      c.drawLine(const Offset(30, 18), const Offset(38, 22), sciStroke(Colors.white, 2));
      c.restore();
    }

    final dx = both ? 0.0 : 100.0;
    c.save();
    c.translate(dx, 0);
    shoe(26, 98, const Color(0xFFF0A24A), const Color(0xFF7A3E00), false);
    shoe(106, 98, const Color(0xFF6FA8E0), const Color(0xFF1F4E8C), true);
    sciText(c, '아버지에게서', const Offset(63, 168), size: 11, color: kSciSoft, maxW: 80);
    sciText(c, '어머니에게서', const Offset(143, 168), size: 11, color: kSciSoft, maxW: 80);
    sciText(c, '상동 염색체', const Offset(100, 40), size: 16, color: kSciInk);
    sciText(c, '= 한 켤레', const Offset(100, 62), size: 14, color: kSciSoft);
    sciText(c, '모양 · 크기 같음\n내용은 다를 수 있음', const Offset(100, 212), size: 12, color: kSciInk, maxW: 170);
    c.restore();
    if (!both) return;
    c.drawLine(const Offset(200, 24), const Offset(200, 236), sciStroke(const Color(0xFFD9CDB8), 1.4));
    // 복사본 두 장
    void sheet(double x, double y) {
      sciBox(c, Rect.fromLTWH(x, y, 64, 82), Colors.white, line: kSciInk, radius: 3, w: 2);
      for (var i = 0; i < 5; i++) {
        c.drawLine(Offset(x + 9, y + 18 + i * 12), Offset(x + 55 - (i == 4 ? 18 : 0), y + 18 + i * 12), sciStroke(kSciSoft, 2.2));
      }
    }

    sheet(262, 100);
    sheet(276, 108);
    c.drawLine(const Offset(270, 98), const Offset(284, 106), sciStroke(const Color(0xFF8C8C8C), 4));
    sciText(c, '염색 분체', const Offset(300, 40), size: 16, color: kSciInk);
    sciText(c, '= 붙여 둔 복사본', const Offset(300, 62), size: 14, color: kSciSoft);
    sciText(c, '복제로 생겨서\n내용이 똑같아요', const Offset(300, 212), size: 12, color: kSciInk, maxW: 170);
  }
}

// ───────────── 동전 두 개: 네 가지 · 1 : 2 : 1 ─────────────
class _CoinPainter extends _Still {
  const _CoinPainter(this.grouped);
  final bool grouped;
  @override
  void paint(Canvas c, Size s) {
    void coin(Offset at, bool front) {
      c.drawCircle(at, 15, sciFill(front ? const Color(0xFFF2C94C) : const Color(0xFFC9CED6)));
      c.drawCircle(at, 15, sciStroke(kSciInk, 1.8));
      sciText(c, front ? '앞' : '뒤', at, size: 13, color: kSciInk);
    }

    const cases = [(true, true), (true, false), (false, true), (false, false)];
    for (var i = 0; i < 4; i++) {
      final x = 18.0 + i * 94;
      sciBox(c, Rect.fromLTWH(x, 40, 86, 70), Colors.white, line: const Color(0xFFD9CDB8), radius: 10);
      coin(Offset(x + 25, 75), cases[i].$1);
      coin(Offset(x + 61, 75), cases[i].$2);
    }
    sciText(c, '네 가지가 똑같이 잘 나와요', const Offset(200, 20), size: 13, color: kSciSoft);
    if (!grouped) return;
    // 묶음 표시: 앞앞(1) · 앞뒤+뒤앞(2) · 뒤뒤(1)
    void group(double x0, double x1, String n, String name, Color col) {
      c.drawLine(Offset(x0, 126), Offset(x1, 126), sciStroke(col, 3));
      c.drawLine(Offset(x0, 120), Offset(x0, 126), sciStroke(col, 3));
      c.drawLine(Offset(x1, 120), Offset(x1, 126), sciStroke(col, 3));
      sciText(c, n, Offset((x0 + x1) / 2, 152), size: 28, color: col);
      sciText(c, name, Offset((x0 + x1) / 2, 188), size: 12, color: kSciInk, maxW: x1 - x0);
    }

    group(18, 104, '1', '둘 다 앞', kSciCold);
    group(112, 292, '2', '하나는 앞, 하나는 뒤\n(앞·뒤 + 뒤·앞)', kSciGreen);
    group(300, 386, '1', '둘 다 뒤', kSciHot);
    sciText(c, '결과로 보면 앞 1 : 하나씩 2 : 뒤 1', const Offset(200, 232), size: 14, color: kSciInk);
  }
}

// ───────────── 전자 껍질(심화): 네온 / Na → Na⁺ · Cl → Cl⁻ ─────────────
class _ShellPainter extends _Still {
  const _ShellPainter(this.ion);
  final bool ion;
  @override
  void paint(Canvas c, Size s) {
    // 껍질 반지름 12 · 24 · 36, 전자 점은 껍질마다 고르게
    void atom(Offset at, List<int> shells, String name, String note, Color col, {int lostAt = -1}) {
      const rad = [11.0, 21.0, 31.0];
      for (var k = 0; k < shells.length; k++) {
        c.drawCircle(at, rad[k], sciStroke(const Color(0xFFB8C4D4), 1.6));
      }
      c.drawCircle(at, 7, sciFill(kSciHot.withValues(alpha: .85)));
      for (var k = 0; k < shells.length; k++) {
        for (var i = 0; i < shells[k]; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / shells[k] + k * .4;
          c.drawCircle(at + Offset(math.cos(a), math.sin(a)) * rad[k], 3.2, sciFill(kSciCold));
        }
      }
      if (lostAt >= 0) {
        final a = -math.pi / 2 + lostAt * 2 * math.pi / 1;
        c.drawCircle(at + Offset(math.cos(a), math.sin(a)) * rad[2], 4.6, sciStroke(kSciSoft, 1.4));
      }
      sciText(c, name, at + const Offset(0, 48), size: 14, color: col, maxW: 80);
      sciText(c, note, at + const Offset(0, 68), size: 10, color: kSciSoft, maxW: 90);
    }

    if (!ion) {
      atom(const Offset(200, 108), [2, 8], '네온(18족)', '바깥층 전자 8개 · 가득 참', kSciGreen);
      sciText(c, '가득 찬 층은 더 얻거나 내놓을 필요가 없어요', const Offset(200, 222), size: 12, color: kSciInk, maxW: 330);
    } else {
      atom(const Offset(46, 100), [2, 8, 1], 'Na', '바깥층 전자 1개', kSciInk);
      sciArrow(c, const Offset(86, 100), const Offset(116, 100), kSciHot, w: 3);
      atom(const Offset(156, 100), [2, 8], 'Na⁺', '네온과 같은 배치', kSciGreen);
      c.drawLine(const Offset(200, 36), const Offset(200, 190), sciStroke(const Color(0xFFD9CDB8), 1.2));
      atom(const Offset(244, 100), [2, 8, 7], 'Cl', '바깥층 전자 7개', kSciInk);
      sciArrow(c, const Offset(284, 100), const Offset(314, 100), kSciHot, w: 3);
      atom(const Offset(354, 100), [2, 8, 8], 'Cl⁻', '아르곤과 같은 배치', kSciGreen);
      sciText(c, '1개 잃음', const Offset(101, 80), size: 11, color: kSciHot, maxW: 56);
      sciText(c, '1개 얻음', const Offset(299, 80), size: 11, color: kSciHot, maxW: 56);
      sciText(c, '남는 전자를 내놓거나, 모자란 전자를 얻어요', const Offset(200, 232), size: 12, color: kSciInk, maxW: 330);
    }
  }
}

// ───────────── 형질 분포(심화): 두 무리 / 여러 단계 ─────────────
class _DistPainter extends _Still {
  const _DistPainter(this.many);
  final bool many;
  @override
  void paint(Canvas c, Size s) {
    const base = 190.0;
    c.drawLine(const Offset(40, base), const Offset(360, base), sciStroke(kSciInk, 1.6));
    if (!many) {
      sciBox(c, const Rect.fromLTRB(90, 80, 160, base), const Color(0xFFB8CCE4), radius: 4);
      sciBox(c, const Rect.fromLTRB(240, 100, 310, base), const Color(0xFFF0C9A0), radius: 4);
      sciText(c, '분리형', const Offset(125, base + 18), size: 14);
      sciText(c, '부착형', const Offset(275, base + 18), size: 14);
      sciText(c, '한 쌍의 유전자: 두 가지로 뚜렷이 나뉘어요', const Offset(200, 30), size: 13, color: kSciInk, maxW: 340);
      sciText(c, '(사람 수는 예시)', const Offset(200, 232), size: 10, color: kSciSoft);
    } else {
      const hs = [14.0, 36, 70, 104, 124, 104, 70, 36, 14];
      for (var i = 0; i < hs.length; i++) {
        final x = 46 + i * 34.0;
        sciBox(c, Rect.fromLTRB(x, base - hs[i], x + 30, base), Color.lerp(const Color(0xFFB8CCE4), const Color(0xFFF0C9A0), i / 8)!, radius: 3);
      }
      sciText(c, '여러 유전자: 단계가 많아 이어져 보여요', const Offset(200, 30), size: 13, color: kSciInk, maxW: 340);
      sciText(c, '한쪽 끝', const Offset(62, base + 18), size: 12, color: kSciSoft);
      sciText(c, '반대쪽 끝', const Offset(338, base + 18), size: 12, color: kSciSoft);
      sciText(c, '(사람 수는 예시)', const Offset(200, 232), size: 10, color: kSciSoft);
    }
  }
}
