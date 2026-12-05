/// 중사1-10 도시화와 도시 문제, 자원의 분포와 갈등 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:ur_xxx:값 | 설명` 으로 부른다. [registerMidSocMs110Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(촌락 사람들이 도시로 옮겨 가는 이촌향도 · 원유를 실은 배가 오는 뱃길)은 짧은 애니메이션,
///   나머지(곡물 자급 막대 · 지속 가능한 도시 · 도시 재생 · 산비탈 마을 · 석유 지도 · 심화 그림 · 연관관계)는 정지 그림(삽화)이다.
///   움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다.
/// - 직접 해 보기(사람 모이기 · 유조선 출발)는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다(사람 대신 점 · 집 · 배).
/// - 공용 그림판 [ElemFigureStage] 로 그려, 작은 화면에서도 이름표가 최소 크기 아래로 줄지 않는다.
///   연관 지도는 [ElemFigureStageAdaptive] 로 낮고 넓은 칸(가로 폰 · 큰 글씨)에서 넓은 배치를 쓴다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../math_style/mid_soc_geo.dart';
import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms110_devices.dart';

/// 사회① 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색).
final Color _acc = Color(midSocCourseAccent(1));

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _line = Color(0xFFD9CDB8);

const _cCity = Color(0xFF5A6B7D);
const _cVillage = Color(0xFF7A8F4E);
const _cPeople = Color(0xFFC0562B);
const _cOil = Color(0xFF7A4E2D);
const _cSea = Color(0xFFDCEBF5);
const _cLand = Color(0xFFE9E1C9);
const _cLandLine = Color(0xFF9C8B6A);
const _cGreen = Color(0xFF3F8F4F);
const _cSun = Color(0xFFE0A21B);
const _cGrain = Color(0xFFC79A3A);
const _cWarn = Color(0xFFB5432E);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSocMs110FigureNames = [
  'ur_move', 'ur_ship', 'ur_food', 'ur_green', 'ur_regen', 'ur_slum', 'ur_oilmap', 'ur_inner', 'ur_curve', 'ur_links',
  'ur_chain', 'ur_contrast', 'ur_whatif',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs110Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('ur_move', (c, f) => const _MoveFigure());
  ElemExternalFigures.register('ur_ship', (c, f) => const _ShipFigure());
  ElemExternalFigures.register('ur_food', (c, f) => const _Still(painter: _FoodPainter()));
  ElemExternalFigures.register('ur_green', (c, f) => const _Still(painter: _GreenPainter()));
  ElemExternalFigures.register('ur_regen', (c, f) => const _Still(painter: _RegenPainter()));
  ElemExternalFigures.register('ur_slum', (c, f) => const _Still(painter: _SlumPainter()));
  ElemExternalFigures.register('ur_oilmap', (c, f) => _Still(painter: _OilMapPainter(int.tryParse(_arg(f, 0, '2')) ?? 2)));
  ElemExternalFigures.register('ur_inner', (c, f) => const _Still(painter: _InnerPainter()));
  ElemExternalFigures.register('ur_curve', (c, f) => const _Still(painter: _CurvePainter()));
  ElemExternalFigures.register('ur_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('ur_chain', (c, f) {
    final spec = ms110Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('ur-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('ur_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms110Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('ur_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms110WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 400 × 260 설계 칸(공용 [ElemFigureStage]: 작은 화면에서 이름표 최소 크기 · 단추 키움).
Widget _stage(CustomPainter p, {Widget? overlay}) => ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 그림 안 「직접 해 보기」 단추.
class _DoButton extends StatelessWidget {
  const _DoButton({required this.label, required this.onTap, this.done = false});
  final String label;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) => _build(ElemFigureBoost.of(context));

  Widget _build(double k) => FilledButton.icon(
        key: ValueKey('ur-do-$label'),
        style: FilledButton.styleFrom(
          backgroundColor: done ? const Color(0xFFE5F4EC) : _acc,
          foregroundColor: done ? const Color(0xFF1B5E20) : Colors.white,
          minimumSize: Size(0, 40 * k),
          padding: EdgeInsets.symmetric(horizontal: 14 * k),
          shape: const StadiumBorder(),
        ),
        onPressed: onTap,
        icon: Icon(done ? Icons.replay_rounded : Icons.touch_app_rounded, size: 18 * k),
        label: Text(done ? '처음부터' : label, style: TextStyle(fontFamilyFallback: AppTypography.fontFallback, fontSize: 15 * k, fontWeight: FontWeight.w900)),
      );
}

/// 단추 하나로 한 번 움직이는 그림의 공통 상태(움직임 줄이기면 곧바로 끝 모습).
mixin _OneShot<T extends StatefulWidget> on State<T>, SingleTickerProviderStateMixin<T> {
  late final AnimationController ctl = AnimationController(vsync: this, duration: duration);
  bool started = false;
  Duration get duration;

  double get t => Curves.easeInOut.transform(ctl.value);
  bool get finished => started && ctl.value >= 1;

  void run() {
    if (started) {
      setState(() => started = false);
      ctl.value = 0;
      return;
    }
    setState(() => started = true);
    if (ElemPageMotion.off(context)) {
      ctl.value = 1;
    } else {
      ctl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }
}

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

/// 그림 안 글꼴: 앱에서는 null(앱 기본 글꼴 + 대체 글꼴). 시험 · 미리보기만 한글 글꼴 이름을 넣는다.
String? ms110FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms110FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

void _arrow(Canvas c, Offset a, Offset b, Color col, {double w = 2.6, double head = 8}) {
  c.drawLine(a, b, _stroke(col, w));
  final d = (b - a);
  final n = d / d.distance;
  final p = Offset(-n.dy, n.dx);
  final path = Path()
    ..moveTo(b.dx, b.dy)
    ..lineTo(b.dx - n.dx * head + p.dx * head * .55, b.dy - n.dy * head + p.dy * head * .55)
    ..lineTo(b.dx - n.dx * head - p.dx * head * .55, b.dy - n.dy * head - p.dy * head * .55)
    ..close();
  c.drawPath(path, _fill(col));
}

void _pill(Canvas c, Rect r, Color col, String s, {bool solid = false, double size = 13}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, 2));
  _text(c, s, r.center, size: size, color: solid ? Colors.white : col, maxW: r.width - 6);
}


Offset _lerp(Offset a, Offset b, double t) => Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);

void _house(Canvas c, Offset base, double w, Color body, {Color roof = const Color(0xFF9C5B3B), bool empty = false}) {
  final h = w * .8;
  final r = Rect.fromLTWH(base.dx - w / 2, base.dy - h, w, h);
  c.drawRect(r, _fill(body));
  c.drawRect(r, _stroke(_cLandLine, 1));
  final roofP = Path()
    ..moveTo(r.left - 3, r.top)
    ..lineTo(r.center.dx, r.top - w * .5)
    ..lineTo(r.right + 3, r.top)
    ..close();
  c.drawPath(roofP, _fill(roof));
  final win = Rect.fromCenter(center: r.center.translate(0, -2), width: w * .34, height: h * .34);
  c.drawRect(win, _fill(empty ? const Color(0xFF8A8A8A) : const Color(0xFFFFF3C4)));
  if (empty) {
    c.drawLine(win.topLeft, win.bottomRight, _stroke(_ink, 1.2));
    c.drawLine(win.topRight, win.bottomLeft, _stroke(_ink, 1.2));
  }
}

void _tower(Canvas c, Rect r, Color col, {bool solar = false}) {
  c.drawRect(r, _fill(col));
  c.drawRect(r, _stroke(const Color(0xFF3F4A55), 1));
  for (var y = r.top + 8; y < r.bottom - 6; y += 12) {
    for (var x = r.left + 5; x < r.right - 6; x += 10) {
      c.drawRect(Rect.fromLTWH(x, y, 5, 6), _fill(const Color(0xFFE8EEF4)));
    }
  }
  if (solar) {
    final p = Rect.fromLTWH(r.left + 2, r.top - 7, r.width - 4, 6);
    c.drawRect(p, _fill(const Color(0xFF2F4F8F)));
    c.drawLine(p.topCenter, p.bottomCenter, _stroke(Colors.white, .8));
  }
}

void _tree(Canvas c, Offset base, double s) {
  c.drawRect(Rect.fromLTWH(base.dx - s * .12, base.dy - s * .7, s * .24, s * .7), _fill(const Color(0xFF7B5A3A)));
  c.drawCircle(Offset(base.dx, base.dy - s * .95), s * .5, _fill(_cGreen));
}

// 예전 간략 지도용(지금은 실제 경위도 지도). 남겨 둠.
// ignore: unused_element
void _blob(Canvas c, Rect r, {Color fill = _cLand, double radius = 22}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  c.drawRRect(rr, _fill(fill));
  c.drawRRect(rr, _stroke(_cLandLine, 1.4));
}

void _drop(Canvas c, Offset o, double s, Color col) {
  final p = Path()
    ..moveTo(o.dx, o.dy - s)
    ..quadraticBezierTo(o.dx + s * .9, o.dy + s * .1, o.dx, o.dy + s * .7)
    ..quadraticBezierTo(o.dx - s * .9, o.dy + s * .1, o.dx, o.dy - s)
    ..close();
  c.drawPath(p, _fill(col));
}

// ───────────────────────── 사람 모이기(이촌향도, 움직임) ─────────────────────────

class _MoveFigure extends StatefulWidget {
  const _MoveFigure();
  @override
  State<_MoveFigure> createState() => _MoveFigureState();
}

class _MoveFigureState extends State<_MoveFigure> with SingleTickerProviderStateMixin, _OneShot<_MoveFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _MovePainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '사람 모이기', done: finished, onTap: run))),
        ),
      );
}

