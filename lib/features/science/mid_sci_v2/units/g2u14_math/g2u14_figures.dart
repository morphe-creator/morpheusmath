/// 중과 (14) 전기와 자기 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:u14_xxx:값 | 설명` 으로 부른다. [registerMidSciG2u14Figures] 가 등록한다.
/// 이름은 모두 `u14_` 로 시작한다. 틀은 ../sci_kit/sci_fig_kit.dart 를 쓴다.
/// - 움직임이 있어야 이해되는 곳(문지르기 · 검전기 · 물 흐름 · 스위치 · 전구 빼기 · 나침반 · 그네 도선 · 전동기)은 그림 밖 단추로 움직이고,
///   나머지는 정지 그림(삽화)이다. 움직임 줄이기면 단추를 눌렀을 때 끝 모습만 바로 그린다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_fig_kit.dart';
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import 'g2u14_devices.dart';

/// 과학 2 학년 색.
final Color _acc = SciGrade.g2.color;
const _e = Color(0xFF2F6FDE); // 전자(−)
const _p = Color(0xFFD9442B); // (+)
const _metal = Color(0xFFB8BEC8);
const _wire = Color(0xFF8A6A3A);

const kMidSciG2u14FigureNames = [
  'u14_rub', 'u14_scope', 'u14_water', 'u14_circuit', 'u14_iv', 'u14_series', 'u14_energy', 'u14_bars',
  'u14_wire', 'u14_coil', 'u14_swing', 'u14_motor', 'u14_links', 'u14_chain', 'u14_contrast', 'u14_whatif',
  'u14_br_dir', 'u14_br_coil',
];

/// 회로 실험의 니크롬선 저항(Ω).
const kU14LabOhm = 20;

/// 전류(mA) = 전압 ÷ 저항.
int u14CurrentMa(int volt, int ohm) => volt * 1000 ~/ ohm;

/// 전력량(Wh).
int u14Wh(int watt, int hours) => watt * hours;

bool _registered = false;

SciPlayFigure _play(String key, ElemExternalFigure f,
        {required bool interactive, List<SciCtl> ctls = const [], String? doLabel, int ms = 2400, double still = 0, double h = 250, required CustomPainter Function(List<int> v, double t) paint}) =>
    SciPlayFigure(key: ValueKey('$key-${f.args}'), prefix: 'u14', accent: _acc, interactive: interactive, ctls: ctls, doLabel: doLabel, ms: ms, still: still, h: h, paint: paint);

void registerMidSciG2u14Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  sciRegisterCausal('u14', _acc, chains: g2u14Chains, contrasts: g2u14Contrasts, whatIfs: g2u14WhatIfs);
  ElemExternalFigures.register('u14_rub', (c, f) {
    final m = sciArg(f, 0, '');
    return _play('rub', f, interactive: m == 'try', doLabel: '문지르기', ms: 3200, still: m == 'end' ? 1 : 0, paint: (v, t) => _RubPainter(t));
  });
  ElemExternalFigures.register('u14_scope', (c, f) => _play('scope', f,
      interactive: sciArg(f, 1, '') == 'try',
      ctls: [SciCtl('대전체', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '(−)' : '(+)')],
      doLabel: '가까이 가져가기',
      ms: 2800,
      still: sciArg(f, 1, '') == 'end' ? 1 : 0,
      paint: (v, t) => _ScopePainter(v[0] == 1, t)));
  ElemExternalFigures.register('u14_water', (c, f) => _play('water', f,
      interactive: sciArg(f, 1, '') == 'try',
      ctls: [SciCtl('높이 차', 1, 3, 1, sciInt(f, 0, 1), fmt: (n) => const ['', '낮게', '중간', '높게'][n])],
      doLabel: '물 흘리기',
      ms: 3600,
      paint: (v, t) => _WaterPainter(v[0], t)));
  ElemExternalFigures.register('u14_circuit', (c, f) {
    final volt = sciInt(f, 0, 3);
    if (sciArg(f, 1, '') == 'try') {
      return _play('circuit', f,
          interactive: true,
          ctls: [SciCtl('전압', 3, 12, 3, volt, unit: 'V')],
          doLabel: '스위치 닫기',
          ms: 2400,
          paint: (v, t) => _CircuitPainter(v[0], kU14LabOhm, t));
    }
    return SciStill(painter: _CircuitPainter(volt, volt == 6 ? 30 : kU14LabOhm, 1), h: 250);
  });
  ElemExternalFigures.register('u14_iv', (c, f) => SciStill(painter: _IvPainter(quiz: sciArg(f, 0, '') == 'q'), h: 260));
  ElemExternalFigures.register('u14_series', (c, f) => _play('series', f,
      interactive: sciArg(f, 1, '') == 'try',
      ctls: [SciCtl('연결', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '직렬' : '병렬')],
      doLabel: '전구 하나 빼기',
      ms: 2400,
      paint: (v, t) => _SeriesPainter(v[0] == 1, t)));
  ElemExternalFigures.register('u14_energy', (c, f) => const SciStill(painter: _EnergyPainter(), h: 250));
  ElemExternalFigures.register('u14_bars', (c, f) => SciStill(painter: _BarsPainter(led: sciArg(f, 0, '') == 'led'), h: 250));
  ElemExternalFigures.register('u14_wire', (c, f) => _play('wire', f,
      interactive: sciArg(f, 1, '') == 'try',
      ctls: [SciCtl('전류 방향', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '위로' : '아래로')],
      doLabel: '전류 흘리기',
      ms: 2400,
      paint: (v, t) => _WirePainter(v[0] == 1, t)));
  ElemExternalFigures.register('u14_coil', (c, f) => const SciStill(painter: _CoilPainter(), h: 240));
  ElemExternalFigures.register('u14_swing', (c, f) => _play('swing', f,
      interactive: sciArg(f, 1, '') == 'try',
      ctls: [SciCtl('전류 방향', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '앞으로' : '뒤로')],
      doLabel: '전류 흘리기',
      ms: 2400,
      paint: (v, t) => _SwingPainter(v[0] == 1, t)));
  ElemExternalFigures.register('u14_motor', (c, f) => _play('motor', f,
      interactive: sciArg(f, 0, '') == 'try', doLabel: '전동기 돌리기', ms: 6000, paint: (v, t) => _MotorPainter(t)));
  ElemExternalFigures.register('u14_links', (c, f) => ElemFigureStageAdaptive(
      painter: (w) => SciLinksPainter(nodes: kU14LinkNodes, links: kU14Links, revealed: sciInt(f, 0, 11), acc: _acc, wide: w)));
}

