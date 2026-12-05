/// 중사1-01 내가 사는 세계 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:wd_xxx:값 | 설명` 으로 부른다. [registerMidSocMs101Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(같은 햇빛이 적도와 고위도에서 퍼지는 넓이 · 서에서 동으로 도는 지구가 해를 만나는 차례)은 짧은 애니메이션,
///   나머지(영토 · 영해 · 영공 · 시차 문제의 표준 경선 · 지리 정보 세 겹 · 연관관계)는 정지 그림(삽화)이다.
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

import '../../math_style/mid_soc_math_style.dart' show midSocCourseAccent;
import 'ms101_devices.dart';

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
const kMidSocMs101FigureNames = ['wd_sun', 'wd_spin', 'wd_realm', 'wd_clock', 'wd_layers', 'wd_links', 'wd_chain', 'wd_contrast', 'wd_whatif', 'wd_globe', 'wd_lat', 'wd_axis', 'wd_zone', 'wd_pos', 'wd_admin', 'wd_wrap'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs101Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('wd_sun', (c, f) => const _SunFigure());
  ElemExternalFigures.register('wd_spin', (c, f) => const _SpinFigure());
  ElemExternalFigures.register('wd_realm', (c, f) => const _Still(painter: _RealmPainter()));
  ElemExternalFigures.register('wd_clock', (c, f) => const _Still(painter: _ClockPainter()));
  ElemExternalFigures.register('wd_layers', (c, f) => const _Still(painter: _LayersPainter()));
  ElemExternalFigures.register('wd_globe', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'globe')));
  ElemExternalFigures.register('wd_lat', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'lat')));
  ElemExternalFigures.register('wd_axis', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'axis')));
  ElemExternalFigures.register('wd_zone', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'zone')));
  ElemExternalFigures.register('wd_pos', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'pos')));
  ElemExternalFigures.register('wd_admin', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'admin')));
  ElemExternalFigures.register('wd_wrap', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'wrap')));
  ElemExternalFigures.register('wd_links', (c, f) => _Direct(painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9)));
  ElemExternalFigures.register('wd_chain', (c, f) {
    final spec = ms101Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('wd-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('wd_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms101Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('wd_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms101WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('wd-do-$label'),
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
String? ms101FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms101FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

// ───────────────────────── 햇빛 비추기: 적도와 고위도의 빛 퍼짐(움직임) ─────────────────────────

class _SunFigure extends StatefulWidget {
  const _SunFigure();
  @override
  State<_SunFigure> createState() => _SunFigureState();
}

class _SunFigureState extends State<_SunFigure> with SingleTickerProviderStateMixin, _OneShot<_SunFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _SunPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '햇빛 비추기', done: finished, onTap: run))),
        ),
      );
}

class _SunPainter extends CustomPainter {
  _SunPainter(this.t, {required this.started});
  final double t;
  final bool started;

  static const _c = Offset(272, 176), _r = 78.0;

  Offset _at(double latDeg) {
    final a = latDeg * math.pi / 180;
    return Offset(_c.dx - _r * math.cos(a), _c.dy - _r * math.sin(a));
  }