/// 도시에 사는 인구 비율(대략): 1960년 약 40% → 1980년 약 70% → 지금 90% 넘게.
const ms110UrbanSteps = <(String, double)>[('1960년', .40), ('1980년', .70), ('지금', .92)];

class _MovePainter extends CustomPainter {
  _MovePainter(this.t, {required this.started});
  final double t;
  final bool started;

  static const _village = Rect.fromLTWH(8, 60, 136, 128);
  static const _city = Rect.fromLTWH(256, 60, 136, 128);

  @override
  void paint(Canvas c, Size s) {
    // 위쪽 56칸은 「사람 모이기」 단추 자리.
    for (final (r, col, name) in [(_village, _cVillage, '촌락'), (_city, _cCity, '도시')]) {
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _fill(_paper));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _stroke(col, 2));
      _text(c, name, Offset(r.center.dx, r.top + 14), size: 13.5, color: col);
    }
    // 촌락: 논밭과 집
    c.drawRect(Rect.fromLTWH(_village.left + 8, _village.bottom - 34, _village.width - 16, 26), _fill(const Color(0xFFDCE8B8)));
    for (var i = 0; i < 3; i++) {
      _house(c, Offset(_village.left + 30 + i * 38.0, _village.bottom - 40), 22, const Color(0xFFF3E6CC));
    }
    // 도시: 빌딩 · 공장(일자리)
    for (var i = 0; i < 4; i++) {
      final h = 46.0 + (i % 2) * 26;
      _tower(c, Rect.fromLTWH(_city.left + 10 + i * 30.0, _city.bottom - 10 - h, 24, h), const Color(0xFFB9C4CF));
    }
    _pill(c, Rect.fromLTWH(_city.left + 20, _city.top + 26, 96, 22), _cCity, '일자리 · 학교', size: 11);
    // 가운데 화살표
    _arrow(c, const Offset(152, 124), const Offset(248, 124), _cPeople, w: 3, head: 10);
    _text(c, '이촌향도', const Offset(200, 108), size: 12.5, color: _cPeople);
    // 사람(점) 12명 — 차례로 도시로
    const n = 12;
    for (var i = 0; i < n; i++) {
      final from = Offset(_village.left + 22 + (i % 6) * 18.0, _village.top + 42 + (i ~/ 6) * 16.0);
      final to = Offset(_city.left + 22 + (i % 6) * 18.0, _city.top + 56 + (i ~/ 6) * 12.0);
      final start = i / n * .7;
      final k = started ? ((t - start) / .3).clamp(0.0, 1.0) : 0.0;
      final o = k <= 0 ? from : (k >= 1 ? to : _lerp(_lerp(from, const Offset(200, 140), k), _lerp(const Offset(200, 140), to, k), k));
      c.drawCircle(o, 4.2, _fill(_cPeople));
    }
    // 도시 인구 비율 막대
    final share = !started ? ms110UrbanSteps.first.$2 : (t < .5 ? _ease(.40, .70, t / .5) : _ease(.70, .92, (t - .5) / .5));
    final label = !started ? ms110UrbanSteps.first.$1 : (t < .34 ? '1960년' : (t < .8 ? '1980년' : '지금'));
    final pct = !started || t < .34 ? '약 40%' : (t < .8 ? '약 70%' : '90% 넘게');
    const bar = Rect.fromLTWH(96, 206, 290, 22);
    _text(c, '도시 인구 비율', const Offset(48, 217), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 92);
    c.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(11)), _fill(const Color(0xFFEDE5D6)));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(bar.left, bar.top, bar.width * share, bar.height), const Radius.circular(11)), _fill(_acc));
    _text(c, '$label · $pct', Offset(bar.left + bar.width * share / 2, bar.center.dy), size: 12, color: Colors.white, maxW: bar.width * share - 8);
    _text(c, '대략의 비율이에요', const Offset(330, 244), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 130);
  }

  static double _ease(double a, double b, double k) => a + (b - a) * Curves.easeOut.transform(k.clamp(0.0, 1.0));

  @override
  bool shouldRepaint(covariant _MovePainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 유조선 뱃길(움직임) ─────────────────────────

class _ShipFigure extends StatefulWidget {
  const _ShipFigure();
  @override
  State<_ShipFigure> createState() => _ShipFigureState();
}

class _ShipFigureState extends State<_ShipFigure> with SingleTickerProviderStateMixin, _OneShot<_ShipFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4800);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _ShipPainter(started ? t : 0, started: started),
          overlay: Positioned(right: 4, bottom: 2, child: _DoButton(label: '유조선 출발', done: finished, onTap: run)),
        ),
      );
}

