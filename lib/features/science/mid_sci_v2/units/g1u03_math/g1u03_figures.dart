/// 중과 (3) 열 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:u03_xxx:값 | 설명` 으로 부른다. [registerMidSciG1u03Figures] 가 등록한다.
/// 이름은 모두 `u03_` 로 시작한다. 틀은 ../sci_kit/sci_fig_kit.dart 를 쓴다.
/// - 움직임이 있어야 이해되는 곳(입자 가열 · 맞대기 · 전도 · 대류 · 복사 · 가열 실험 · 해륙풍 · 구슬 · 바이메탈)은 그림 밖 단추로 움직이고,
///   나머지는 정지 그림이다. 휘어지는 양(열평형 곡선 · 바이메탈 · 대류 순환)은 sciSmoothPath 로 매끄럽게 그린다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';

import '../../template/spec.dart' show SciGrade;
import '../sci_kit/sci_fig_kit.dart';
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import 'g1u03_devices.dart';

/// 과학 1 학년 색.
final Color _acc = SciGrade.g1.color;
const _water = Color(0xFF7FB7E6);
const _oil = Color(0xFFE6B84A);
const _metal = Color(0xFFB8BEC8);

const kMidSciG1u03FigureNames = [
  'u03_particles', 'u03_eq', 'u03_graph', 'u03_mix', 'u03_conduct', 'u03_convect', 'u03_radiate', 'u03_insulate', 'u03_bottle',
  'u03_heatlab', 'u03_heatgraph', 'u03_bars', 'u03_breeze', 'u03_ring', 'u03_bimetal', 'u03_states', 'u03_rail', 'u03_links',
  'u03_chain', 'u03_contrast', 'u03_whatif',
  'u03_br_pad', 'u03_br_cup',
];

/// 열평형 온도(같은 물질, 열 손실 없음): (m1·t1 + m2·t2) ÷ (m1 + m2).
double u03MixTemp(num t1, num m1, num t2, num m2) => (m1 * t1 + m2 * t2) / (m1 + m2);

/// 온도 변화(°C) = 열량 ÷ (비열 × 질량).
double u03DeltaT(num q, num c, num m) => q / (c * m);

bool _registered = false;
bool _try(ElemExternalFigure f) => f.args.contains('try');

SciPlayFigure _play(String key, ElemExternalFigure f,
        {List<SciCtl> ctls = const [], String? doLabel, int ms = 2400, double h = 250, required CustomPainter Function(List<int> v, double t) paint}) =>
    SciPlayFigure(key: ValueKey('$key-${f.args}'), prefix: 'u03', accent: _acc, interactive: _try(f), ctls: ctls, doLabel: doLabel, ms: ms, h: h, paint: paint);

void registerMidSciG1u03Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  sciRegisterCausal('u03', _acc, chains: g1u03Chains, contrasts: g1u03Contrasts, whatIfs: g1u03WhatIfs);
  ElemExternalFigures.register('u03_particles', (c, f) => _play('particles', f, doLabel: '가열하기', ms: 3200, paint: (v, t) => _ParticlesPainter(t)));
  ElemExternalFigures.register('u03_eq', (c, f) => _play('eq', f, doLabel: '맞대기', ms: 3600, paint: (v, t) => _EqPainter(t)));
  ElemExternalFigures.register('u03_graph', (c, f) => SciStill(painter: _GraphPainter(mix: sciArg(f, 0, '') == 'mix'), h: 250));
  ElemExternalFigures.register('u03_mix', (c, f) => SciStill(
      painter: _MixPainter(sciInt(f, 0, 80), sciInt(f, 1, 200), sciInt(f, 2, 20), sciInt(f, 3, 100)), h: 230));
  ElemExternalFigures.register('u03_conduct', (c, f) => _play('conduct', f,
      ctls: [SciCtl('재질', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '구리' : '유리')],
      doLabel: '가열하기',
      ms: 3600,
      paint: (v, t) => _ConductPainter(v[0] == 1, t)));
  ElemExternalFigures.register('u03_convect', (c, f) => _play('convect', f,
      ctls: [SciCtl('기구', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '난로(아래)' : '에어컨(위)')],
      doLabel: '켜 보기',
      ms: 4000,
      paint: (v, t) => _ConvectPainter(v[0] == 1, t)));
  ElemExternalFigures.register('u03_radiate', (c, f) => _play('radiate', f, doLabel: '햇빛 비추기', ms: 3200, paint: (v, t) => _RadiatePainter(t)));
  ElemExternalFigures.register('u03_insulate', (c, f) => const SciStill(painter: _InsulatePainter(), h: 250));
  ElemExternalFigures.register('u03_bottle', (c, f) => const SciStill(painter: _BottlePainter(), h: 250));
  ElemExternalFigures.register('u03_heatlab', (c, f) => _play('heatlab', f, doLabel: '가열하기', ms: 3600, paint: (v, t) => _HeatLabPainter(t)));
  ElemExternalFigures.register('u03_heatgraph', (c, f) => const SciStill(painter: _HeatGraphPainter(), h: 250));
  ElemExternalFigures.register('u03_bars', (c, f) => const SciStill(painter: _BarsPainter(), h: 250));
  ElemExternalFigures.register('u03_breeze', (c, f) => _play('breeze', f,
      ctls: [SciCtl('때', 0, 1, 1, sciInt(f, 0, 0), fmt: (n) => n == 0 ? '낮' : '밤')],
      doLabel: '바람 보기',
      ms: 3200,
      paint: (v, t) => _BreezePainter(v[0] == 1, t)));
  ElemExternalFigures.register('u03_ring', (c, f) => _play('ring', f, doLabel: '구슬 가열하기', ms: 3600, paint: (v, t) => _RingPainter(t)));
  ElemExternalFigures.register('u03_bimetal', (c, f) => _play('bimetal', f, doLabel: '가열하기', ms: 3200, paint: (v, t) => _BimetalPainter(t)));
  ElemExternalFigures.register('u03_states', (c, f) => const SciStill(painter: _StatesPainter(), h: 250));
  ElemExternalFigures.register('u03_rail', (c, f) => const SciStill(painter: _RailPainter(), h: 220));
  ElemExternalFigures.register('u03_links', (c, f) => ElemFigureStageAdaptive(
      painter: (w) => SciLinksPainter(nodes: kU03LinkNodes, links: kU03Links, revealed: sciInt(f, 0, 11), acc: _acc, wide: w)));
}