  @override
  void paint(Canvas c, Size s) {
    c.drawCircle(_c, _r, _fill(_seaSoft));
    c.drawCircle(_c, _r, _stroke(_sea, 2));
    c.drawLine(Offset(_c.dx - _r, _c.dy), Offset(_c.dx + _r, _c.dy), _stroke(_warm.withValues(alpha: .6), 1.4));
    _text(c, '적도', Offset(_c.dx + 30, _c.dy - 10), size: 11.5, color: _warm);
    final p60 = _at(60);
    c.drawLine(p60, Offset(_c.dx + _r * math.cos(math.pi / 3), p60.dy), _stroke(_cold.withValues(alpha: .5), 1.2));
    _text(c, '북위 60°', Offset(_c.dx + 18, p60.dy - 10), size: 11.5, color: _cold);
    // 태양(왼쪽)
    c.drawCircle(const Offset(26, 176), 18, _fill(const Color(0xFFF4C542)));
    _text(c, '햇빛', const Offset(26, 208), size: 11.5, color: _soft);
    if (!started) return;
    final go = (t / .6).clamp(0.0, 1.0), show = ((t - .6) / .4).clamp(0.0, 1.0);
    // 같은 폭(20칸)의 빛 두 줄기
    for (final (yc, col) in [(_c.dy, _warm), (p60.dy, _cold)]) {
      final hit = _c.dx - math.sqrt(math.max(0, _r * _r - (yc - _c.dy) * (yc - _c.dy)));
      final x = 48 + (hit - 48) * go;
      c.drawRect(Rect.fromLTRB(48, yc - 10, x, yc + 10), _fill(col.withValues(alpha: .22)));
      c.drawLine(Offset(48, yc - 10), Offset(x, yc - 10), _stroke(col, 1.2));
      c.drawLine(Offset(48, yc + 10), Offset(x, yc + 10), _stroke(col, 1.2));
    }
    if (show <= 0) return;
    // 빛이 닿은 땅(호): 적도는 짧고, 북위 60°는 길다
    double lat(double y) => math.asin(((_c.dy - y) / _r).clamp(-1.0, 1.0)) * 180 / math.pi;
    for (final (y0, y1, col) in [(_c.dy - 10, _c.dy + 10, _warm), (p60.dy - 10, p60.dy + 10, _cold)]) {
      final a0 = lat(y0), a1 = lat(y1);
      final path = Path()..moveTo(_at(a0).dx, _at(a0).dy);
      for (var k = 1; k <= 20; k++) {
        final a = a0 + (a1 - a0) * k / 20;
        path.lineTo(_at(a).dx, _at(a).dy);
      }
      c.drawPath(path, _stroke(col.withValues(alpha: show), 7));
    }
    if (show >= 1) {
      _pill(c, Rect.fromLTWH(52, _c.dy + 16, 146, 26), _warm, '좁게 모임 · 더움', size: 12);
      _pill(c, Rect.fromLTWH(52, p60.dy + 16, 146, 26), _cold, '넓게 퍼짐 · 추움', solid: true, size: 12);
    }
  }

  @override
  bool shouldRepaint(covariant _SunPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 지구 돌리기: 북극 위에서 본 자전(움직임) ─────────────────────────

class _SpinFigure extends StatefulWidget {
  const _SpinFigure();
  @override
  State<_SpinFigure> createState() => _SpinFigureState();
}

class _SpinFigureState extends State<_SpinFigure> with SingleTickerProviderStateMixin, _OneShot<_SpinFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _SpinPainter(started ? t : 0),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '지구 돌리기', done: finished, onTap: run))),
        ),
      );
}

class _SpinPainter extends CustomPainter {
  _SpinPainter(this.t);
  final double t;

  static const _c = Offset(180, 150), _r = 70.0;

  @override
  void paint(Canvas c, Size s) {
    // 햇빛(오른쪽에서) · 낮 반쪽 · 밤 반쪽
    for (var i = 0; i < 4; i++) {
      final y = 106.0 + i * 34;
      _arrow(c, Offset(392, y), Offset(300, y), const Color(0xFFE0A800), w: 2);
    }
    _text(c, '햇빛', const Offset(360, 86), size: 11.5, color: const Color(0xFFB8860B));
    c.drawCircle(_c, _r, _fill(const Color(0xFFFFF4C9)));
    c.drawArc(Rect.fromCircle(center: _c, radius: _r), math.pi / 2, math.pi, true, _fill(const Color(0xFF3A4A6B).withValues(alpha: .75)));
    c.drawCircle(_c, _r, _stroke(_soft, 1.6));
    c.drawCircle(_c, 4, _fill(_ink));
    _text(c, '낮', Offset(_c.dx + 44, _c.dy), size: 12.5, color: _warm);
    _text(c, '밤', Offset(_c.dx - 44, _c.dy), size: 12.5, color: Colors.white);
    // 회전 방향(서 → 동, 북극 위에서 보면 시계 반대 방향)
    final rot = math.pi * t; // 0 → 180°
    for (final (name, deg, col) in [('서울', 240.0, _acc), ('런던', 105.0, _warm)]) {
      final a = (deg * math.pi / 180) + rot;
      // 화면 y 는 아래로 커지므로 각을 뒤집어 그린다(시계 반대 방향으로 보이게).
      final p = Offset(_c.dx + (_r - 12) * math.cos(a), _c.dy - (_r - 12) * math.sin(a));
      c.drawCircle(p, 7, _fill(col));
      c.drawCircle(p, 7, _stroke(Colors.white, 2));
      final lp = Offset(_c.dx + (_r + 22) * math.cos(a), _c.dy - (_r + 22) * math.sin(a));
      _text(c, name, lp, size: 12, color: col);
      final angle = ((deg + 180 * t) % 360);
      final day = angle > 270 || angle < 90;
      if (day) _text(c, '아침!', lp.translate(0, 15), size: 10.5, color: col);
    }
    _text(c, '지구는 서 → 동으로 돌아요', const Offset(56, 236), size: 11, color: _soft, maxW: 110);
    if (t >= .98) _pill(c, const Rect.fromLTWH(258, 222, 138, 28), _acc, '서울이 먼저 아침', solid: true, size: 12);
  }