/// 뱃길 마디(400 × 260 설계): 페르시아만 → 호르무즈 해협 → 인도양 → 말라카 해협 → 남중국해 → 우리나라.
/// 뱃길 지도(공용 mid_soc_geo · 실제 경위도): 경도 40~135 · 위도 −12~50.
final _shipG = MsGeoProj(const Rect.fromLTWH(2, 2, 396, 256), lon0: 40, lon1: 135, lat0: -12, lat1: 50);

/// 페르시아만 → 우리나라 뱃길(실제 경위도 둘레, 이름이 빈 마디는 땅을 피해 도는 점).
final ms110ShipRoute = <(String, Offset)>[
  for (final (n, lon, lat) in const [
    ('페르시아만', 51.0, 27.3), ('호르무즈 해협', 56.6, 26.4), ('', 62.0, 21.0), ('인도양', 78.5, 4.5), ('', 95.5, 6.2),
    ('말라카 해협', 100.2, 3.2), ('', 104.3, 1.3), ('남중국해', 114.0, 12.0), ('', 121.5, 21.0), ('', 125.0, 29.0), ('우리나라', 128.9, 34.9),
  ])
    (n, _shipG.at(lon, lat)),
];

class _ShipPainter extends CustomPainter {
  _ShipPainter(this.t, {required this.started});
  final double t;
  final bool started;