// ───────────────────────── 연관 지도 ─────────────────────────

const kU03LinkNodes = <(String, Offset, Offset, int)>[
  ('열', Offset(200, 130), Offset(320, 110), 1),
  ('온도 · 열평형', Offset(90, 70), Offset(196, 36), 1),
  ('전도 · 대류 · 복사', Offset(310, 70), Offset(444, 36), 1),
  ('비열 · 해륙풍', Offset(310, 190), Offset(444, 184), 1),
  ('열팽창', Offset(90, 190), Offset(196, 184), 1),
  ('단열', Offset(200, 236), Offset(320, 196), 1),
  ('초등 온도와 열', Offset(72, 130), Offset(62, 80), 0),
  ('중1 상태 변화', Offset(200, 24), Offset(62, 140), 2),
  ('중2 전기와 자기', Offset(330, 130), Offset(580, 40), 2),
  ('중3 기권과 날씨', Offset(334, 236), Offset(580, 110), 2),
  ('고등 물리학', Offset(66, 236), Offset(580, 180), 2),
];
const kU03Links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (2, 5), (1, 6), (0, 7), (0, 8), (2, 9), (4, 10)];

// ───────────────────────── 도우미 ─────────────────────────

Color _tempColor(double temp) => Color.lerp(kSciCold, kSciHot, ((temp - 10) / 70).clamp(0.0, 1.0))!;

/// 세로 온도계(아래 끝 at, 높이 h, 0~100 °C).
void _thermo(Canvas c, Offset at, double temp, {double h = 110, String? label}) {
  final top = at - Offset(0, h);
  sciBox(c, Rect.fromLTRB(at.dx - 6, top.dy, at.dx + 6, at.dy), Colors.white, line: kSciSoft, radius: 6, w: 1.2);
  final lv = at.dy - (h - 8) * (temp / 100).clamp(0.0, 1.0);
  c.drawRect(Rect.fromLTRB(at.dx - 3, lv, at.dx + 3, at.dy), sciFill(kSciHot));
  c.drawCircle(at + const Offset(0, 6), 9, sciFill(kSciHot));
  sciPill(c, '${temp.round()} °C', top - const Offset(0, 14), _tempColor(temp), size: 12);
  if (label != null) sciText(c, label, at + const Offset(0, 26), size: 12, color: kSciInk);
}

void _flame(Canvas c, Offset at, double s) {
  if (s <= 0) return;
  final p = Path()
    ..moveTo(at.dx, at.dy - 26 * s)
    ..quadraticBezierTo(at.dx + 13 * s, at.dy - 6 * s, at.dx, at.dy)
    ..quadraticBezierTo(at.dx - 13 * s, at.dy - 6 * s, at.dx, at.dy - 26 * s);
  c.drawPath(p, sciFill(const Color(0xFFFF8A3D)));
  c.drawCircle(at - Offset(0, 7 * s), 4 * s, sciFill(const Color(0xFFFFD34D)));
}

/// 입자 무리(빠르기 speed 0~1): 원 + 운동 화살표.
void _particles(Canvas c, Rect box, int cols, int rows, double speed, double phase, Color col, {double spread = 0}) {
  final rnd = math.Random(7);
  final dx = box.width / cols, dy = box.height / rows;
  for (var i = 0; i < cols; i++) {
    for (var j = 0; j < rows; j++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final jitter = (2 + 5 * speed) * math.sin(phase * 12 + i * 1.7 + j * 2.3);
      final center = Offset(box.left + dx * (i + .5), box.top + dy * (j + .5));
      final pos = center + (center - box.center) * spread + Offset(math.cos(a), math.sin(a)) * jitter;
      c.drawCircle(pos, 6, sciFill(col));
      sciArrow(c, pos + Offset(math.cos(a), math.sin(a)) * 7, pos + Offset(math.cos(a), math.sin(a)) * (10 + 18 * speed), col.withValues(alpha: .8), w: 1.6);
    }
  }
}