  @override
  bool shouldRepaint(covariant _SpinPainter o) => o.t != t;
}

// ───────────────────────── 영토 · 영해 · 영공(삽화) ─────────────────────────

class _RealmPainter extends CustomPainter {
  const _RealmPainter();

  @override
  void paint(Canvas c, Size s) {
    const sea = 196.0;
    // 영공(영토 + 영해 위 하늘)
    c.drawRect(const Rect.fromLTRB(10, 50, 268, sea), _fill(_acc.withValues(alpha: .10)));
    final dash = _stroke(_acc, 1.6);
    for (var y = 50.0; y < sea; y += 10) {
      c.drawLine(Offset(268, y), Offset(268, y + 5), dash);
    }
    _text(c, '영공', const Offset(140, 70), size: 15, color: _acc);
    _text(c, '영토와 영해 위의 하늘', const Offset(140, 92), size: 10.5, color: _soft, w: FontWeight.w700);
    // 땅
    final land = Path()
      ..moveTo(10, 250)
      ..lineTo(10, 150)
      ..quadraticBezierTo(80, 128, 150, 170)
      ..lineTo(168, sea)
      ..lineTo(168, 250)
      ..close();
    c.drawPath(land, _fill(_landSoft));
    c.drawPath(land, _stroke(_land, 2));
    _text(c, '영토', const Offset(84, 210), size: 15, color: _land);
    // 바다
    c.drawRect(const Rect.fromLTRB(168, sea, 392, 250), _fill(_seaSoft));
    c.drawRect(const Rect.fromLTRB(168, sea, 268, 250), _fill(_sea.withValues(alpha: .35)));
    _text(c, '영해', const Offset(218, 230), size: 14, color: _ink);
    _text(c, '공해 쪽 바다', const Offset(330, 230), size: 11.5, color: _sea);
    _arrow(c, const Offset(172, 182), const Offset(266, 182), _ink, w: 1.6, head: 6);
    _arrow(c, const Offset(266, 182), const Offset(172, 182), _ink, w: 1.6, head: 6);
    _pill(c, const Rect.fromLTWH(176, 150, 88, 24), _ink, '12해리', size: 12);
    _text(c, '기준선', const Offset(168, 120), size: 10.5, color: _soft, w: FontWeight.w700);
    c.drawLine(const Offset(168, 128), const Offset(168, sea), _stroke(_soft, 1.2));
  }

  @override
  bool shouldRepaint(covariant _RealmPainter o) => false;
}

// ───────────────────────── 시차 문제의 표준 경선(삽화) ─────────────────────────

class _ClockPainter extends CustomPainter {
  const _ClockPainter();

  @override
  void paint(Canvas c, Size s) {
    // 서경 180 ~ 동경 180 을 가로로(왼쪽 서, 오른쪽 동)
    double x(double lon) => 200 + lon / 180 * 180;
    c.drawLine(Offset(x(-180), 140), Offset(x(180), 140), _stroke(_soft, 2));
    for (var lon = -180.0; lon <= 180; lon += 45) {
      c.drawLine(Offset(x(lon), 134), Offset(x(lon), 146), _stroke(_soft, 1.4));
    }
    _text(c, '서쪽', Offset(x(-160), 118), size: 11, color: _soft);
    _text(c, '동쪽', Offset(x(160), 118), size: 11, color: _soft);
    for (final (name, lon, lab, col) in [('뉴욕', -75.0, '서경 75°', _warm), ('런던', 0.0, '0°', _ink), ('서울', 135.0, '동경 135°', _acc)]) {
      c.drawLine(Offset(x(lon), 70), Offset(x(lon), 200), _stroke(col, 2.4));
      _pill(c, Rect.fromCenter(center: Offset(x(lon), 60), width: 64, height: 26), col, name, solid: true, size: 12.5);
      _text(c, lab, Offset(x(lon), 216), size: 12, color: col);
    }
    _text(c, '본초자오선', Offset(x(0), 236), size: 10.5, color: _soft, w: FontWeight.w700);
    _pill(c, const Rect.fromLTWH(250, 160, 140, 26), _soft, '경도 15° = 1시간', size: 11.5);
  }