  @override
  void paint(Canvas c, Size s) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 396, 256), const Radius.circular(12)), _fill(_cSea));
    // 땅(실제 경위도 윤곽)
    c.save();
    c.clipRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 396, 256), const Radius.circular(12)));
    msGeoDrawWorld(c, _shipG, land: _cLand, coast: _cLandLine, sea: false);
    msGeoDrawKorea(c, _shipG, land: _cLand, coast: _cLandLine, sea: false, neighbors: false, borderRivers: false, islands: false, dokdo: false);
    c.restore();
    _text(c, '서남아시아', _shipG.at(44, 18.2), size: 11.5, color: _soft, maxW: 70);
    _text(c, '인도', _shipG.at(78, 21), size: 11, color: _soft);
    _text(c, '중국', _shipG.at(106, 33), size: 11, color: _soft);
    // 뱃길(점선)
    final pts = [for (final p in ms110ShipRoute) p.$2];
    for (var i = 0; i < pts.length - 1; i++) {
      final a = pts[i], b = pts[i + 1];
      final d = (b - a).distance;
      for (var k = 0.0; k < d; k += 9) {
        final p0 = _lerp(a, b, k / d), p1 = _lerp(a, b, math.min(1.0, (k + 4.5) / d));
        c.drawLine(p0, p1, _stroke(_cOil.withValues(alpha: .55), 2));
      }
    }
    // 마디 이름표
    final last = ms110ShipRoute.length - 1;
    for (var i = 0; i <= last; i++) {
      final (name, at) = ms110ShipRoute[i];
      if (name.isEmpty) continue;
      c.drawCircle(at, 4, _fill(i == 0 || i == last ? _cOil : Colors.white));
      c.drawCircle(at, 4, _stroke(_cOil, 1.6));
      final off = switch (name) {
        '페르시아만' => const Offset(-4, -15),
        '호르무즈 해협' => const Offset(30, 14),
        '인도양' => const Offset(0, 16),
        '말라카 해협' => const Offset(-6, 18),
        '남중국해' => const Offset(0, -15),
        _ => const Offset(0, -16),
      };
      _text(c, name, at + off, size: i == 0 || i == last ? 12.5 : 11.5, color: i == 0 || i == last ? _cOil : _ink, maxW: 90);
    }
    _drop(c, _shipG.at(47.6, 24.6), 8, _cOil);
    // 배
    final k = started ? t : 0.0;
    final seg = (k * (pts.length - 1)).clamp(0.0, pts.length - 1.0001);
    final i = seg.floor();
    final at = _lerp(pts[i], pts[i + 1], seg - i);
    final dir = pts[i + 1] - pts[i];
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(math.atan2(dir.dy, dir.dx));
    final hull = Path()
      ..moveTo(-13, -5)
      ..lineTo(10, -5)
      ..lineTo(15, 0)
      ..lineTo(10, 5)
      ..lineTo(-13, 5)
      ..close();
    c.drawPath(hull, _fill(_cOil));
    c.drawRect(const Rect.fromLTWH(-12, -3, 6, 6), _fill(Colors.white));
    c.restore();
    final say = !started ? '원유를 싣고 출발 전' : (k >= 1 ? '우리나라 정유 공장 항구 도착' : '바다를 건너는 중');
    _pill(c, const Rect.fromLTWH(8, 222, 190, 28), _cOil, say, size: 11.5, solid: started && k >= 1);
    _text(c, '실제 지도 · 뱃길은 대략', const Offset(84, 14), size: 10, color: _soft, w: FontWeight.w700, maxW: 160);
  }

  @override
  bool shouldRepaint(covariant _ShipPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 곡물 자급 막대 ─────────────────────────

/// (곡물, 국내에서 나는 비율(대략, 0~1), 이름표)
const ms110FoodBars = <(String, double, String)>[
  ('쌀', .98, '거의 다 국내'),
  ('콩', .30, '열에 셋쯤'),
  ('곡물 전체', .20, '다섯에 하나쯤'),
  ('옥수수', .04, '아주 조금'),
  ('밀', .02, '아주 조금'),
];

class _FoodPainter extends CustomPainter {
  const _FoodPainter();

  @override
  void paint(Canvas c, Size s) {
    const left = 96.0, right = 388.0, top = 30.0, rowH = 40.0;
    _text(c, '우리나라에서 나는 비율(대략)', const Offset(200, 12), size: 12.5, color: _soft, maxW: 300);
    for (final (x, v) in [(left, '0'), ((left + right) / 2, '50%'), (right, '100%')]) {
      c.drawLine(Offset(x, top), Offset(x, top + rowH * ms110FoodBars.length), _stroke(_line, 1));
      if (v != '50%') _text(c, v, Offset(x, top + rowH * ms110FoodBars.length + 10), size: 10.5, color: _soft, w: FontWeight.w700);
    }
    for (var i = 0; i < ms110FoodBars.length; i++) {
      final (name, v, label) = ms110FoodBars[i];
      final y = top + i * rowH + rowH / 2;
      final total = name == '곡물 전체';
      _text(c, name, Offset(48, y), size: total ? 12 : 13.5, color: total ? _acc : _ink, maxW: 88);
      final r = Rect.fromLTWH(left, y - 11, (right - left) * v, 22);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, y - 11, right - left, 22), const Radius.circular(8)), _fill(const Color(0xFFF1EADB)));
      c.drawRRect(RRect.fromRectAndRadius(r.width < 8 ? Rect.fromLTWH(left, y - 11, 8, 22) : r, const Radius.circular(8)), _fill(total ? _acc : _cGrain));
      final inside = v > .5;
      _text(c, label, inside ? Offset(left + r.width / 2, y) : Offset(math.max(left, r.right) + 52, y), size: 11.5, color: inside ? Colors.white : _soft, maxW: inside ? r.width - 8 : 100);
    }
    _text(c, '나머지는 외국에서 사 와요', const Offset(242, 246), size: 11, color: _cWarn, maxW: 180);
  }

  @override
  bool shouldRepaint(covariant _FoodPainter o) => false;
}