// ───────────────────────── 연관 지도 ─────────────────────────

const kU14LinkNodes = <(String, Offset, Offset, int)>[
  ('전기와 자기', Offset(200, 130), Offset(320, 110), 1),
  ('정전기 · 전기력', Offset(90, 70), Offset(196, 36), 1),
  ('전류 · 전압 · 저항', Offset(310, 70), Offset(444, 36), 1),
  ('직렬 · 병렬 · 전력', Offset(310, 190), Offset(444, 184), 1),
  ('전자석 · 전동기', Offset(90, 190), Offset(196, 184), 1),
  ('도체 · 반도체', Offset(200, 236), Offset(320, 196), 1),
  ('중2 물질의 구성', Offset(72, 130), Offset(62, 80), 0),
  ('중1 힘의 작용', Offset(200, 24), Offset(62, 140), 0),
  ('중3 운동 · 에너지', Offset(330, 130), Offset(580, 40), 2),
  ('고등 통합과학', Offset(334, 236), Offset(580, 110), 2),
  ('고등 물리학', Offset(66, 236), Offset(580, 180), 2),
];
const kU14Links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (0, 5), (1, 6), (4, 7), (3, 8), (4, 9), (2, 10)];

// ───────────────────────── 그림 ─────────────────────────

void _charge(Canvas c, Offset at, bool neg, {double r = 7}) {
  c.drawCircle(at, r, sciFill(neg ? _e : _p));
  sciText(c, neg ? '−' : '+', at, size: r * 1.6, color: Colors.white, w: FontWeight.w900);
}

/// 풍선(왼쪽)과 머리카락(오른쪽): 전자 3개가 머리카락 → 풍선.
class _RubPainter extends CustomPainter {
  const _RubPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(sciSeg(t, .15, .85));
    final balloon = Rect.fromCenter(center: const Offset(120, 120), width: 150, height: 180);
    c.drawOval(balloon, sciFill(const Color(0xFFFFD9DD)));
    c.drawOval(balloon, sciStroke(const Color(0xFFD9707F), 2));
    c.drawLine(const Offset(120, 210), const Offset(120, 245), sciStroke(kSciSoft, 1.5));
    final hair = Rect.fromLTWH(240, 40, 130, 160);
    sciBox(c, hair, const Color(0xFFF6E7C8), line: const Color(0xFFB08A4A), radius: 30);
    for (var i = 0; i < 9; i++) {
      final x = 254.0 + i * 13;
      final p = Path()..moveTo(x, 46)..quadraticBezierTo(x - 8 - 18 * k, 120, x - 4 - 30 * k * (i / 9), 196);
      c.drawPath(p, sciStroke(const Color(0xFF8A6A3A), 1.6));
    }
    // 풍선: (+)6 · (−)6, 머리카락: (+)6 · (−)6, 전자 3개 이동
    const bp = [Offset(80, 80), Offset(120, 70), Offset(160, 80), Offset(80, 150), Offset(120, 160), Offset(160, 150)];
    const bn = [Offset(100, 105), Offset(140, 105), Offset(100, 130), Offset(140, 130), Offset(70, 118), Offset(170, 118)];
    const hp = [Offset(270, 70), Offset(305, 70), Offset(340, 70), Offset(270, 170), Offset(305, 170), Offset(340, 170)];
    const hn = [Offset(285, 100), Offset(325, 100), Offset(285, 140), Offset(325, 140), Offset(305, 120), Offset(355, 120)];
    for (final o in bp) {
      _charge(c, o, false);
    }
    for (final o in bn) {
      _charge(c, o, true);
    }
    for (final o in hp) {
      _charge(c, o, false);
    }
    const dest = [Offset(120, 92), Offset(95, 175), Offset(150, 175)];
    for (var i = 0; i < hn.length; i++) {
      if (i < 3) {
        _charge(c, sciOlerp(hn[i], dest[i], k), true);
      } else {
        _charge(c, hn[i], true);
      }
    }
    if (k > 0 && k < 1) sciArrow(c, const Offset(250, 120), const Offset(200, 120), _e, w: 3);
    final bNeg = 6 + (3 * k).round(), hNeg = 6 - (3 * k).round();
    sciPill(c, '풍선  (+)6 · (−)$bNeg', const Offset(120, 18), k >= 1 ? _e : kSciSoft, size: 12);
    sciPill(c, '머리카락  (+)6 · (−)$hNeg', const Offset(305, 18), k >= 1 ? _p : kSciSoft, size: 12);
    if (k >= 1) sciText(c, '전자 3개가 머리카락 → 풍선', const Offset(200, 236), size: 13, color: _acc);
  }

  @override
  bool shouldRepaint(covariant _RubPainter o) => o.t != t;
}