// ───────────────────────── 그림 ─────────────────────────

/// 냄비 속 물 입자: 가열하면 빨라지고 사이가 조금 멀어진다.
class _ParticlesPainter extends CustomPainter {
  const _ParticlesPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(sciSeg(t, .05, .9));
    final temp = 10 + 60 * k;
    final box = const Rect.fromLTWH(60, 40, 220, 160);
    sciBox(c, box, _water.withValues(alpha: .22), line: const Color(0xFF6E9CC6), radius: 10);
    _particles(c, box.deflate(14), 5, 4, k, t, _tempColor(temp), spread: .06 * k);
    _flame(c, const Offset(130, 238), k > 0 ? 1 : 0);
    _flame(c, const Offset(210, 238), k > 0 ? 1 : 0);
    _thermo(c, const Offset(340, 200), temp, h: 130);
    sciText(c, k >= 1 ? '빨라지고 사이가 조금 멀어져요(입자 크기는 그대로)' : '물 입자(화살표 = 움직임)', const Offset(170, 22), size: 12, color: k >= 1 ? _acc : kSciSoft);
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter o) => o.t != t;
}

/// 고온(왼쪽) · 저온(오른쪽) 두 물체가 맞닿아 열평형에 이른다(같은 질량 → 50 °C).
class _EqPainter extends CustomPainter {
  const _EqPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = 1 - math.exp(-4 * sciSeg(t, .05, 1));
    final hot = 80 - 30 * k / (1 - math.exp(-4)), cold = 20 + 30 * k / (1 - math.exp(-4));
    final gap = 24 * (1 - sciEase(sciSeg(t, 0, .15)));
    final l = Rect.fromLTWH(40 - gap, 70, 150, 130), r = Rect.fromLTWH(190 + gap, 70, 150, 130);
    sciBox(c, l, _tempColor(hot).withValues(alpha: .18), line: _tempColor(hot), radius: 8);
    sciBox(c, r, _tempColor(cold).withValues(alpha: .18), line: _tempColor(cold), radius: 8);
    _particles(c, l.deflate(14), 3, 3, (hot - 10) / 70, t, _tempColor(hot));
    _particles(c, r.deflate(14), 3, 3, (cold - 10) / 70, t, _tempColor(cold));
    sciPill(c, '코코아 ${hot.round()} °C', Offset(l.center.dx, 46), _tempColor(hot), size: 12);
    sciPill(c, '우유 ${cold.round()} °C', Offset(r.center.dx, 46), _tempColor(cold), size: 12);
    final done = t >= .98;
    if (t > .1 && !done) sciArrow(c, const Offset(170, 222), const Offset(214, 222), kSciHot, w: 4);
    sciText(c, done ? '열평형: 둘 다 50 °C, 열 이동 멈춤' : (t > .1 ? '열: 고온 → 저온' : '맞닿기 전'), const Offset(200, 242), size: 13, color: done ? _acc : kSciInk);
  }

  @override
  bool shouldRepaint(covariant _EqPainter o) => o.t != t;
}

/// 시간-온도 그래프: 두 곡선이 지수적으로 다가가 만난다(매끄러운 곡선).
class _GraphPainter extends CustomPainter {
  const _GraphPainter({this.mix = false});
  final bool mix;
  @override
  void paint(Canvas c, Size s) {
    const o = Offset(56, 210);
    const w = 300.0, h = 170.0;
    c.drawLine(o, o + const Offset(w, 0), sciStroke(kSciInk, 1.6));
    c.drawLine(o, o - const Offset(0, h), sciStroke(kSciInk, 1.6));
    sciText(c, '시간(분)', o + const Offset(w - 20, 18), size: 11, color: kSciSoft);
    sciText(c, '온도(°C)', o - const Offset(-4, h + 12), size: 11, color: kSciSoft);
    Offset pt(double min, double temp) => o + Offset(min / 10 * w, -temp / 100 * h);
    for (final temp in [20, 40, 60, 80]) {
      c.drawLine(pt(0, temp.toDouble()), pt(10, temp.toDouble()), sciStroke(kSciSoft.withValues(alpha: .25), 1));
      sciText(c, '$temp', pt(0, temp.toDouble()) - const Offset(14, 0), size: 10, color: kSciSoft);
    }
    final eq = mix ? 50.0 : 25.0;
    final hot0 = mix ? 80.0 : 70.0, cold0 = mix ? 20.0 : 10.0;
    final tau = mix ? 1.4 : 1.6;
    List<Offset> curve(double t0) => [for (var i = 0; i <= 20; i++) pt(i / 2, eq + (t0 - eq) * math.exp(-(i / 2) / tau))];
    c.drawPath(sciSmoothPath(curve(hot0)), sciStroke(kSciHot, 3));
    c.drawPath(sciSmoothPath(curve(cold0)), sciStroke(kSciCold, 3));
    sciText(c, mix ? '80 °C 물' : '70 °C 물(작은 비커)', pt(mix ? 2.6 : 3.0, mix ? 72 : 52), size: 11, color: kSciHot);
    sciText(c, mix ? '20 °C 물' : '10 °C 물(큰 비커)', pt(mix ? 2.6 : 3.0, mix ? 28 : 12), size: 11, color: kSciCold);
    c.drawLine(pt(7, eq), pt(10, eq), sciStroke(_acc, 1.2));
    sciPill(c, '열평형 ${eq.round()} °C', pt(8.4, eq + 14), _acc, size: 11);
  }