// ───────────────────────── 지속 가능한 도시(삽화) ─────────────────────────

class _GreenPainter extends CustomPainter {
  const _GreenPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 396, 256), const Radius.circular(12)), _fill(const Color(0xFFF4F8EE)));
    // 해
    c.drawCircle(const Offset(372, 30), 14, _fill(_cSun));
    for (var k = 0; k < 8; k++) {
      final a = k * math.pi / 4;
      c.drawLine(Offset(372 + math.cos(a) * 18, 30 + math.sin(a) * 18), Offset(372 + math.cos(a) * 24, 30 + math.sin(a) * 24), _stroke(_cSun, 2));
    }
    const ground = 182.0;
    // 지붕 태양광 건물
    for (var i = 0; i < 4; i++) {
      final h = 60.0 + (i % 2) * 30;
      _tower(c, Rect.fromLTWH(20 + i * 42.0, ground - h, 34, h), const Color(0xFFD7DEE4), solar: true);
    }
    // 공원 · 도시 숲
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(206, ground - 20, 180, 20), const Radius.circular(6)), _fill(const Color(0xFFCFE6B8)));
    for (var i = 0; i < 5; i++) {
      _tree(c, Offset(220 + i * 34.0, ground - 2), 26);
    }
    // 빗물 정원(움푹한 화단)
    c.drawOval(const Rect.fromLTWH(300, ground - 12, 56, 12), _fill(const Color(0xFF9CC3E0)));
    // 길: 노면 전차 · 자전거 도로
    c.drawRect(const Rect.fromLTWH(2, ground, 396, 30), _fill(const Color(0xFFBFC3C7)));
    c.drawLine(const Offset(2, ground + 8), const Offset(398, ground + 8), _stroke(const Color(0xFF6E737A), 1.6));
    c.drawLine(const Offset(2, ground + 14), const Offset(398, ground + 14), _stroke(const Color(0xFF6E737A), 1.6));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(60, ground - 6, 96, 20), const Radius.circular(6)), _fill(_acc));
    for (var i = 0; i < 4; i++) {
      c.drawRect(Rect.fromLTWH(68 + i * 22.0, ground - 2, 14, 8), _fill(const Color(0xFFE8F2EC)));
    }
    c.drawRect(const Rect.fromLTWH(2, ground + 30, 396, 12), _fill(const Color(0xFF7FB88A)));
    for (var i = 0; i < 3; i++) {
      final x = 250.0 + i * 46;
      c.drawCircle(Offset(x, ground + 36), 4, _stroke(_ink, 1.4));
      c.drawCircle(Offset(x + 12, ground + 36), 4, _stroke(_ink, 1.4));
      c.drawLine(Offset(x, ground + 36), Offset(x + 6, ground + 31), _stroke(_ink, 1.4));
      c.drawLine(Offset(x + 6, ground + 31), Offset(x + 12, ground + 36), _stroke(_ink, 1.4));
    }
    // 이름표
    _pill(c, const Rect.fromLTWH(14, 30, 112, 26), const Color(0xFF2F4F8F), '지붕 태양광', size: 12);
    _arrow(c, const Offset(70, 58), const Offset(70, 84), const Color(0xFF2F4F8F), w: 1.8, head: 6);
    _pill(c, const Rect.fromLTWH(212, 100, 110, 26), _cGreen, '도시 숲 · 공원', size: 12);
    _pill(c, const Rect.fromLTWH(296, 128, 96, 24), const Color(0xFF3F7FB0), '빗물 정원', size: 11.5);
    _pill(c, const Rect.fromLTWH(60, ground - 36, 96, 24), _acc, '노면 전차', size: 12, solid: true);
    _pill(c, const Rect.fromLTWH(130, 228, 104, 26), const Color(0xFF2E7D32), '자전거 도로', size: 12);
  }

  @override
  bool shouldRepaint(covariant _GreenPainter o) => false;
}