/// 검전기: 대전체가 위에서 다가오면 전자가 이동하고 금속박이 벌어진다.
class _ScopePainter extends CustomPainter {
  const _ScopePainter(this.pos, this.t);
  final bool pos;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(t);
    // 유리병
    sciBox(c, const Rect.fromLTWH(130, 110, 140, 130), const Color(0x1A5B9BD5), line: const Color(0xFF9AB7D4), radius: 14);
    // 금속판 · 막대
    c.drawRect(const Rect.fromLTWH(160, 92, 80, 10), sciFill(_metal));
    c.drawRect(const Rect.fromLTWH(196, 102, 8, 92), sciFill(_metal));
    // 금속박
    final a = 0.06 + 0.42 * k;
    for (final sgn in [-1.0, 1.0]) {
      final tip = const Offset(200, 194) + Offset(math.sin(a) * sgn * 46, math.cos(a) * 46);
      c.drawLine(const Offset(200, 194), tip, sciStroke(const Color(0xFFD8B24A), 6));
    }
    // 대전체(막대)
    final y = sciLerp(10, 52, k);
    final rod = Rect.fromLTWH(130, y, 140, 22);
    sciBox(c, rod, pos ? const Color(0xFFFFE1DC) : const Color(0xFFDCE7FF), line: pos ? _p : _e, radius: 11);
    for (var i = 0; i < 5; i++) {
      _charge(c, Offset(150 + i * 25, y + 11), !pos, r: 6);
    }
    sciText(c, pos ? '(+)대전체' : '(−)대전체', Offset(330, y + 11), size: 13, color: pos ? _p : _e);
    // 검전기 속 전자: (−)이면 아래로, (+)이면 위로
    final top = const Offset(200, 97), bottom = const Offset(200, 205);
    for (var i = 0; i < 3; i++) {
      final from = Offset(186.0 + i * 14, 150);
      final to = pos ? top + Offset(-18.0 + i * 18, 0) : bottom + Offset(-14.0 + i * 14, 6);
      _charge(c, sciOlerp(from, to, k), true, r: 6);
    }
    if (k >= 1) {
      sciText(c, pos ? '전자가 위로 → 금속박 (+) · (+)' : '전자가 아래로 → 금속박 (−) · (−)', const Offset(200, 252), size: 13, color: _acc, maxW: 390);
    } else {
      sciText(c, '금속판 · 금속 막대 · 금속박', const Offset(330, 150), size: 12, color: kSciSoft, maxW: 130);
    }
  }

  @override
  bool shouldRepaint(covariant _ScopePainter o) => o.t != t || o.pos != pos;
}