  @override
  bool shouldRepaint(covariant _GraphPainter o) => o.mix != mix;
}

/// 섞기 전 두 비커(물 높이 = 질량)와 섞은 비커(?).
class _MixPainter extends CustomPainter {
  const _MixPainter(this.t1, this.m1, this.t2, this.m2);
  final int t1, m1, t2, m2;
  @override
  void paint(Canvas c, Size s) {
    void beaker(double x, int temp, int mass, String? q) {
      const bw = 80.0, bh = 120.0, bottom = 170.0;
      final lv = bh * (mass / 400).clamp(.15, 1.0);
      c.drawRect(Rect.fromLTRB(x, bottom - lv, x + bw, bottom), sciFill(q == null ? _tempColor(temp.toDouble()).withValues(alpha: .35) : _water.withValues(alpha: .25)));
      c.drawPath(Path()..moveTo(x, bottom - bh)..lineTo(x, bottom)..lineTo(x + bw, bottom)..lineTo(x + bw, bottom - bh), sciStroke(kSciSoft, 2));
      sciText(c, q ?? '$temp °C', Offset(x + bw / 2, bottom - lv / 2), size: 15, color: kSciInk, w: FontWeight.w900);
      sciText(c, q == null ? '$mass g' : '${m1 + m2} g', Offset(x + bw / 2, bottom + 18), size: 13, color: kSciSoft);
    }

    beaker(30, t1, m1, null);
    sciText(c, '+', const Offset(135, 120), size: 26, color: kSciInk);
    beaker(160, t2, m2, null);
    sciArrow(c, const Offset(250, 120), const Offset(282, 120), _acc, w: 3);
    beaker(292, 0, m1 + m2, '? °C');
    sciText(c, '열이 밖으로 빠져나가지 않는다고 해요', const Offset(200, 214), size: 12, color: kSciSoft);
  }

  @override
  bool shouldRepaint(covariant _MixPainter o) => o.t1 != t1 || o.m1 != m1 || o.t2 != t2 || o.m2 != m2;
}

/// 쇠막대(구리/유리) 전도: 가열한 끝부터 촛농이 차례로 녹는다.
class _ConductPainter extends CustomPainter {
  const _ConductPainter(this.glass, this.t);
  final bool glass;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final reach = sciSeg(t, .05, 1) * (glass ? .3 : 1.05);
    const x0 = 60.0, x1 = 360.0, y = 120.0;
    final steps = 30;
    for (var i = 0; i < steps; i++) {
      final f = i / steps;
      final heat = (1 - (f / math.max(reach, .001))).clamp(0.0, 1.0) * (reach > 0 ? 1 : 0);
      final col = Color.lerp(glass ? const Color(0xFFCFE6EE) : const Color(0xFFC77D4A), kSciHot, heat * .85)!;
      c.drawRect(Rect.fromLTWH(sciLerp(x0, x1, f), y - 9, (x1 - x0) / steps + .5, 18), sciFill(col));
    }
    c.drawRect(const Rect.fromLTRB(x0, y - 9, x1, y + 9), sciStroke(kSciSoft, 1.2));
    _flame(c, const Offset(70, 170), t > 0 ? 1.2 : 0);
    for (var i = 0; i < 5; i++) {
      final f = (i + 1) / 6;
      final x = sciLerp(x0, x1, f);
      final melted = reach > f;
      if (melted) {
        c.drawOval(Rect.fromCenter(center: Offset(x, y + 26), width: 16, height: 6), sciFill(const Color(0xFFF2E6B8)));
      } else {
        c.drawCircle(Offset(x, y + 15), 6, sciFill(const Color(0xFFF2E6B8)));
        c.drawCircle(Offset(x, y + 15), 6, sciStroke(const Color(0xFFC9B26A), 1.2));
      }
      sciText(c, '${i + 1}', Offset(x, y + 44), size: 11, color: kSciSoft);
    }
    sciPill(c, glass ? '유리 막대' : '구리 막대', const Offset(200, 50), _acc, size: 12);
    if (t >= .98) {
      sciText(c, glass ? '유리는 열을 잘 전도하지 않아 가까운 것만 녹아요' : '가까운 촛농부터 차례로 녹았어요', const Offset(200, 222), size: 12, color: _acc);
    }
  }

  @override
  bool shouldRepaint(covariant _ConductPainter o) => o.t != t || o.glass != glass;
}