// ───────────────────────── 도시 재생(전 · 후 삽화) ─────────────────────────

class _RegenPainter extends CustomPainter {
  const _RegenPainter();

  @override
  void paint(Canvas c, Size s) {
    const a = Rect.fromLTWH(6, 8, 172, 244), b = Rect.fromLTWH(222, 8, 172, 244);
    for (final (r, col, name) in [(a, const Color(0xFF8A8A8A), '쇠퇴한 마을'), (b, _acc, '다시 살아난 마을')]) {
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _fill(_paper));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _stroke(col, 2));
      _text(c, name, Offset(r.center.dx, r.top + 16), size: 13.5, color: col);
    }
    // 산비탈 계단식 집
    for (final (r, alive) in [(a, false), (b, true)]) {
      const cols = [Color(0xFFF6C1A4), Color(0xFFA8D5E2), Color(0xFFF3E08A), Color(0xFFC8E0A8), Color(0xFFE2B8E0), Color(0xFFF6C1A4)];
      for (var row = 0; row < 3; row++) {
        for (var k = 0; k < 4; k++) {
          final x = r.left + 26 + k * 38.0 + row * 6;
          final y = r.bottom - 26 - row * 52.0 - k * 6;
          final idx = row * 4 + k;
          _house(c, Offset(x, y), 26, alive ? cols[idx % cols.length] : const Color(0xFFCFCBC4), roof: alive ? const Color(0xFFB0562E) : const Color(0xFF8E857A), empty: !alive && idx % 3 != 1);
        }
      }
      if (alive) {
        for (var i = 0; i < 6; i++) {
          c.drawCircle(Offset(r.left + 22 + i * 26.0, r.bottom - 10), 3.6, _fill(_cPeople));
        }
      }
    }
    _pill(c, Rect.fromLTWH(a.left + 18, a.top + 34, 136, 24), _cWarn, '빈집 · 빈 가게', size: 11.5);
    _pill(c, Rect.fromLTWH(b.left + 12, b.top + 34, 148, 24), _acc, '벽화 · 작은 전시관', size: 11.5);
    _arrow(c, const Offset(182, 130), const Offset(218, 130), _acc, w: 3, head: 9);
    _text(c, '도시\n재생', const Offset(200, 100), size: 11.5, color: _acc, maxW: 44);
  }

  @override
  bool shouldRepaint(covariant _RegenPainter o) => false;
}

// ───────────────────────── 대도시 변두리 산비탈 마을(삽화) ─────────────────────────

class _SlumPainter extends CustomPainter {
  const _SlumPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 396, 256), const Radius.circular(12)), _fill(const Color(0xFFF7F1E6)));
    // 도심 고층 건물(왼쪽 아래 평지)
    for (var i = 0; i < 4; i++) {
      final h = 80.0 + (i % 3) * 30;
      _tower(c, Rect.fromLTWH(14 + i * 30.0, 236 - h, 24, h), const Color(0xFFB9C4CF));
    }
    c.drawRect(const Rect.fromLTWH(2, 236, 396, 20), _fill(const Color(0xFFBFC3C7)));
    // 산비탈
    final hill = Path()
      ..moveTo(140, 236)
      ..quadraticBezierTo(250, 40, 398, 30)
      ..lineTo(398, 236)
      ..close();
    c.drawPath(hill, _fill(const Color(0xFFD8C7A2)));
    // 빽빽한 허름한 집
    final rnd = math.Random(7);
    for (var i = 0; i < 46; i++) {
      final x = 170 + rnd.nextDouble() * 218;
      final hillY = 236 - (x - 140) / 258 * 190;
      final y = hillY + 14 + rnd.nextDouble() * (236 - hillY - 18);
      final w = 12 + rnd.nextDouble() * 6;
      c.drawRect(Rect.fromLTWH(x - w / 2, y - w * .7, w, w * .7), _fill(const [Color(0xFFB8A58A), Color(0xFFA9B2B8), Color(0xFFC9A27A)][i % 3]));
      c.drawLine(Offset(x - w / 2 - 1, y - w * .7), Offset(x + w / 2 + 1, y - w * .7 - 2), _stroke(const Color(0xFF6E5E4A), 1.4));
    }
    _pill(c, const Rect.fromLTWH(10, 40, 120, 26), _cCity, '도심 고층 건물', size: 12);
    _pill(c, const Rect.fromLTWH(196, 56, 138, 26), _cWarn, '산비탈 허름한 집', size: 12);
    _pill(c, const Rect.fromLTWH(196, 92, 120, 26), const Color(0xFF3F7FB0), '상하수도 없음', size: 12);
    _pill(c, const Rect.fromLTWH(10, 76, 140, 26), _cPeople, '빠르게 늘어난 인구', size: 12);
  }

  @override
  bool shouldRepaint(covariant _SlumPainter o) => false;
}