  @override
  bool shouldRepaint(covariant _ClockPainter o) => false;
}

// ───────────────────────── 지리 정보 세 겹(삽화) ─────────────────────────

class _LayersPainter extends CustomPainter {
  const _LayersPainter();

  static const _names = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'];

  @override
  void paint(Canvas c, Size s) {
    const layers = <(String, Set<String>, Color)>[
      ('인구 많음', {'B', 'D', 'E', 'F'}, Color(0xFFC0562B)),
      ('큰길 가까움', {'E', 'F', 'H'}, Color(0xFF6B5E4E)),
      ('홍수 위험 낮음', {'A', 'B', 'D', 'E', 'G'}, Color(0xFF3F7FB5)),
    ];
    for (var i = 0; i < 3; i++) {
      final ox = 12.0 + i * 130, oy = 44.0;
      _text(c, layers[i].$1, Offset(ox + 56, oy - 18), size: 11.5, color: layers[i].$3, maxW: 124);
      for (var k = 0; k < 9; k++) {
        final r = Rect.fromLTWH(ox + (k % 3) * 38.0, oy + (k ~/ 3) * 38.0, 36, 36);
        final on = layers[i].$2.contains(_names[k]);
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), _fill(on ? layers[i].$3.withValues(alpha: .55) : Colors.white));
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), _stroke(_line, 1.2));
        _text(c, _names[k], r.center, size: 13, color: on ? Colors.white : _soft);
      }
    }
    _text(c, '색칠된 칸 = 조건을 만족하는 곳 · 세 지도의 칸 위치는 같아요', const Offset(200, 186), size: 10.5, color: _soft, w: FontWeight.w700, maxW: 380);
  }

  @override
  bool shouldRepaint(covariant _LayersPainter o) => false;
}


// ───────────────────────── 그림 모음: 위치 ─────────────────────────

/// 그림 안 글자 기준(2026-12-05): 폰에서 최소 12px · 그림 칸 여백 최소 → 설계 칸으로 줄이지 않고
/// 칸 크기 그대로(논리 px) 그린다. 글자는 칸 너비에 따라 12~17px.
class _Direct extends StatelessWidget {
  const _Direct({required this.painter});
  final CustomPainter Function(Size s) painter;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final s = Size(c.hasBoundedWidth ? c.maxWidth : 400, c.hasBoundedHeight ? c.maxHeight : 260);
        return SizedBox(width: s.width, height: s.height, child: CustomPaint(size: s, painter: painter(s)));
      });
}

double _fs(Size s) => (s.width / 31).clamp(12.5, 26.0);

void _dt(Canvas c, String t, Offset at, {required double size, Color color = _ink, double maxW = 200, FontWeight w = FontWeight.w800}) {
  final tp = TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: ms101FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: size, color: color, fontWeight: w, height: 1.15)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  )..layout(maxWidth: maxW);
  tp.paint(c, at - Offset(tp.width / 2, tp.height / 2));
}

void _dpill(Canvas c, Rect r, Color col, String t, double size) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(r.height / 2));
  c.drawRRect(rr, _fill(col));
  _dt(c, t, r.center, size: size, color: Colors.white, maxW: r.width);
}

// ───────────────────────── 그림 보조 ─────────────────────────


// ───────────────────────── 줄 그림: 규범 · 민법 · 형법 · 사회법 · 재판 ─────────────────────────

class _RowsPainter extends CustomPainter {
  const _RowsPainter(this.s, this.kind);
  final Size s;
  final String kind;

  static const _short = <String, String>{};