/// 물 흐름 모형: 펌프(전지) · 높이 차(전압) · 물의 양(전류) · 좁은 관(저항).
class _WaterPainter extends CustomPainter {
  const _WaterPainter(this.level, this.t);
  final int level;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final topY = 150.0 - level * 34;
    const botY = 210.0;
    const blue = Color(0xFF5B9BD5);
    // 위 물통 · 아래 물통
    sciBox(c, Rect.fromLTWH(40, topY - 24, 90, 28), const Color(0xFFCFE3F6), line: blue);
    sciBox(c, const Rect.fromLTWH(270, botY - 6, 100, 30), const Color(0xFFCFE3F6), line: blue);
    // 관: 위 물통 → 좁은 관 → 아래 물통
    final pipe = Path()
      ..moveTo(130, topY - 10)
      ..lineTo(200, sciLerp(topY - 10, botY, .45))
      ..lineTo(260, sciLerp(topY - 10, botY, .8))
      ..lineTo(290, botY);
    c.drawPath(pipe, sciStroke(const Color(0xFF9AB7D4), 12));
    // 좁은 곳(저항)
    final nx = 230.0, ny = sciLerp(topY - 10, botY, .63);
    c.drawCircle(Offset(nx, ny), 10, sciFill(const Color(0xFF8A6A3A)));
    sciPill(c, '좁은 관 = 저항', Offset(nx + 40, ny - 34), const Color(0xFF8A6A3A), size: 11);
    // 펌프(왼쪽 아래) → 위로 끌어올림
    sciBox(c, const Rect.fromLTWH(20, 196, 70, 36), const Color(0xFFEDE7FB), line: _acc);
    sciText(c, '펌프 = 전지', const Offset(55, 214), size: 11, color: _acc);
    sciArrow(c, const Offset(55, 194), Offset(55, topY + 8), _acc, w: 2.4);
    // 높이 차(전압)
    c.drawLine(Offset(150, topY - 10), Offset(150, botY), sciStroke(_acc.withValues(alpha: .5), 1.5));
    sciPill(c, '높이 차 = 전압', Offset(160, topY - 34), _acc, size: 11);
    // 물방울(전류): 수와 속도가 높이 차에 비례
    if (t > 0) {
      final n = level * 3;
      for (var i = 0; i < n; i++) {
        final u = (t * (0.8 + level * .5) + i / n) % 1.0;
        final p = u < .45
            ? sciOlerp(Offset(130, topY - 10), Offset(200, sciLerp(topY - 10, botY, .45)), u / .45)
            : (u < .8 ? sciOlerp(Offset(200, sciLerp(topY - 10, botY, .45)), Offset(260, sciLerp(topY - 10, botY, .8)), (u - .45) / .35) : sciOlerp(Offset(260, sciLerp(topY - 10, botY, .8)), const Offset(290, botY), (u - .8) / .2));
        c.drawCircle(p, 4, sciFill(blue));
      }
      sciText(c, '흐르는 물의 양 = 전류', const Offset(320, 246), size: 12, color: blue);
    }
  }

  @override
  bool shouldRepaint(covariant _WaterPainter o) => o.t != t || o.level != level;
}

void _battery(Canvas c, Offset at, String label) {
  c.drawLine(at + const Offset(-6, -16), at + const Offset(-6, 16), sciStroke(kSciInk, 3));
  c.drawLine(at + const Offset(6, -8), at + const Offset(6, 8), sciStroke(kSciInk, 5));
  sciText(c, '+', at + const Offset(-6, -26), size: 13, color: _p);
  sciText(c, '−', at + const Offset(6, -26), size: 13, color: _e);
  sciText(c, label, at + const Offset(0, 30), size: 12, color: kSciInk);
}

void _meter(Canvas c, Offset at, String l, String val) {
  c.drawCircle(at, 22, sciFill(Colors.white));
  c.drawCircle(at, 22, sciStroke(kSciInk, 2));
  sciText(c, l, at, size: 15, w: FontWeight.w900);
  if (val.isNotEmpty) sciPill(c, val, at + const Offset(0, 38), _acc, size: 13, filled: true);
}

/// 전지 · 스위치 · 니크롬선 · 전류계 회로.
class _CircuitPainter extends CustomPainter {
  const _CircuitPainter(this.volt, this.ohm, this.t);
  final int volt, ohm;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final on = t >= .3;
    final w = sciStroke(on ? const Color(0xFFE0A32B) : kSciInk, 2.4);
    const l = 60.0, r = 340.0, top = 40.0, bot = 190.0;
    c.drawLine(const Offset(l, top), const Offset(150, top), w);
    c.drawLine(const Offset(250, top), const Offset(r, top), w);
    c.drawLine(const Offset(r, top), const Offset(r, bot), w);
    c.drawLine(const Offset(r, bot), const Offset(222, bot), w);
    c.drawLine(const Offset(178, bot), const Offset(l, bot), w);
    c.drawLine(const Offset(l, bot), const Offset(l, 130), w);
    c.drawLine(const Offset(l, 100), const Offset(l, top), w);
    // 니크롬선(저항) 위쪽
    final z = Path()..moveTo(150, top);
    for (var i = 0; i < 8; i++) {
      z.lineTo(156 + i * 12.0, top + (i.isEven ? -9 : 9));
    }
    z.lineTo(250, top);
    c.drawPath(z, sciStroke(const Color(0xFF8A6A3A), 2.6));
    sciText(c, '니크롬선 $ohm Ω', const Offset(200, top + 24), size: 12, color: const Color(0xFF8A6A3A));
    // 전지(왼쪽 세로 자리)
    c.drawLine(const Offset(l - 14, 100), const Offset(l + 14, 100), sciStroke(kSciInk, 3));
    c.drawLine(const Offset(l - 8, 112), const Offset(l + 8, 112), sciStroke(kSciInk, 5));
    c.drawLine(const Offset(l, 112), const Offset(l, 130), w);
    sciText(c, '+', const Offset(l - 24, 98), size: 13, color: _p);
    sciText(c, '$volt V', const Offset(l + 40, 106), size: 15, color: _acc, w: FontWeight.w900);
    // 스위치(아래)
    final ang = on ? 0.0 : -0.6;
    c.drawCircle(const Offset(178, bot), 4, sciFill(kSciInk));
    c.drawCircle(const Offset(222, bot), 4, sciFill(kSciInk));
    c.drawLine(const Offset(178, bot), const Offset(178, bot) + Offset(math.cos(ang), math.sin(ang)) * 44, sciStroke(kSciInk, 3));
    sciText(c, on ? '스위치 닫힘' : '스위치 열림', const Offset(200, bot + 22), size: 12, color: kSciSoft);
    // 전류계(오른쪽)
    final ma = u14CurrentMa(volt, ohm);
    final val = !on ? '' : (ma >= 200 && ma % 100 == 0 && ohm != kU14LabOhm ? '${ma / 1000} A' : '$ma mA');
    c.drawRect(const Rect.fromLTWH(r - 24, 92, 48, 48), sciFill(kSciPaper));
    _meter(c, const Offset(r, 110), 'A', val);
    // 전류 방향 화살표 (+ → −)
    if (on) {
      final u = (t * 3) % 1.0;
      sciArrow(c, Offset(sciLerp(l + 10, 140, u), top), Offset(sciLerp(l + 10, 140, u) + 18, top), _p, w: 2.4);
      sciText(c, '전류 (+)극 → (−)극', const Offset(110, top - 20), size: 11, color: _p);
    }
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter o) => o.t != t || o.volt != volt || o.ohm != ohm;
}