// ───────────────────────── 석유가 묻힌 곳과 쓰는 곳(단계 그림) ─────────────────────────

class _OilMapPainter extends CustomPainter {
  _OilMapPainter(this.stage);

  /// 1: 묻힌 곳과 쓰는 곳 · 2: 사고파는 이동 화살표까지.
  final int stage;

  /// 세계 지도(공용 mid_soc_geo · 실제 경위도): 경도 −130~150 · 위도 −40~72.
  static final _g = MsGeoProj(const Rect.fromLTWH(2, 2, 396, 214), lon0: -130, lon1: 150, lat0: -40, lat1: 72);
  static final _gulf = _g.at(50.5, 27);
  static final _users = <(String, Offset)>[('동아시아', _g.at(118, 36)), ('유럽', _g.at(8, 50)), ('북아메리카', _g.at(-95, 40))];

  @override
  void paint(Canvas c, Size s) {
    final rr = RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 396, 256), const Radius.circular(12));
    c.drawRRect(rr, _fill(_cSea));
    c.save();
    c.clipRRect(rr);
    msGeoDrawWorld(c, _g, land: _cLand, coast: _cLandLine, sea: false);
    c.restore();
    // 묻힌 곳
    c.drawCircle(_gulf, 22, _fill(_cOil.withValues(alpha: .18)));
    _drop(c, _gulf, 11, _cOil);
    _pill(c, Rect.fromCenter(center: _gulf + const Offset(0, 40), width: 116, height: 24), _cOil, '석유가 묻힌 곳', size: 12, solid: true);
    _text(c, '페르시아만 둘레', _gulf + const Offset(0, 64), size: 11, color: _cOil, maxW: 110);
    // 쓰는 곳
    for (final (name, at) in _users) {
      c.drawRect(Rect.fromCenter(center: at.translate(0, 2), width: 18, height: 14), _fill(_cCity));
      c.drawRect(Rect.fromLTWH(at.dx + 4, at.dy - 14, 4, 10), _fill(_cCity));
      _text(c, name, at.translate(0, -24), size: 12, color: _cCity, maxW: 90);
    }
    _pill(c, const Rect.fromLTWH(10, 222, 150, 26), _cCity, '석유를 많이 쓰는 곳', size: 11.5);
    if (stage < 2) return;
    for (final (_, at) in _users) {
      final from = _gulf + (at - _gulf) / (at - _gulf).distance * 18;
      _arrow(c, from, at - (at - _gulf) / (at - _gulf).distance * 14, _cWarn, w: 2.6, head: 9);
    }
    _pill(c, const Rect.fromLTWH(232, 222, 160, 26), _cWarn, '사고팔기 · 확보 경쟁', size: 11.5, solid: true);
  }

  @override
  bool shouldRepaint(covariant _OilMapPainter o) => o.stage != stage;
}

// ───────────────────────── (심화) 도시 내부 구조 ─────────────────────────

class _InnerPainter extends CustomPainter {
  const _InnerPainter();

  @override
  void paint(Canvas c, Size s) {
    const o = Offset(130, 132);
    c.drawCircle(o, 118, _fill(const Color(0xFFD6EBC8)));
    c.drawCircle(o, 92, _fill(const Color(0xFFF6EBD3)));
    c.drawCircle(o, 34, _fill(const Color(0xFFCBD3DC)));
    for (final r in [118.0, 92.0, 34.0]) {
      c.drawCircle(o, r, _stroke(_cLandLine, 1.2));
    }
    for (final a in [-.7, 2.3]) {
      final p = o + Offset(math.cos(a) * 62, math.sin(a) * 62);
      c.drawCircle(p, 13, _fill(const Color(0xFFD9C6E6)));
      c.drawCircle(p, 13, _stroke(const Color(0xFF7A5C93), 1.2));
    }
    for (var i = 0; i < 4; i++) {
      _tower(c, Rect.fromLTWH(o.dx - 22 + i * 11.0, o.dy - 18 - (i % 2) * 8, 9, 30 + (i % 2) * 8), const Color(0xFF8FA0B2));
    }
    _text(c, '도심', o.translate(0, 22), size: 12, color: _ink);
    _text(c, '부도심', o + Offset(math.cos(-.7) * 62, math.sin(-.7) * 62 - 20), size: 11, color: const Color(0xFF7A5C93));
    _text(c, '주거 지역', o.translate(0, 70), size: 11.5, color: _soft);
    _text(c, '개발 제한 구역', o.translate(0, 106), size: 11, color: _cGreen, maxW: 110);
    // 오른쪽 설명
    _pill(c, const Rect.fromLTWH(262, 20, 132, 26), _acc, '심화과정', size: 12, solid: true);
    _arrow(c, const Offset(280, 70), const Offset(280, 214), _soft, w: 2.2, head: 8);
    _text(c, '접근성 · 땅값 높음', const Offset(340, 70), size: 11, color: _ink, maxW: 104);
    _text(c, '높은 빌딩 · 회사 본사', const Offset(340, 96), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 104);
    _text(c, '낮엔 붐비고 밤엔 텅 빔', const Offset(340, 128), size: 10.5, color: _cWarn, w: FontWeight.w700, maxW: 128);
    _text(c, '집 · 학교', const Offset(340, 166), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 104);
    _text(c, '접근성 · 땅값 낮음', const Offset(340, 212), size: 11, color: _ink, maxW: 104);
  }

