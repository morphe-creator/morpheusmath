/// 중사1-03 온대·냉대·한대·고산 기후와 주민 생활 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:tm_xxx:값 | 설명` 으로 부른다. [registerMidSocMs103Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(해를 따라 메마른 고기압과 편서풍대가 남북으로 오가는 모습 · 언 땅 위에 바로 지은 집과 기둥 위 집이 겨울을 나는 모습)은 짧은 애니메이션,
///   나머지(두 온대 도시 그래프 · 유럽의 산맥과 평야와 강 · 적도 바닷가와 고산 도시 · 연관관계)는 정지 그림(삽화)이다.
/// - 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다. 직접 해 보기는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다.
/// - 공용 그림판 [ElemFigureStage] 로 그려, 작은 화면에서도 이름표가 최소 크기 아래로 줄지 않는다.
///   연관 지도는 [ElemFigureStageAdaptive] 로 낮고 넓은 칸(가로 폰 · 큰 글씨)에서 넓은 배치를 쓴다.
/// (공용 틀 · 연관 지도 꼴은 중사2-01 ms201_figures.dart 와 같다 — batch/tool/mk_figs.py 로 만든다.)
library;

// ignore_for_file: unused_element, unused_import

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../math_style/mid_soc_geo.dart';
import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms103_devices.dart';

/// 사회① 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색, #2E6B4F).
final Color _acc = Color(midSocCourseAccent(1));

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _paper = Color(0xFFFFFDF8);
const _line = Color(0xFFD9CDB8);
const _sea = Color(0xFF3F7FB5);
const _seaSoft = Color(0xFFD6E8F5);
const _land = Color(0xFF9C7A4E);
const _landSoft = Color(0xFFEADCC2);
const _green = Color(0xFF5E8F4E);
const _warm = Color(0xFFC0562B);
const _cold = Color(0xFF2F6DB5);
const _ok = Color(0xFF2E7D4F);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSocMs103FigureNames = ['tm_shift', 'tm_frost', 'tm_two', 'tm_europe', 'tm_mount', 'tm_links', 'tm_chain', 'tm_contrast', 'tm_whatif'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs103Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('tm_shift', (c, f) => const _ShiftFigure());
  ElemExternalFigures.register('tm_frost', (c, f) => const _FrostFigure());
  ElemExternalFigures.register('tm_two', (c, f) => const _Still(painter: _TwoPainter()));
  ElemExternalFigures.register('tm_europe', (c, f) => const _Still(painter: _EuropePainter()));
  ElemExternalFigures.register('tm_mount', (c, f) => const _Still(painter: _MountPainter()));
  ElemExternalFigures.register('tm_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('tm_chain', (c, f) {
    final spec = ms103Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('tm-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('tm_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms103Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('tm_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms103WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('tm-do-$label'),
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
String? ms103FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms103FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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



void _box(Canvas c, Rect r, Color col, {bool solid = false, double radius = 10, double stroke = 2}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  c.drawRRect(rr, _fill(solid ? col : Colors.white));
  c.drawRRect(rr, _stroke(col, stroke));
}

/// 사람 하나(점 머리 + 몸).
void _person(Canvas c, Offset o, Color col, {double s = 1}) {
  c.drawCircle(o.translate(0, -7 * s), 4.2 * s, _fill(col));
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: o.translate(0, 3 * s), width: 9 * s, height: 11 * s), Radius.circular(3 * s)), _fill(col));
}

void _check(Canvas c, Offset o, Color col, {double s = 7}) {
  final p = Path()
    ..moveTo(o.dx - s, o.dy)
    ..lineTo(o.dx - s * .3, o.dy + s * .7)
    ..lineTo(o.dx + s, o.dy - s * .8);
  c.drawPath(p, _stroke(col, 2.6)..style = PaintingStyle.stroke);
}

// ───────────────────────── 계절 바꾸기: 고기압 · 편서풍대가 해를 따라 오감(움직임) ─────────────────────────

class _ShiftFigure extends StatefulWidget {
  const _ShiftFigure();
  @override
  State<_ShiftFigure> createState() => _ShiftFigureState();
}

class _ShiftFigureState extends State<_ShiftFigure> with SingleTickerProviderStateMixin, _OneShot<_ShiftFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4000);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _ShiftPainter(started ? t : 0),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '계절 바꾸기', done: finished, onTap: run))),
        ),
      );
}