/// 전압-전류 그래프: A 20 Ω · B 40 Ω (원점을 지나는 직선).
class _IvPainter extends CustomPainter {
  const _IvPainter({this.quiz = false});
  final bool quiz;
  @override
  void paint(Canvas c, Size s) {
    const o = Offset(60, 220), w = 300.0, h = 180.0; // 0~12 V, 0~600 mA
    Offset at(double v, double ma) => o + Offset(v / 12 * w, -ma / 600 * h);
    for (var v = 0; v <= 12; v += 3) {
      c.drawLine(at(v.toDouble(), 0), at(v.toDouble(), 600), sciStroke(const Color(0x22000000), 1));
      sciText(c, '$v', at(v.toDouble(), 0) + const Offset(0, 12), size: 11, color: kSciSoft);
    }
    for (var m = 0; m <= 600; m += 150) {
      c.drawLine(at(0, m.toDouble()), at(12, m.toDouble()), sciStroke(const Color(0x22000000), 1));
      sciText(c, '$m', at(0, m.toDouble()) + const Offset(-22, 0), size: 11, color: kSciSoft);
    }
    sciArrow(c, o, o + const Offset(w + 16, 0), kSciInk, w: 2);
    sciArrow(c, o, o + const Offset(0, -h - 16), kSciInk, w: 2);
    sciText(c, '전압 (V)', o + const Offset(w + 4, 22), size: 12);
    sciText(c, '전류 (mA)', o + const Offset(30, -h - 24), size: 12);
    c.drawLine(at(0, 0), at(12, 600), sciStroke(kSciCold, 3));
    c.drawLine(at(0, 0), at(12, 300), sciStroke(kSciWarm, 3));
    sciPill(c, 'A', at(11, 550) + const Offset(-16, -6), kSciCold, size: 12, filled: true);
    sciPill(c, 'B', at(12, 300) + const Offset(0, -18), kSciWarm, size: 12, filled: true);
    if (!quiz) {
      c.drawLine(at(6, 0), at(6, 300), sciStroke(kSciHot, 1.6));
      c.drawCircle(at(6, 300), 5, sciFill(kSciCold));
      c.drawCircle(at(6, 150), 5, sciFill(kSciWarm));
      sciText(c, '6 V: A 300 mA · B 150 mA', at(6, 300) + const Offset(-10, -22), size: 12, color: kSciHot);
    }
  }

  @override
  bool shouldRepaint(covariant _IvPainter o) => o.quiz != quiz;
}

void _bulb(Canvas c, Offset at, bool on, {bool gone = false, double glow = 1}) {
  if (gone) {
    c.drawCircle(at, 14, sciStroke(kSciSoft.withValues(alpha: .5), 1.6));
    sciText(c, '뺌', at, size: 11, color: kSciSoft);
    return;
  }
  if (on) c.drawCircle(at, 24 * glow, sciFill(const Color(0x55F2B620)));
  c.drawCircle(at, 14, sciFill(on ? const Color(0xFFFFE27A) : Colors.white));
  c.drawCircle(at, 14, sciStroke(kSciInk, 2));
  c.drawLine(at + const Offset(-7, -7), at + const Offset(7, 7), sciStroke(kSciInk, 1.4));
  c.drawLine(at + const Offset(7, -7), at + const Offset(-7, 7), sciStroke(kSciInk, 1.4));
}