  @override
  bool shouldRepaint(covariant _InnerPainter o) => false;
}

// ───────────────────────── (심화) 도시화 곡선 ─────────────────────────

class _CurvePainter extends CustomPainter {
  const _CurvePainter();

  @override
  void paint(Canvas c, Size s) {
    const l = 52.0, r = 388.0, top = 30.0, bot = 214.0;
    const zones = [('초기', l, 150.0, Color(0xFFF1EADB)), ('가속화', 150.0, 280.0, Color(0xFFF8E1D3)), ('종착', 280.0, r, Color(0xFFE3EEF0))];
    for (final (name, a, b, col) in zones) {
      c.drawRect(Rect.fromLTRB(a, top, b, bot), _fill(col));
      _text(c, name, Offset((a + b) / 2, top + 14), size: 12.5, color: _soft);
    }
    c.drawLine(const Offset(l, bot), const Offset(r, bot), _stroke(_ink, 1.6));
    c.drawLine(const Offset(l, bot), const Offset(l, top), _stroke(_ink, 1.6));
    final p = Path()..moveTo(l, bot - 12);
    for (var x = l; x <= r; x += 4) {
      final k = (x - l) / (r - l);
      final y = bot - 12 - (bot - top - 40) / (1 + math.exp(-11 * (k - .5)));
      p.lineTo(x, y);
    }
    c.drawPath(p, _stroke(_acc, 3));
    _text(c, '시간', const Offset(r - 14, bot + 14), size: 11, color: _soft);
    _text(c, '↑ 도시 인구 비율', const Offset(l + 44, top - 14), size: 11, color: _soft, maxW: 110);
    _text(c, '촌락 → 도시로 빠르게', const Offset(244, 192), size: 10.5, color: _cPeople, w: FontWeight.w700, maxW: 130);
    _text(c, '교외화 · 역도시화', const Offset(334, 116), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 100);
    _pill(c, const Rect.fromLTWH(60, 226, 92, 26), _acc, '심화과정', size: 12, solid: true);
  }

  @override
  bool shouldRepaint(covariant _CurvePainter o) => false;
}

// ───────────────────────── 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('도시와 자원 · 지속 가능한 지역', Offset(200, 130), Offset(316, 110), 1),
    ('도시화 · 도시 문제', Offset(92, 72), Offset(226, 32), 1),
    ('지속 가능한 도시', Offset(308, 72), Offset(406, 32), 1),
    ('식량 · 에너지 자원', Offset(92, 188), Offset(226, 188), 1),
    ('개발과 보존 · 지역 노력', Offset(308, 188), Offset(406, 188), 1),
    ('중1 인구 이동', Offset(200, 26), Offset(72, 72), 0),
    ('중1 자연재해 · 열섬', Offset(200, 234), Offset(72, 148), 0),
    ('중2 희소성 · 국제 거래', Offset(62, 130), Offset(566, 72), 2),
    ('고등 통합사회\n한국지리', Offset(338, 130), Offset(566, 148), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (1, 6), (3, 7), (0, 8)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .5), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final r = wide
          ? Rect.fromCenter(center: at(i), width: i == 0 ? 176 : (kind == 1 ? 166 : 140), height: 50)
          : Rect.fromCenter(center: at(i), width: i == 0 ? 150 : (kind == 1 ? 150 : 116), height: kind == 2 || i == 0 ? 44 : 34);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(wide ? 22 : 17)), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(wide ? 22 : 17)), _stroke(col, 2));
      // 넓은 배치: 키운 이름표가 1.2배까지 넓어져도 상자 안에 들게 폭을 미리 줄여 둔다.
      _text(c, name, at(i), size: wide ? 13 : (i == 0 ? 12.5 : 11.5), color: i == 0 ? Colors.white : col, maxW: wide ? (r.width - 12) / 1.2 : r.width - 10);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}