class _ShiftPainter extends CustomPainter {
  _ShiftPainter(this.t);
  final double t;

  static double _y(double lat) => 236 - lat * 3;

  @override
  void paint(Canvas c, Size s) {
    final k = Curves.easeInOut.transform(t);
    final d = -4 + 12 * k; // 겨울(남쪽으로) → 여름(북쪽으로)
    final bands = <(double, double, Color, String)>[
      (-6 + d, 6 + d, _sea, '비구름 띠'),
      (22 + d, 37 + d, const Color(0xFFE0A800), '메마른 고기압'),
      (37 + d, 60 + d, _green, '편서풍 · 비'),
    ];
    c.save();
    c.clipRect(Rect.fromLTRB(120, _y(62), 300, _y(-2)));
    for (final (a, b, col, name) in bands) {
      final r = Rect.fromLTRB(120, _y(b), 300, _y(a));
      c.drawRect(r, _fill(col.withValues(alpha: .22)));
      c.drawLine(r.topLeft, r.topRight, _stroke(col.withValues(alpha: .6), 1));
      _text(c, name, Offset(250, (r.top + r.bottom) / 2), size: 11, color: col);
    }
    c.restore();
    for (final (lat, name) in [(0.0, '적도'), (30.0, '30도'), (60.0, '60도')]) {
      c.drawLine(Offset(110, _y(lat)), Offset(120, _y(lat)), _stroke(_soft, 1.4));
      _text(c, name, Offset(90, _y(lat)), size: 10.5, color: lat == 0 ? _warm : _soft);
    }
    // 지중해(북위 38도)
    const med = 38.0;
    final inHigh = med >= 22 + d && med < 37 + d;
    final p = Offset(160, _y(med));
    c.drawCircle(p, 7, _fill(_acc));
    c.drawCircle(p, 7, _stroke(Colors.white, 1.8));
    _pill(c, Rect.fromLTWH(20, p.dy - 12, 108, 24), inHigh ? const Color(0xFFB8860B) : _sea, inHigh ? '지중해 메마름' : '지중해 비', solid: !inHigh, size: 11);
    // 해
    final sunLat = -8 + 24 * k;
    c.drawCircle(Offset(336, _y(sunLat)), 12, _fill(const Color(0xFFF4C542)));
    _text(c, '해', Offset(360, _y(sunLat)), size: 11, color: _soft);
    _pill(c, const Rect.fromLTWH(316, 26, 72, 26), _ink, t < .5 ? '겨울' : '여름', size: 12);
    if (t >= .98) _pill(c, const Rect.fromLTWH(40, 224, 220, 26), _acc, '여름 고기압 · 겨울 편서풍 비', solid: true, size: 11);
  }

  @override
  bool shouldRepaint(covariant _ShiftPainter o) => o.t != t;
}

// ───────────────────────── 집 짓기: 언 땅 위 두 집(움직임) ─────────────────────────

class _FrostFigure extends StatefulWidget {
  const _FrostFigure();
  @override
  State<_FrostFigure> createState() => _FrostFigureState();
}

class _FrostFigureState extends State<_FrostFigure> with SingleTickerProviderStateMixin, _OneShot<_FrostFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3600);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _FrostPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '집 짓기', done: finished, onTap: run))),
        ),
      );
}

class _FrostPainter extends CustomPainter {
  _FrostPainter(this.t, {required this.started});
  final double t;
  final bool started;

  static const _ground = 170.0;