/// 전구 두 개: 직렬 / 병렬, 두 번째 전구를 빼면?
class _SeriesPainter extends CustomPainter {
  const _SeriesPainter(this.parallel, this.t);
  final bool parallel;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final out = t >= .5;
    final ln = sciStroke(kSciInk, 2.4);
    _battery(c, const Offset(200, 215), parallel ? '병렬연결' : '직렬연결');
    if (!parallel) {
      final path = Path()
        ..moveTo(194, 215)
        ..lineTo(60, 215)
        ..lineTo(60, 70)
        ..lineTo(340, 70)
        ..lineTo(340, 215)
        ..lineTo(206, 215);
      c.drawPath(path, ln);
      final lit = !out;
      _bulb(c, const Offset(150, 70), lit, glow: .8);
      _bulb(c, const Offset(250, 70), lit, gone: out, glow: .8);
      sciText(c, out ? '길이 끊겨 모두 꺼짐' : '한 줄(외길)', const Offset(200, 36), size: 13, color: out ? kSciHot : _acc);
    } else {
      final path = Path()
        ..moveTo(194, 215)
        ..lineTo(60, 215)
        ..lineTo(60, 60)
        ..lineTo(340, 60)
        ..lineTo(340, 215)
        ..lineTo(206, 215)
        ..moveTo(60, 140)
        ..lineTo(340, 140);
      c.drawPath(path, ln);
      _bulb(c, const Offset(200, 60), true);
      _bulb(c, const Offset(200, 140), true, gone: out);
      sciText(c, out ? '다른 갈래는 그대로 켜짐' : '두 갈래 · 같은 전압', const Offset(200, 26), size: 13, color: _acc);
    }
  }

  @override
  bool shouldRepaint(covariant _SeriesPainter o) => o.t != t || o.parallel != parallel;
}