/// 방 안 대류: 난로(아래) 또는 에어컨(위)과 공기 순환.
class _ConvectPainter extends CustomPainter {
  const _ConvectPainter(this.ac, this.t);
  final bool ac;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    const room = Rect.fromLTWH(50, 20, 300, 200);
    sciBox(c, room, const Color(0xFFF8F6F0), line: kSciSoft, radius: 6);
    if (ac) {
      sciBox(c, const Rect.fromLTWH(60, 30, 70, 22), const Color(0xFFE3F0FA), line: kSciCold, radius: 5);
      sciText(c, '에어컨', const Offset(95, 41), size: 11, color: kSciCold);
    } else {
      sciBox(c, const Rect.fromLTWH(62, 178, 50, 36), const Color(0xFFFFE1D2), line: kSciHot, radius: 5);
      sciText(c, '난로', const Offset(87, 196), size: 11, color: kSciHot);
    }
    final on = t > 0;
    if (!on) {
      sciText(c, '공기가 고르게 머물러 있어요', room.center, size: 12, color: kSciSoft);
      return;
    }
    // 순환 고리(난로: 왼쪽 위로 → 오른쪽 아래로, 에어컨: 왼쪽 아래로 → 오른쪽 위로)
    final loop = <Offset>[
      const Offset(90, 170), const Offset(90, 90), const Offset(130, 55), const Offset(220, 50), const Offset(300, 70),
      const Offset(320, 130), const Offset(300, 190), const Offset(200, 200), const Offset(120, 195), const Offset(90, 170),
    ];
    final pts = ac ? loop.reversed.toList() : loop;
    final path = sciSmoothPath(pts);
    c.drawPath(path, sciStroke(kSciSoft.withValues(alpha: .4), 1.5));
    final metric = path.computeMetrics().first;
    for (var i = 0; i < 8; i++) {
      final f = (i / 8 + t * .6) % 1.0;
      final tg = metric.getTangentForOffset(metric.length * f)!;
      // 난로: 출발(왼쪽 아래)에서 뜨겁고 돌아올수록 식음. 에어컨: 출발(왼쪽 위)에서 차갑고 돌수록 데워짐.
      final col = ac ? Color.lerp(kSciCold, kSciWarm, f)! : Color.lerp(kSciHot, kSciCold, f)!;
      sciArrow(c, tg.position - tg.vector * 9, tg.position + tg.vector * 9, col, w: 3);
    }
    sciText(c, ac ? '찬 공기가 내려가고 데워진 공기가 올라가요' : '데워진 공기는 올라가고 찬 공기는 내려와요', const Offset(200, 236), size: 12, color: _acc);
  }

  @override
  bool shouldRepaint(covariant _ConvectPainter o) => o.t != t || o.ac != ac;
}

/// 햇볕(복사) 아래 검은 캔과 흰 캔.
class _RadiatePainter extends CustomPainter {
  const _RadiatePainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(sciSeg(t, .05, 1));
    sciSunAt(c, const Offset(60, 50), 22);
    if (t > 0) {
      for (final to in [const Offset(170, 120), const Offset(290, 120)]) {
        final from = const Offset(84, 66);
        final pts = <Offset>[for (var i = 0; i <= 12; i++) sciOlerp(from, to, i / 12) + Offset(0, 5 * math.sin(i * 1.6 + t * 20))];
        c.drawPath(sciSmoothPath(pts), sciStroke(kSciSun, 2.2));
      }
    }
    for (final (x, black) in [(170.0, true), (290.0, false)]) {
      final r = Rect.fromCenter(center: Offset(x, 170), width: 56, height: 80);
      sciBox(c, r, black ? const Color(0xFF2E2E2E) : Colors.white, line: kSciSoft, radius: 8);
      final temp = 20 + (black ? 16 : 6) * k;
      sciPill(c, '${temp.round()} °C', Offset(x + 54, 150), _tempColor(temp), size: 12);
      sciText(c, black ? '검은 캔' : '흰 캔', Offset(x, 224), size: 12, color: kSciInk);
    }
    if (t >= .98) sciText(c, '검은색이 더 많이 흡수해요', const Offset(240, 30), size: 13, color: _acc);
  }

  @override
  bool shouldRepaint(covariant _RadiatePainter o) => o.t != t;
}