  void _house(Canvas c, Offset base, double tilt, {double w = 90, double h = 50}) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(tilt);
    final body = Rect.fromLTWH(-w / 2, -h, w, h);
    c.drawRect(body, _fill(const Color(0xFFF3E6CF)));
    c.drawRect(body, _stroke(_land, 2));
    final roof = Path()
      ..moveTo(-w / 2 - 6, -h)
      ..lineTo(0, -h - 26)
      ..lineTo(w / 2 + 6, -h)
      ..close();
    c.drawPath(roof, _fill(_warm.withValues(alpha: .75)));
    c.drawRect(Rect.fromLTWH(-12, -30, 24, 30), _fill(_land.withValues(alpha: .6)));
    c.restore();
  }

  @override
  void paint(Canvas c, Size s) {
    // 언 땅
    c.drawRect(const Rect.fromLTRB(10, _ground, 390, 250), _fill(const Color(0xFFDCEAF5)));
    for (var x = 20.0; x < 390; x += 24) {
      c.drawLine(Offset(x, _ground + 20), Offset(x + 8, _ground + 30), _stroke(_cold.withValues(alpha: .35), 1.2));
      c.drawLine(Offset(x + 10, _ground + 50), Offset(x + 18, _ground + 60), _stroke(_cold.withValues(alpha: .35), 1.2));
    }
    c.drawLine(const Offset(10, _ground), const Offset(390, _ground), _stroke(_soft, 1.6));
    _text(c, '일 년 내내 언 땅', const Offset(200, 246), size: 10.5, color: _cold);
    final go = started ? t : 0.0;
    // 왼쪽: 땅에 바로 지은 집 → 열이 땅을 녹임 → 기욺
    final melt = (go / .7).clamp(0.0, 1.0);
    if (melt > 0) {
      c.drawOval(Rect.fromCenter(center: const Offset(105, _ground + 8), width: 120 * melt, height: 44 * melt), _fill(_land.withValues(alpha: .55)));
      for (var i = 0; i < 3; i++) {
        final x = 80.0 + i * 25;
        _arrow(c, Offset(x, _ground - 6), Offset(x, _ground + 14), _warm, w: 1.8, head: 5);
      }
    }
    final tilt = ((go - .5) / .5).clamp(0.0, 1.0) * .14;
    _house(c, Offset(105, _ground + 6 * tilt / .14), tilt);
    _text(c, '땅에 바로 지은 집', const Offset(105, 196), size: 11.5, color: _ink);
    // 오른쪽: 기둥 위 집 → 바람이 열을 가져감
    for (final x in [255.0, 285.0, 315.0, 345.0]) {
      c.drawLine(Offset(x - 40 + 40, _ground), Offset(x - 40 + 40, _ground - 34), _stroke(_land, 4));
    }
    _house(c, const Offset(300, _ground - 34), 0);
    if (go > .3) {
      _arrow(c, const Offset(232, _ground - 16), const Offset(372, _ground - 16), _cold, w: 1.8, head: 6);
    }
    _text(c, '기둥 위에 지은 집', const Offset(300, 196), size: 11.5, color: _ink);
    if (started && t >= .98) {
      _pill(c, const Rect.fromLTWH(40, 210, 130, 24), _warm, '땅이 녹아 기울어요', solid: true, size: 11);
      _pill(c, const Rect.fromLTWH(236, 210, 128, 24), _cold, '언 땅이 그대로', solid: true, size: 11);
    }
  }

  @override
  bool shouldRepaint(covariant _FrostPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 두 온대 도시의 기후 그래프(삽화) ─────────────────────────

/// 연습용 지중해성 도시(로마 꼴) · 서안 해양성 도시(런던 꼴): 월 강수량(mm) · 월평균 기온(도). 어림한 깔끔한 수.
const _medRain = [80.0, 70.0, 60.0, 60.0, 40.0, 15.0, 10.0, 15.0, 60.0, 100.0, 110.0, 90.0];
const _medTemp = [8.0, 9.0, 11.0, 14.0, 18.0, 22.0, 25.0, 25.0, 22.0, 17.0, 12.0, 9.0];
const _wRain = [55.0, 40.0, 40.0, 45.0, 50.0, 45.0, 45.0, 50.0, 50.0, 65.0, 60.0, 55.0];
const _wTemp = [5.0, 5.0, 8.0, 10.0, 13.0, 16.0, 19.0, 18.0, 16.0, 12.0, 8.0, 6.0];

void _graph(Canvas c, Rect r, List<double> rain, List<double> temp, {bool left = true, bool right = true}) {
  c.drawRect(r, _fill(Colors.white));
  c.drawLine(r.bottomLeft, r.bottomRight, _stroke(_soft, 1.4));
  final bw = r.width / 12;
  double yRain(double mm) => r.bottom - mm / 150 * r.height;
  double yTemp(double d) => r.bottom - d / 30 * r.height;
  // 여름(6~8월) 칸 표시
  c.drawRect(Rect.fromLTRB(r.left + 5 * bw, r.top, r.left + 8 * bw, r.bottom), _fill(const Color(0xFFF4C542).withValues(alpha: .16)));
  for (var m = 0; m < 12; m++) {
    c.drawRect(Rect.fromLTRB(r.left + m * bw + bw * .18, yRain(rain[m]), r.left + (m + 1) * bw - bw * .18, r.bottom), _fill(_sea.withValues(alpha: .65)));
  }
  final path = Path();
  for (var m = 0; m < 12; m++) {
    final p = Offset(r.left + (m + .5) * bw, yTemp(temp[m]));
    if (m == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  c.drawPath(path, _stroke(_warm, 2.4));
  // 눈금: 왼쪽 강수량 0~150mm(50마다) · 오른쪽 기온 0~30℃(10마다) · 아래 달
  c.drawLine(r.bottomLeft, r.topLeft, _stroke(_sea.withValues(alpha: .7), 1.2));
  c.drawLine(r.bottomRight, r.topRight, _stroke(_warm.withValues(alpha: .7), 1.2));
  for (final mm in [0, 50, 100, 150]) {
    final y = yRain(mm.toDouble());
    c.drawLine(Offset(r.left - 4, y), Offset(r.left, y), _stroke(_sea, 1.2));
    if (left) _text(c, '$mm', Offset(r.left - 14, y), size: 8.5, color: _sea);
  }
  for (final d in [0, 10, 20, 30]) {
    final y = yTemp(d.toDouble());
    c.drawLine(Offset(r.right, y), Offset(r.right + 4, y), _stroke(_warm, 1.2));
    if (right) _text(c, '$d', Offset(r.right + 12, y), size: 8.5, color: _warm);
  }
  for (var m = 0; m <= 12; m++) {
    c.drawLine(Offset(r.left + m * bw, r.bottom), Offset(r.left + m * bw, r.bottom + 3), _stroke(_soft, 1));
  }
  if (left) _text(c, '(mm)', Offset(r.left - 10, r.top - 10), size: 8.5, color: _sea);
  if (right) _text(c, '(℃)', Offset(r.right + 10, r.top - 10), size: 8.5, color: _warm);
  _text(c, '1월', Offset(r.left + bw * .5, r.bottom + 10), size: 10.5, color: _soft);
  _text(c, '여름', Offset(r.left + 6.5 * bw, r.top + 10), size: 10.5, color: const Color(0xFFB8860B));
  _text(c, '12월', Offset(r.right - bw * .5, r.bottom + 10), size: 10.5, color: _soft);
}

class _TwoPainter extends CustomPainter {
  const _TwoPainter();

  @override
  void paint(Canvas c, Size s) {
    for (final (i, name, rain, temp) in [(0, '가 도시', _medRain, _medTemp), (1, '나 도시', _wRain, _wTemp)]) {
      final ox = 32.0 + i * 190;
      _text(c, name, Offset(ox + 76, 40), size: 13, color: _ink);
      _graph(c, Rect.fromLTWH(ox, 58, 148, 150), rain, temp, left: i == 0, right: i == 1);
    }
    _text(c, '막대 = 비(mm) · 꺾은선 = 기온(℃) · 노란 칸 = 여름 · 두 그래프 눈금 같음', const Offset(200, 240), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant _TwoPainter o) => false;
}

// ───────────────────────── 유럽의 산맥 · 평야 · 강(삽화, 어림한 윤곽) ─────────────────────────

const _eMain = <(double, double)>[
  (-1.5, 43.4), (3, 42.4), (4.5, 43.4), (7.5, 43.8), (8.8, 44.4), (12.3, 44.3), (13.7, 45.6), (16, 43.5), (19.5, 41.8), (20, 40),
  (23.5, 38), (24, 40.5), (26, 40.8), (32, 41), (32, 58), (28, 57), (21, 55.7), (14, 54), (10.8, 54), (10.5, 57.6), (8.2, 56.8),
  (8.6, 53.9), (4.8, 53), (2, 51), (-1.5, 49.7), (-4.6, 48.5), (-1.2, 46),
];
const _eIberia = <(double, double)>[(-9, 43.5), (-1.5, 43.4), (3, 42.3), (0, 39), (-2, 36.7), (-5.6, 36), (-9, 37), (-9.5, 39), (-8.8, 42)];
const _eItaly = <(double, double)>[(7.5, 44), (13.7, 45.6), (13.5, 44), (16, 41.8), (18.5, 40.2), (16.5, 39), (15.7, 38), (15.6, 40), (14, 41), (12.3, 41.7), (10.3, 43)];
const _eBritain = <(double, double)>[(-5.5, 50), (1.5, 51), (1.7, 52.8), (-0.2, 54), (-2, 55.8), (-3, 58.6), (-5, 58.6), (-6, 56.5), (-4.8, 54.8), (-3, 53.4), (-4.5, 52)];
const _eScand = <(double, double)>[(5, 58), (8, 58), (11, 59), (12.5, 56), (14.3, 55.5), (16.5, 57), (19, 59.5), (17.5, 61), (17.4, 62), (5, 62), (5, 60)];

class _EuropePainter extends CustomPainter {
  const _EuropePainter();

  static Offset _p(double lon, double lat) => Offset(40 + (lon + 10) * 6.5, 250 - (lat - 36) * 7.5);

  static Path _poly(List<(double, double)> pts) {
    final path = Path();
    for (var i = 0; i < pts.length; i++) {
      final p = _p(pts[i].$1, pts[i].$2);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  void _mountain(Canvas c, Offset o) {
    final tri = Path()
      ..moveTo(o.dx - 8, o.dy + 6)
      ..lineTo(o.dx, o.dy - 8)
      ..lineTo(o.dx + 8, o.dy + 6)
      ..close();
    c.drawPath(tri, _fill(_land));
    c.drawPath(Path()
      ..moveTo(o.dx - 3, o.dy - 3)
      ..lineTo(o.dx, o.dy - 8)
      ..lineTo(o.dx + 3, o.dy - 3)
      ..close(), _fill(Colors.white));
  }

  /// 실제 경위도(공용 mid_soc_geo · Natural Earth 단순화): 경도 −11~42 · 위도 35~61.
  static final _g = MsGeoProj(const Rect.fromLTWH(0, 0, 400, 260), lon0: -11, lon1: 42, lat0: 35, lat1: 61);

  @override
  void paint(Canvas c, Size s) {
    c.clipRect(const Rect.fromLTRB(0, 0, 400, 260));
    c.drawRect(const Rect.fromLTRB(0, 0, 400, 260), _fill(_seaSoft.withValues(alpha: .6)));
    final land = Path();
    for (final r in kMsGeoEurope) {
      land.addPath(_g.path(r)..close(), Offset.zero);
    }
    c.drawPath(land, _fill(_landSoft));
    // 북유럽 평야(북독일 · 폴란드 쪽 넓은 띠, 대략)
    c.save();
    c.clipPath(land);
    final plain = _g.path(const [(2.0, 51.0), (4.5, 53.2), (8.5, 54.0), (14.0, 54.3), (19.0, 54.6), (24.0, 56.0), (34.0, 56.0), (34.0, 51.5), (24.0, 51.0), (18.0, 50.6), (14.0, 51.0), (9.0, 51.6), (4.0, 50.4)])..close();
    c.drawPath(plain, _fill(_green.withValues(alpha: .32)));
    c.restore();
    c.drawPath(land, _stroke(_land, 1.1));
    // 산맥(실제 등줄기 위치)
    for (final (lon, lat) in const [(-0.6, 42.8), (1.6, 42.6)]) {
      _mountain(c, _g.at(lon, lat));
    }
    for (final (lon, lat) in const [(6.9, 45.4), (8.6, 46.3), (10.6, 46.6), (12.8, 47.0)]) {
      _mountain(c, _g.at(lon, lat));
    }
    // 라인강(알프스 → 북해, 가는 선)
    c.drawPath(_g.path(kMsGeoEuRivers['rhine']!), _stroke(_sea, 1.6));
    _text(c, '라인강', _g.at(11.2, 50.7), size: 11, color: _sea);
    _text(c, '알프스산맥', _g.at(11.4, 43.5), size: 11, color: _land);
    _text(c, '피레네산맥', _g.at(-3.6, 41.0), size: 11, color: _land);
    _text(c, '북유럽 평야', _g.at(22, 52.8), size: 11.5, color: _ok);
    _text(c, '북해', _g.at(3.2, 56.0), size: 10.5, color: _sea);
    _text(c, '대서양', _g.at(-7.8, 46.6), size: 10.5, color: _sea);
    _text(c, '지중해', _g.at(5.2, 39.4), size: 10.5, color: _sea);
    // 범례(오른쪽 위)
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(316, 32, 78, 82), const Radius.circular(8)), _fill(Colors.white.withValues(alpha: .92)));
    _mountain(c, const Offset(332, 50));
    _text(c, '산맥', const Offset(366, 50), size: 11, color: _ink);
    c.drawRect(const Rect.fromLTWH(324, 70, 16, 12), _fill(_green.withValues(alpha: .4)));
    _text(c, '평야', const Offset(366, 76), size: 11, color: _ink);
    c.drawLine(const Offset(324, 100), const Offset(340, 100), _stroke(_sea, 1.6));
    _text(c, '강', const Offset(366, 100), size: 11, color: _ink);
  }

  @override
  bool shouldRepaint(covariant _EuropePainter o) => false;
}

// ───────────────────────── 적도 바닷가와 고산 도시(삽화) ─────────────────────────

class _MountPainter extends CustomPainter {
  const _MountPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTRB(10, 214, 90, 250), _fill(_seaSoft));
    final hill = Path()
      ..moveTo(70, 250)
      ..lineTo(90, 214)
      ..quadraticBezierTo(170, 200, 230, 96)
      ..lineTo(330, 92)
      ..lineTo(390, 140)
      ..lineTo(390, 250)
      ..close();
    c.drawPath(hill, _fill(_landSoft));
    c.drawPath(hill, _stroke(_land, 1.8));
    // 바닷가 마을
    for (var i = 0; i < 3; i++) {
      c.drawRect(Rect.fromLTWH(92.0 + i * 14, 196.0 - i * 2, 11, 16 + i * 2.0), _fill(_soft.withValues(alpha: .7)));
    }
    _pill(c, const Rect.fromLTWH(20, 160, 120, 26), _warm, '해발 0m · 27도', solid: true, size: 11.5);
    // 고산 도시
    for (var i = 0; i < 5; i++) {
      c.drawRect(Rect.fromLTWH(246.0 + i * 15, 70.0 - (i % 2) * 6, 12, 22 + (i % 2) * 6.0), _fill(_acc.withValues(alpha: .75)));
    }
    _pill(c, const Rect.fromLTWH(232, 22, 132, 26), _acc, '해발 2,500m · ?도', solid: true, size: 11.5);
    _arrow(c, const Offset(130, 196), const Offset(214, 112), _cold, w: 2, head: 7);
    _text(c, '100m마다 0.6도 ↓', const Offset(120, 128), size: 11, color: _cold, maxW: 120);
    _text(c, '같은 위도(적도 부근)', const Offset(300, 200), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 160);
  }

  @override
  bool shouldRepaint(covariant _MountPainter o) => false;
}

// ───────────────────────── 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('위도 · 바다 · 높이', Offset(200, 130), Offset(316, 110), 1),
    ('두 온대', Offset(92, 72), Offset(226, 32), 1),
    ('유럽 땅 · 통합', Offset(308, 72), Offset(406, 32), 1),
    ('냉대 · 한대 · 극지방', Offset(92, 188), Offset(226, 188), 1),
    ('고산 기후', Offset(308, 188), Offset(406, 188), 1),
    ('중1 열대 · 건조 기후', Offset(200, 26), Offset(72, 110), 0),
    ('중1 지형과 인간', Offset(62, 130), Offset(566, 46), 2),
    ('중1 도시화 · 도시 문제', Offset(338, 130), Offset(566, 110), 2),
    ('고등 세계지리', Offset(200, 234), Offset(566, 174), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (2, 6), (2, 7), (0, 8)];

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