/// 부엌의 전기 기구 → 바뀐 에너지.
class _EnergyPainter extends CustomPainter {
  const _EnergyPainter();
  @override
  void paint(Canvas c, Size s) {
    const items = [('전등', '빛에너지', kSciSun), ('전기 주전자', '열에너지', kSciHot), ('믹서 · 선풍기', '운동 에너지', kSciGreen), ('라디오', '소리 에너지', Color(0xFF7B5BD6))];
    sciPill(c, '전기 에너지', const Offset(70, 125), _acc, size: 14, filled: true, w: 110);
    for (var i = 0; i < items.length; i++) {
      final (dev, form, col) = items[i];
      final y = 36.0 + i * 60;
      sciArrow(c, const Offset(128, 125), Offset(196, y), _acc.withValues(alpha: .6), w: 2.2);
      sciBox(c, Rect.fromCenter(center: Offset(250, y), width: 106, height: 36), Colors.white, line: kSciSoft);
      sciText(c, dev, Offset(250, y), size: 13, maxW: 100);
      sciArrow(c, Offset(305, y), Offset(322, y), col, w: 2.2);
      sciText(c, form, Offset(362, y), size: 13, color: col, maxW: 80);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 소비 전력 막대(어림값): 백열전구 60 · LED 10 · 선풍기 40 · 컴퓨터 200.
class _BarsPainter extends CustomPainter {
  const _BarsPainter({this.led = false});
  final bool led;
  @override
  void paint(Canvas c, Size s) {
    const items = [('백열전구', 60), ('LED 전등', 10), ('선풍기', 40), ('컴퓨터', 200)];
    const o = Offset(60, 210);
    for (var m = 0; m <= 200; m += 50) {
      final y = o.dy - m / 200 * 170;
      c.drawLine(Offset(o.dx, y), Offset(380, y), sciStroke(const Color(0x22000000), 1));
      sciText(c, '$m', Offset(o.dx - 20, y), size: 11, color: kSciSoft);
    }
    sciText(c, '소비 전력 (W)', const Offset(90, 20), size: 12, color: kSciSoft);
    for (var i = 0; i < items.length; i++) {
      final (n, w) = items[i];
      final x = 100.0 + i * 76;
      final hi = led ? i == 1 : i < 2;
      final r = Rect.fromLTRB(x - 20, o.dy - w / 200 * 170, x + 20, o.dy);
      c.drawRect(r, sciFill(hi ? _acc : _acc.withValues(alpha: .35)));
      sciText(c, '$w W', Offset(x, r.top - 12), size: 12, color: hi ? _acc : kSciSoft);
      sciText(c, n, Offset(x, o.dy + 16), size: 12, maxW: 74);
    }
    if (!led) sciText(c, '같은 밝기: 백열전구 60 W ↔ LED 10 W', const Offset(250, 60), size: 12, color: _acc, maxW: 240);
  }

  @override
  bool shouldRepaint(covariant _BarsPainter o) => o.led != led;
}

void _compass(Canvas c, Offset at, double ang) {
  c.drawCircle(at, 20, sciFill(Colors.white));
  c.drawCircle(at, 20, sciStroke(kSciSoft, 1.6));
  final d = Offset(math.sin(ang), -math.cos(ang));
  final n = Offset(-d.dy, d.dx);
  final pn = Path()..moveTo((at + d * 16).dx, (at + d * 16).dy)..lineTo((at + n * 5).dx, (at + n * 5).dy)..lineTo((at - n * 5).dx, (at - n * 5).dy)..close();
  final ps = Path()..moveTo((at - d * 16).dx, (at - d * 16).dy)..lineTo((at + n * 5).dx, (at + n * 5).dy)..lineTo((at - n * 5).dx, (at - n * 5).dy)..close();
  c.drawPath(pn, sciFill(kSciHot));
  c.drawPath(ps, sciFill(const Color(0xFF9AA7B4)));
}

/// 위에서 본 곧은 도선과 나침반 네 개. 전류 위로(⊙, 보는 쪽으로 나옴) → 시계 반대 방향 자기장.
class _WirePainter extends CustomPainter {
  const _WirePainter(this.down, this.t);
  final bool down;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(sciSeg(t, .2, 1));
    const ctr = Offset(200, 128);
    sciBox(c, const Rect.fromLTWH(70, 20, 260, 216), const Color(0xFFF7F3EA), line: const Color(0xFFD8CBB0), radius: 12);
    c.drawCircle(ctr, 12, sciFill(_wire));
    if (t > 0) {
      if (!down) {
        c.drawCircle(ctr, 4, sciFill(Colors.white));
      } else {
        c.drawLine(ctr + const Offset(-6, -6), ctr + const Offset(6, 6), sciStroke(Colors.white, 2.4));
        c.drawLine(ctr + const Offset(6, -6), ctr + const Offset(-6, 6), sciStroke(Colors.white, 2.4));
      }
      for (final r in [40.0, 70.0]) {
        c.drawCircle(ctr, r, sciStroke(_acc.withValues(alpha: .25 * k), 1.6));
      }
    }
    const pos = [Offset(200, 58), Offset(270, 128), Offset(200, 198), Offset(130, 128)];
    for (final p in pos) {
      final rel = p - ctr;
      // 시계 반대 방향 접선(화면 좌표: y 아래)
      final tang = Offset(rel.dy, -rel.dx) * (down ? -1 : 1);
      final target = math.atan2(tang.dx, -tang.dy);
      _compass(c, p, sciLerp(0, _wrap(target), k));
    }
    sciText(c, t == 0 ? '전류가 흐르기 전: 모두 북쪽' : (down ? '전류 아래로(⊗) → 시계 방향' : '전류 위로(⊙) → 시계 반대 방향'), const Offset(200, 248), size: 12, color: t == 0 ? kSciSoft : _acc);
    sciText(c, '북 ↑', const Offset(354, 32), size: 11, color: kSciSoft);
  }

  static double _wrap(double a) {
    var x = a;
    while (x > math.pi) {
      x -= 2 * math.pi;
    }
    while (x < -math.pi) {
      x += 2 * math.pi;
    }
    return x;
  }

  @override
  bool shouldRepaint(covariant _WirePainter o) => o.t != t || o.down != down;
}

/// 코일(철심) 둘레의 자기장 · N극 S극.
class _CoilPainter extends CustomPainter {
  const _CoilPainter();
  @override
  void paint(Canvas c, Size s) {
    const ctr = Offset(200, 120);
    for (final r in [40.0, 64.0]) {
      final up = Path()
        ..moveTo(ctr.dx + 80, ctr.dy)
        ..cubicTo(ctr.dx + 100, ctr.dy - r * 2, ctr.dx - 100, ctr.dy - r * 2, ctr.dx - 80, ctr.dy);
      final dn = Path()
        ..moveTo(ctr.dx + 80, ctr.dy)
        ..cubicTo(ctr.dx + 100, ctr.dy + r * 2, ctr.dx - 100, ctr.dy + r * 2, ctr.dx - 80, ctr.dy);
      c.drawPath(up, sciStroke(_acc.withValues(alpha: .4), 1.8));
      c.drawPath(dn, sciStroke(_acc.withValues(alpha: .4), 1.8));
    }
    sciArrow(c, ctr + const Offset(-6, -79), ctr + const Offset(-20, -79), _acc, w: 2);
    sciArrow(c, ctr + const Offset(-6, 79), ctr + const Offset(-20, 79), _acc, w: 2);
    sciBox(c, Rect.fromCenter(center: ctr, width: 150, height: 34), const Color(0xFFB8BEC8), line: kSciSoft);
    for (var i = 0; i < 9; i++) {
      final x = ctr.dx - 64 + i * 16.0;
      c.drawLine(Offset(x, ctr.dy - 22), Offset(x + 8, ctr.dy + 22), sciStroke(const Color(0xFFC07A2B), 3));
    }
    sciPill(c, 'N', ctr + const Offset(100, 0), kSciHot, size: 14, filled: true, w: 30);
    sciPill(c, 'S', ctr + const Offset(-100, 0), kSciCold, size: 14, filled: true, w: 30);
    sciText(c, '철심을 넣은 코일 = 전자석', const Offset(200, 236), size: 13, color: _acc);
    sciText(c, '전류', const Offset(70, 30), size: 12, color: kSciHot);
    sciArrow(c, const Offset(92, 30), const Offset(130, 30), kSciHot, w: 2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 말굽자석(N 위 · S 아래) 사이 그네 도선을 도선 끝 쪽에서 본 모습: 전류 ⊙(앞으로) → 오른쪽, ⊗(뒤로) → 왼쪽으로 힘.
class _SwingPainter extends CustomPainter {
  const _SwingPainter(this.back, this.t);
  final bool back;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(sciSeg(t, .2, 1));
    sciBox(c, const Rect.fromLTWH(110, 40, 180, 34), const Color(0xFFF1B5AE), line: kSciHot);
    sciBox(c, const Rect.fromLTWH(110, 196, 180, 34), const Color(0xFFB7CCF1), line: kSciCold);
    sciText(c, 'N', const Offset(200, 57), size: 16, color: kSciHot, w: FontWeight.w900);
    sciText(c, 'S', const Offset(200, 213), size: 16, color: kSciCold, w: FontWeight.w900);
    for (var i = 0; i < 4; i++) {
      final x = 130.0 + i * 46;
      sciArrow(c, Offset(x, 80), Offset(x, 190), _acc.withValues(alpha: .22), w: 1.4);
    }
    // 매단 실(위 고정점) → 도선 단면
    final ang = (back ? -1 : 1) * .5 * k;
    const pivot = Offset(200, 8);
    final end = pivot + Offset(math.sin(ang), math.cos(ang)) * 128;
    c.drawLine(pivot, end, sciStroke(_wire, 2));
    c.drawCircle(end, 13, sciFill(_wire));
    if (t > 0) {
      if (!back) {
        c.drawCircle(end, 4, sciFill(Colors.white));
      } else {
        c.drawLine(end + const Offset(-6, -6), end + const Offset(6, 6), sciStroke(Colors.white, 2.4));
        c.drawLine(end + const Offset(6, -6), end + const Offset(-6, 6), sciStroke(Colors.white, 2.4));
      }
      if (k > .3) {
        sciArrow(c, end + Offset(back ? -18 : 18, 0), end + Offset(back ? -66 : 66, 0), kSciGreen, w: 3);
        sciText(c, '힘', end + Offset(back ? -80 : 80, 0), size: 13, color: kSciGreen);
      }
    }
    sciText(c, t == 0 ? '스위치를 닫기 전' : (back ? '전류 ⊗ 뒤로 → 왼쪽으로' : '전류 ⊙ 앞으로 → 오른쪽으로'), const Offset(200, 248), size: 12, color: t == 0 ? kSciSoft : kSciHot);
    sciText(c, '자기장 N → S', const Offset(352, 190), size: 11, color: kSciSoft, maxW: 90);
  }

  @override
  bool shouldRepaint(covariant _SwingPainter o) => o.t != t || o.back != back;
}

/// 전동기: 두 극(N · S) 사이에서 코일이 돈다(옆에서 본 모습, 코일 너비 = 코사인).
class _MotorPainter extends CustomPainter {
  const _MotorPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    sciBox(c, const Rect.fromLTWH(20, 70, 70, 110), const Color(0xFFF1B5AE), line: kSciHot);
    sciBox(c, const Rect.fromLTWH(310, 70, 70, 110), const Color(0xFFB7CCF1), line: kSciCold);
    sciText(c, 'N', const Offset(55, 125), size: 18, color: kSciHot, w: FontWeight.w900);
    sciText(c, 'S', const Offset(345, 125), size: 18, color: kSciCold, w: FontWeight.w900);
    for (var i = 0; i < 3; i++) {
      sciArrow(c, Offset(96, 90.0 + i * 35), Offset(304, 90.0 + i * 35), _acc.withValues(alpha: .18), w: 1.2);
    }
    final ang = t * 4 * math.pi;
    final half = 90 * math.cos(ang);
    final ctr = const Offset(200, 125);
    final r = Rect.fromCenter(center: ctr, width: half.abs() * 2 + 2, height: 110);
    sciBox(c, r, const Color(0x00000000), line: const Color(0xFFC07A2B), radius: 4, w: 5);
    c.drawLine(ctr + const Offset(0, 55), ctr + const Offset(0, 100), sciStroke(kSciSoft, 4));
    // 두 변이 받는 힘(반대 방향)
    if (t > 0 && half.abs() > 20) {
      final front = math.sin(ang) >= 0;
      sciArrow(c, ctr + Offset(-half.abs(), -40), ctr + Offset(-half.abs(), front ? -78 : -2), kSciGreen, w: 3);
      sciArrow(c, ctr + Offset(half.abs(), 40), ctr + Offset(half.abs(), front ? 78 : 2), kSciGreen, w: 3);
    }
    sciText(c, t == 0 ? '자석 사이의 코일' : '두 변이 반대로 힘을 받아 돌아요', const Offset(200, 20), size: 13, color: t == 0 ? kSciSoft : _acc, maxW: 380);
    sciText(c, '정류자: 반 바퀴마다 전류 방향을 바꿈', const Offset(200, 244), size: 11, color: kSciSoft, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant _MotorPainter o) => o.t != t;
}