/// 20분 뒤 세 컵의 온도(처음 80 °C).
class _InsulatePainter extends CustomPainter {
  const _InsulatePainter();
  @override
  void paint(Canvas c, Size s) {
    const base = 210.0;
    double y(double temp) => base - (temp - 40) / 50 * 170;
    c.drawLine(const Offset(50, base), const Offset(370, base), sciStroke(kSciInk, 1.4));
    c.drawLine(Offset(50, y(80)), Offset(370, y(80)), sciStroke(kSciHot.withValues(alpha: .5), 1.4));
    sciText(c, '처음 80 °C', Offset(330, y(80) - 10), size: 11, color: kSciHot);
    final data = [('신문지', 70.0), ('스타이로폼', 76.0), ('없음', 62.0)];
    for (var i = 0; i < 3; i++) {
      final x = 90.0 + i * 100;
      final (name, temp) = data[i];
      sciBox(c, Rect.fromLTRB(x, y(temp), x + 56, base), _tempColor(temp).withValues(alpha: .7), radius: 4);
      sciText(c, '${temp.round()} °C', Offset(x + 28, y(temp) - 12), size: 12, color: kSciInk);
      sciText(c, name, Offset(x + 28, base + 16), size: 12, color: kSciInk);
    }
    sciText(c, '(세로축 40 °C부터)', const Offset(90, 16), size: 10, color: kSciSoft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 보온병 단면.
class _BottlePainter extends CustomPainter {
  const _BottlePainter();
  @override
  void paint(Canvas c, Size s) {
    sciBox(c, const Rect.fromLTWH(110, 40, 120, 190), const Color(0xFFDDE3EA), line: kSciSoft, radius: 18);
    sciBox(c, const Rect.fromLTWH(122, 52, 96, 166), Colors.white, radius: 14);
    sciBox(c, const Rect.fromLTWH(130, 60, 80, 150), const Color(0xFFD7DCE3), line: const Color(0xFF9AA3AE), radius: 12, w: 3);
    sciBox(c, const Rect.fromLTWH(134, 80, 72, 126), kSciHot.withValues(alpha: .35), radius: 10);
    sciBox(c, const Rect.fromLTWH(140, 26, 60, 34), const Color(0xFF8A6A3A), radius: 6);
    void label(String s, Offset from, Offset to) {
      c.drawLine(from, to, sciStroke(kSciSoft, 1.2));
      sciText(c, s, to + const Offset(70, 0), size: 12, color: kSciInk, maxW: 150);
    }

    label('마개: 전도 줄임', const Offset(200, 40), const Offset(250, 40));
    label('진공 층: 전도 · 대류 막음', const Offset(225, 120), const Offset(250, 100));
    label('은색 벽: 복사 반사', const Offset(210, 160), const Offset(250, 160));
    sciText(c, '뜨거운 물', const Offset(170, 150), size: 12, color: kSciInk);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 같은 가열 장치로 물 · 식용유(각 200 g) 4분 가열.
class _HeatLabPainter extends CustomPainter {
  const _HeatLabPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciSeg(t, .05, 1);
    for (final (x, oil) in [(90.0, false), (250.0, true)]) {
      final temp = 20 + (oil ? 40 : 20) * k;
      c.drawRect(Rect.fromLTWH(x, 120, 80, 70), sciFill((oil ? _oil : _water).withValues(alpha: .45)));
      c.drawPath(Path()..moveTo(x, 90)..lineTo(x, 190)..lineTo(x + 80, 190)..lineTo(x + 80, 90), sciStroke(kSciSoft, 2));
      sciBox(c, Rect.fromLTWH(x - 6, 192, 92, 14), const Color(0xFF6B6B6B), radius: 3);
      if (t > 0) c.drawRect(Rect.fromLTWH(x + 6, 194, 68, 4), sciFill(kSciHot));
      _thermo(c, Offset(x + 112, 186), temp, h: 120);
      sciText(c, oil ? '식용유 200 g' : '물 200 g', Offset(x + 40, 224), size: 12, color: kSciInk);
    }
    sciPill(c, '가열 ${(4 * k).toStringAsFixed(k >= 1 ? 0 : 1)}분', const Offset(200, 20), _acc, size: 12);
  }

  @override
  bool shouldRepaint(covariant _HeatLabPainter o) => o.t != t;
}

/// 가열 시간-온도 그래프: 같은 불꽃 → 곧은 선(기울기 = 비열의 역수 경향).
class _HeatGraphPainter extends CustomPainter {
  const _HeatGraphPainter();
  @override
  void paint(Canvas c, Size s) {
    const o = Offset(60, 210);
    const w = 280.0, h = 170.0;
    Offset pt(double min, double temp) => o + Offset(min / 4 * w, -temp / 80 * h);
    c.drawLine(o, o + const Offset(w + 10, 0), sciStroke(kSciInk, 1.6));
    c.drawLine(o, o - const Offset(0, h + 6), sciStroke(kSciInk, 1.6));
    for (final temp in [20, 40, 60]) {
      c.drawLine(pt(0, temp.toDouble()), pt(4, temp.toDouble()), sciStroke(kSciSoft.withValues(alpha: .25), 1));
      sciText(c, '$temp', pt(0, temp.toDouble()) - const Offset(14, 0), size: 10, color: kSciSoft);
    }
    for (var m = 1; m <= 4; m++) {
      sciText(c, '$m', pt(m.toDouble(), 0) + const Offset(0, 12), size: 10, color: kSciSoft);
    }
    sciText(c, '시간(분)', o + const Offset(w - 10, 28), size: 11, color: kSciSoft);
    sciText(c, '온도(°C)', o - const Offset(-6, h + 14), size: 11, color: kSciSoft);
    c.drawLine(pt(0, 20), pt(4, 40), sciStroke(const Color(0xFF3F86C8), 3));
    c.drawLine(pt(0, 20), pt(4, 60), sciStroke(const Color(0xFFD08A1E), 3));
    sciText(c, '물 40 °C', pt(4, 40) + const Offset(30, 0), size: 12, color: const Color(0xFF3F86C8));
    sciText(c, '식용유 60 °C', pt(4, 60) + const Offset(36, 0), size: 12, color: const Color(0xFFD08A1E));
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 물질 1 kg을 10 °C 높이는 데 필요한 열량(kcal).
class _BarsPainter extends CustomPainter {
  const _BarsPainter();
  @override
  void paint(Canvas c, Size s) {
    const base = 205.0;
    final data = [('물', 10.0, _water), ('식용유', 5.0, _oil), ('모래', 2.0, const Color(0xFFD9C08A)), ('철', 1.0, _metal)];
    c.drawLine(const Offset(40, base), const Offset(370, base), sciStroke(kSciInk, 1.4));
    for (var i = 0; i < 4; i++) {
      final (name, q, col) = data[i];
      final x = 60.0 + i * 78;
      final top = base - q * 15;
      sciBox(c, Rect.fromLTRB(x, top, x + 50, base), col, radius: 4);
      sciText(c, i == 3 ? '약 ${q.round()} kcal' : '${q.round()} kcal', Offset(x + 25, top - 12), size: 12, color: kSciInk);
      sciText(c, name, Offset(x + 25, base + 16), size: 12, color: kSciInk);
    }
    sciText(c, '막대가 높을수록 비열이 커요', const Offset(200, 18), size: 12, color: _acc);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 해륙풍: 낮(해풍) · 밤(육풍).
class _BreezePainter extends CustomPainter {
  const _BreezePainter(this.night, this.t);
  final bool night;
  final double t;
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 250), sciFill(night ? const Color(0xFF243656) : const Color(0xFFE8F3FC)));
    c.drawRect(const Rect.fromLTWH(0, 190, 200, 60), sciFill(const Color(0xFFD9C08A)));
    c.drawRect(const Rect.fromLTWH(200, 196, 200, 54), sciFill(const Color(0xFF5B9BD5)));
    if (night) {
      c.drawCircle(const Offset(340, 40), 16, sciFill(const Color(0xFFF5F0D0)));
    } else {
      sciSunAt(c, const Offset(340, 40), 16);
    }
    final k = sciEase(sciSeg(t, .05, .7));
    final txt = night ? Colors.white : kSciInk;
    final landT = night ? 18 : 32, seaT = night ? 22 : 24;
    sciPill(c, '육지 $landT °C', const Offset(100, 222), landT > seaT ? kSciHot : kSciCold, size: 12, filled: true);
    sciPill(c, '바다 $seaT °C', const Offset(300, 226), seaT > landT ? kSciHot : kSciCold, size: 12, filled: true);
    if (t <= 0) {
      sciText(c, night ? '맑은 날 밤' : '맑은 날 낮', const Offset(200, 30), size: 13, color: txt);
      return;
    }
    // 순환 고리: 낮 = 육지에서 상승 → 위로 바다 쪽 → 바다에서 하강 → 아래로 육지 쪽.
    final day = <Offset>[const Offset(100, 175), const Offset(100, 90), const Offset(200, 70), const Offset(300, 90), const Offset(300, 175), const Offset(200, 180), const Offset(110, 178)];
    final pts = night ? [for (final p in day) Offset(400 - p.dx, p.dy)] : day;
    final path = sciSmoothPath(pts);
    final m = path.computeMetrics().first;
    final drawn = m.extractPath(0, m.length * k);
    c.drawPath(drawn, sciStroke(night ? Colors.white70 : kSciSoft, 2.4));
    if (k > .05) {
      final tg = m.getTangentForOffset(m.length * k)!;
      sciArrow(c, tg.position - tg.vector * 12, tg.position, night ? Colors.white : kSciInk, w: 2.4);
    }
    if (t >= .98) {
      sciPill(c, night ? '육풍: 육지 → 바다' : '해풍: 바다 → 육지', const Offset(200, 150), _acc, size: 13, filled: true);
    }
    sciText(c, night ? '육지가 빨리 식어 바다 위 공기가 올라가요' : '육지가 빨리 데워져 그 위 공기가 올라가요', const Offset(200, 30), size: 12, color: txt);
  }

  @override
  bool shouldRepaint(covariant _BreezePainter o) => o.t != t || o.night != night;
}

/// 금속 고리와 구슬: 가열한 구슬은 고리에 걸린다(크기 변화는 크게 그림).
class _RingPainter extends CustomPainter {
  const _RingPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final heat = sciEase(sciSeg(t, .05, .5));
    final move = sciEase(sciSeg(t, .55, .95));
    final r = 28 + 6 * heat;
    c.drawCircle(const Offset(290, 110), 32, sciStroke(_metal, 9));
    c.drawCircle(const Offset(290, 110), 32, sciStroke(const Color(0xFF8C939D), 1.2));
    c.drawLine(const Offset(290, 146), const Offset(290, 230), sciStroke(const Color(0xFF8C939D), 4));
    final stopX = 290 - 32 - r + 4;
    final x = sciLerp(110, heat > .5 ? stopX : 290, move);
    final col = Color.lerp(_metal, kSciHot, heat * .7)!;
    c.drawCircle(Offset(x, 110), r, sciFill(col));
    c.drawCircle(Offset(x, 110), r, sciStroke(const Color(0xFF8C939D), 1.2));
    if (t > 0 && t < .55) _flame(c, const Offset(110, 178), 1.1);
    sciText(c, '(크기 변화는 크게 그렸어요)', const Offset(110, 230), size: 10, color: kSciSoft);
    if (t >= .98) sciText(c, '부피가 커져 고리에 걸려요', const Offset(200, 24), size: 13, color: _acc);
  }

  @override
  bool shouldRepaint(covariant _RingPainter o) => o.t != t;
}

/// 바이메탈: 위 = 많이 늘어나는 금속, 아래 = 조금 늘어나는 금속. 가열하면 아래로 휘어 접점에서 떨어진다.
class _BimetalPainter extends CustomPainter {
  const _BimetalPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = sciEase(sciSeg(t, .05, .9));
    const x0 = 70.0, len = 260.0, y0 = 120.0;
    final kappa = .0018 * k; // 굽은 정도(1/px)
    List<Offset> layer(double off) => [
          for (var i = 0; i <= 16; i++)
            () {
              final sArc = len * i / 16;
              final th = sArc * kappa;
              final base = kappa == 0 ? Offset(x0 + sArc, y0) : Offset(x0 + math.sin(th) / kappa, y0 + (1 - math.cos(th)) / kappa);
              return base + Offset(-math.sin(th), math.cos(th)) * off;
            }()
        ];
    c.drawPath(sciSmoothPath(layer(-5)), sciStroke(const Color(0xFFD9442B), 9)..strokeCap = StrokeCap.butt);
    c.drawPath(sciSmoothPath(layer(5)), sciStroke(const Color(0xFF3F6FB5), 9)..strokeCap = StrokeCap.butt);
    sciBox(c, const Rect.fromLTWH(44, 96, 26, 48), const Color(0xFF6B6B6B), radius: 3);
    // 접점(위쪽 끝)
    sciBox(c, Rect.fromLTWH(x0 + len - 14, y0 - 30, 24, 20), const Color(0xFFD8B24A), radius: 3);
    sciText(c, '접점', Offset(x0 + len - 2, y0 - 42), size: 11, color: kSciSoft);
    sciText(c, '많이 늘어나는 금속', const Offset(140, 86), size: 11, color: const Color(0xFFD9442B));
    sciText(c, '조금 늘어나는 금속', const Offset(140, 160), size: 11, color: const Color(0xFF3F6FB5));
    if (t > 0 && t < .95) _flame(c, const Offset(200, 220), 1.1);
    sciPill(c, k < .15 ? '접점에 닿음 · 전기 흐름' : '접점에서 떨어짐 · 전기 끊김', const Offset(200, 30), k < .15 ? _acc : kSciHot, size: 12);
  }

  @override
  bool shouldRepaint(covariant _BimetalPainter o) => o.t != t;
}

/// 같은 온도만큼 가열할 때 고체 · 액체 · 기체의 팽창 경향(점선 = 처음).
class _StatesPainter extends CustomPainter {
  const _StatesPainter();
  @override
  void paint(Canvas c, Size s) {
    // 고체 막대
    sciBox(c, const Rect.fromLTWH(30, 110, 90, 22), _metal, radius: 3);
    c.drawRect(const Rect.fromLTWH(120, 110, 6, 22), sciFill(kSciHot.withValues(alpha: .6)));
    sciText(c, '고체: 아주 조금', const Offset(78, 160), size: 12, color: kSciInk);
    // 액체 관
    sciBox(c, const Rect.fromLTWH(186, 50, 16, 150), Colors.white, line: kSciSoft, radius: 8);
    c.drawRect(const Rect.fromLTWH(190, 120, 8, 76), sciFill(_water));
    c.drawRect(const Rect.fromLTWH(190, 92, 8, 28), sciFill(kSciHot.withValues(alpha: .6)));
    sciText(c, '액체: 중간', const Offset(194, 216), size: 12, color: kSciInk);
    // 기체 풍선
    final dash = sciStroke(kSciSoft, 1.4);
    c.drawCircle(const Offset(320, 110), 34, dash);
    c.drawCircle(const Offset(320, 110), 50, sciFill(kSciHot.withValues(alpha: .18)));
    c.drawCircle(const Offset(320, 110), 50, sciStroke(kSciHot, 2));
    sciText(c, '기체: 가장 많이', const Offset(320, 186), size: 12, color: kSciInk);
    sciText(c, '빨간 부분 = 가열해 늘어난 만큼(경향)', const Offset(200, 24), size: 12, color: _acc);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

/// 레일 이음매의 틈.
class _RailPainter extends CustomPainter {
  const _RailPainter();
  @override
  void paint(Canvas c, Size s) {
    for (final (x0, x1) in [(20.0, 192.0), (208.0, 380.0)]) {
      sciBox(c, Rect.fromLTRB(x0, 90, x1, 112), const Color(0xFF8C939D), radius: 2);
    }
    for (var i = 0; i < 7; i++) {
      sciBox(c, Rect.fromLTWH(30.0 + i * 54, 114, 30, 12), const Color(0xFF8A6A3A), radius: 2);
    }
    sciArrow(c, const Offset(200, 60), const Offset(200, 86), kSciHot, w: 2.4);
    sciText(c, '틈(여름에 늘어날 자리)', const Offset(200, 46), size: 12, color: kSciHot);
    sciText(c, '여름: 레일이 늘어나 틈이 좁아짐 · 겨울: 줄어들어 틈이 넓어짐', const Offset(200, 170), size: 12, color: kSciInk);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