  // (이름, 긴 설명, 짧은 설명)
  static const data = <String, List<(String, String, String)>>{
    'globe': [
      ('지구본', '실제와 거의 같음 · 들고 다니기 불편', '실제와 같음'),
      ('세계 지도', '한눈에 봄 · 고위도는 어긋남', '한눈에'),
    ],
    'lat': [
      ('적도', '0° · 북반구와 남반구의 경계', '0°'),
      ('회귀선', '약 23.5° · 해가 머리 위에 오는 가장 먼 곳', '23.5°'),
      ('극권', '약 66.5° · 여름에 해가 지지 않는 곳', '66.5°'),
    ],
    'axis': [
      ('위도', '적도 0° · 남북 각각 90° · 위선(가로선)', '위선'),
      ('경도', '본초자오선 0° · 동서 각각 180° · 경선(세로선)', '경선'),
    ],
    'zone': [
      ('런던', '0° · 서울보다 9시간 늦음', '9시간 늦음'),
      ('서울', '동경 135° · 기준', '기준'),
      ('시드니', '동경 150° · 1시간 빠름', '1시간 빠름'),
      ('뉴욕', '서경 75° · 14시간 늦음', '14시간 늦음'),
    ],
    'pos': [
      ('수리적', '위도 · 경도 · 북위 33~43°', '위도 경도'),
      ('지리적', '대륙 · 바다 · 반도 · 유라시아 동쪽 끝', '대륙 바다'),
      ('관계적', '이웃 나라 중국 · 일본 · 러시아 사이', '이웃 관계'),
    ],
    'admin': [
      ('특별시', '1개 · 서울', '1개'),
      ('광역시', '6개 · 부산 대구 인천 광주 대전 울산', '6개'),
      ('특별자치시', '1개 · 세종', '1개'),
      ('도', '6개 · 경기 충북 충남 전남 경북 경남', '6개'),
      ('특별자치도', '3개 · 제주 강원 전북', '3개'),
    ],
    'wrap': [
      ('낮은 위도', '햇빛 수직 · 일 년 내내 더움', '더움'),
      ('높은 위도', '햇빛 비스듬 · 겨울이 긴 생활', '추움'),
      ('동쪽 도시', '해가 먼저 떠 시각이 빠름', '시각 빠름'),
      ('반도', '대륙과 바다로 모두 나아감', '교류'),
    ],
  };

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final rows = data[kind] ?? data['flow']!;
    final roomy = s.width >= 330;
    const g = 5.0;
    final n = rows.length;
    final rh = (s.height - g * (n + 1)) / n;
    final pw = roomy ? (fs * 8.6).clamp(0.0, s.width * .34) : (fs * 6.2).clamp(0.0, s.width * .42);
    for (var i = 0; i < n; i++) {
      final r = Rect.fromLTWH(g, g + i * (rh + g), s.width - g * 2, rh);
      _dpill(c, Rect.fromLTWH(r.left, r.top, pw, rh), _acc, roomy ? rows[i].$1 : (_short[rows[i].$1] ?? rows[i].$1), fs - .5);
      final ex = Rect.fromLTWH(r.left + pw + 6, r.top, r.width - pw - 6, rh);
      _box(c, ex, _line, radius: rh / 2.4);
      _dt(c, roomy ? rows[i].$2 : rows[i].$3, ex.center, size: math.max(fs - 1, 12.0), color: _ink, maxW: ex.width - 10);
    }
  }

  @override
  bool shouldRepaint(covariant _RowsPainter o) => o.s != s || o.kind != kind;
}

// ───────────────────────── 연관 지도(칸 크기 그대로) ─────────────────────────

class _LinksDirect extends CustomPainter {
  const _LinksDirect(this.s, this.revealed);
  final Size s;
  final int revealed;

  static const names = ['위치', '위도와 기후', '경도와 시차', '위치와 영역', '지리 정보', '지구본과 지도', '열대 · 건조 기후', '세계화와 지역화', '고등 세계지리'];
  static const kinds = [1, 1, 1, 1, 1, 0, 2, 2, 2];
  static const cells = [(1, 1), (0, 0), (2, 0), (0, 2), (2, 2), (1, 0), (1, 2), (0, 1), (2, 1)];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (4, 6), (4, 7), (3, 8)];

  @override
  void paint(Canvas c, Size size) {
    final fs = (s.width / 36).clamp(12.0, 22.0);
    Offset at(int i) => Offset(s.width * (cells[i].$1 * 2 + 1) / 6, s.height * (cells[i].$2 * 2 + 1) / 6);
    final bw = s.width / 3 - 8;
    final bh = (s.height / 3 - 8).clamp(30.0, 48.0);
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .5), 2.2));
    }
    for (var i = 0; i < names.length && i < revealed; i++) {
      final col = switch (kinds[i]) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final r = Rect.fromCenter(center: at(i), width: bw, height: bh);
      final rr = RRect.fromRectAndRadius(r, Radius.circular(bh / 2));
      c.drawRRect(rr, _fill(i == 0 ? col : Colors.white));
      c.drawRRect(rr, _stroke(col, 2));
      _dt(c, names[i], r.center, size: fs, color: i == 0 ? Colors.white : col, maxW: bw - 12);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksDirect o) => o.s != s || o.revealed != revealed;
}
