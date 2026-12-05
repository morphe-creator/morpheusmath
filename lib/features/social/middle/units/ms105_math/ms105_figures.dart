/// 중사1-05 우리나라의 자연환경과 지역 특성 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:kr_xxx:값 | 설명` 으로 부른다. [registerMidSocMs105Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(빗물이 동서 비탈을 따라 흐르는 단면 · 여름에서 겨울로 바뀌는 계절풍)은 짧은 애니메이션,
///   나머지(세 해안 · 제주 빗물이 가는 길 · 연관관계)는 정지 그림(삽화)이다.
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
import 'ms105_devices.dart';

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
const kMidSocMs105FigureNames = ['kr_profile', 'kr_coast', 'kr_wind', 'kr_jeju', 'kr_temps', 'kr_links', 'kr_chain', 'kr_contrast', 'kr_whatif'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs105Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('kr_profile', (c, f) => const _ProfileFigure());
  ElemExternalFigures.register('kr_coast', (c, f) => const _Still(painter: _CoastPainter()));
  ElemExternalFigures.register('kr_wind', (c, f) => const _WindFigure());
  ElemExternalFigures.register('kr_jeju', (c, f) => const _Still(painter: _JejuPainter()));
  ElemExternalFigures.register('kr_temps', (c, f) => const _Still(painter: _TempsPainter()));
  ElemExternalFigures.register('kr_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(int.tryParse(_arg(f, 0, '9')) ?? 9, wide: w)));
  ElemExternalFigures.register('kr_chain', (c, f) {
    final spec = ms105Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('kr-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('kr_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms105Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('kr_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms105WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('kr-do-$label'),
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
String? ms105FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms105FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

// ───────────────────────── 동서 단면: 비 내리기(움직임) ─────────────────────────

/// 땅 높이(400 × 260 칸): 서해(x ≤ 60) → 완만하게 올라 태백산맥(x 320) → 가파르게 동해(x 360).
double _groundY(double x) {
  if (x <= 60) return 214;
  if (x <= 320) return 214 - (x - 60) / 260 * 124;
  if (x <= 360) return 90 + (x - 320) / 40 * 124;
  return 214;
}

class _ProfileFigure extends StatefulWidget {
  const _ProfileFigure();
  @override
  State<_ProfileFigure> createState() => _ProfileFigureState();
}

class _ProfileFigureState extends State<_ProfileFigure> with SingleTickerProviderStateMixin, _OneShot<_ProfileFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _ProfilePainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '비 내리기', done: finished, onTap: run))),
        ),
      );
}

class _ProfilePainter extends CustomPainter {
  _ProfilePainter(this.t, {required this.started});
  final double t;
  final bool started;

  @override
  void paint(Canvas c, Size s) {
    // 바다 두 곳
    c.drawRect(const Rect.fromLTRB(0, 214, 62, 250), _fill(_seaSoft));
    c.drawRect(const Rect.fromLTRB(358, 214, 400, 250), _fill(_sea.withValues(alpha: .55)));
    // 땅
    final p = Path()..moveTo(60, 250);
    for (var x = 60.0; x <= 360; x += 4) {
      p.lineTo(x, _groundY(x));
    }
    p
      ..lineTo(360, 250)
      ..close();
    c.drawPath(p, _fill(_landSoft));
    final edge = Path()..moveTo(60, _groundY(60));
    for (var x = 60.0; x <= 360; x += 4) {
      edge.lineTo(x, _groundY(x));
    }
    c.drawPath(edge, _stroke(_land, 2.6));
    // 하류 평야(서쪽 낮은 곳)
    c.drawLine(const Offset(64, 211), const Offset(130, 197), _stroke(_green, 5));
    _text(c, '평야', const Offset(98, 232), size: 12, color: _green);
    _text(c, '서해', const Offset(30, 232), size: 12.5, color: _sea);
    _text(c, '동해', const Offset(380, 232), size: 12.5, color: _sea);
    _text(c, '태백산맥', const Offset(320, 76), size: 12.5, color: _land);
    _text(c, '서쪽', const Offset(150, 120), size: 11, color: _soft, w: FontWeight.w700);
    _text(c, '동쪽', const Offset(384, 198), size: 11, color: _soft, w: FontWeight.w700);
    if (!started) return;
    // 빗방울(앞 20%)
    if (t < .35) {
      for (var i = 0; i < 7; i++) {
        final x = 296.0 + i * 8, y = 58 + ((t * 600 + i * 13) % 26);
        c.drawLine(Offset(x, y), Offset(x - 2, y + 7), _stroke(_sea, 2));
      }
    }
    // 물줄기: 동쪽은 짧아 먼저 닿고(전체의 35%), 서쪽은 길어 끝에 닿는다.
    final east = ((t - .15) / .3).clamp(0.0, 1.0), west = ((t - .15) / .85).clamp(0.0, 1.0);
    if (east > 0) {
      final e = Path()..moveTo(320, _groundY(320) - 3);
      for (var x = 320.0; x <= 320 + 40 * east; x += 2) {
        e.lineTo(x, _groundY(x) - 3);
      }
      c.drawPath(e, _stroke(_sea, 4));
    }
    if (west > 0) {
      final w = Path()..moveTo(320, _groundY(320) - 3);
      for (var x = 320.0; x >= 320 - 260 * west; x -= 4) {
        w.lineTo(x, _groundY(x) - 3);
      }
      c.drawPath(w, _stroke(_sea, 4));
    }
    if (east >= 1) _pill(c, const Rect.fromLTWH(330, 100, 68, 26), _warm, '짧고 급함', size: 11.5);
    if (west >= 1) _pill(c, const Rect.fromLTWH(150, 158, 110, 26), _sea, '길고 완만함', solid: true, size: 11.5);
  }

  @override
  bool shouldRepaint(covariant _ProfilePainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 세 해안(삽화) ─────────────────────────

class _CoastPainter extends CustomPainter {
  const _CoastPainter();

  @override
  void paint(Canvas c, Size s) {
    const cards = <(String, String, String)>[
      ('동해안', '곧은 해안선\n깊은 바다', '사빈 · 석호'),
      ('서해안', '복잡한 해안선\n얕은 바다', '넓은 갯벌'),
      ('남해안', '아주 복잡함\n섬이 많음', '다도해'),
    ];
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(8 + i * 131.0, 10, 122, 240);
      _box(c, r, _line, radius: 12);
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(r.left, r.top, r.width, 28), const Radius.circular(12)), _fill(_acc.withValues(alpha: .12)));
      _text(c, cards[i].$1, Offset(r.center.dx, r.top + 14), size: 13, color: _acc);
      final box = Rect.fromLTWH(r.left + 8, r.top + 36, r.width - 16, 110);
      c.save();
      c.clipRRect(RRect.fromRectAndRadius(box, const Radius.circular(8)));
      c.drawRect(box, _fill(i == 0 ? _sea.withValues(alpha: .6) : _seaSoft));
      final land = Path();
      switch (i) {
        case 0: // 곧은 해안: 왼쪽이 땅, 오른쪽이 깊은 바다. 사빈 띠 + 석호
          land.addRect(Rect.fromLTRB(box.left, box.top, box.left + 58, box.bottom));
          c.drawPath(land, _fill(_landSoft));
          c.drawRect(Rect.fromLTRB(box.left + 58, box.top, box.left + 66, box.bottom), _fill(const Color(0xFFF2DE9C)));
          c.drawOval(Rect.fromLTWH(box.left + 30, box.top + 40, 26, 34), _fill(_seaSoft));
          c.drawOval(Rect.fromLTWH(box.left + 30, box.top + 40, 26, 34), _stroke(_sea, 1.4));
        case 1: // 들쭉날쭉 + 갯벌 띠
          land.moveTo(box.left, box.top);
          for (var k = 0; k <= 10; k++) {
            land.lineTo(box.left + (k.isEven ? 52 : 34), box.top + k * 11.0);
          }
          land
            ..lineTo(box.left, box.bottom)
            ..close();
          c.drawPath(land, _fill(_landSoft));
          c.drawRect(Rect.fromLTRB(box.left + 54, box.top, box.left + 82, box.bottom), _fill(const Color(0xFFB59B78).withValues(alpha: .55)));
        default: // 들쭉날쭉 + 섬 여럿
          land.moveTo(box.left, box.top);
          for (var k = 0; k <= 6; k++) {
            land.lineTo(box.left + (k.isEven ? 40 + (k % 3) * 6.0 : 22), box.top + k * 18.0);
          }
          land
            ..lineTo(box.left, box.bottom)
            ..close();
          c.drawPath(land, _fill(_landSoft));
          for (final (dx, dy, rr) in const [(62.0, 18.0, 6.0), (80.0, 40.0, 8.0), (60.0, 62.0, 5.0), (88.0, 78.0, 6.0), (70.0, 96.0, 7.0), (96.0, 22.0, 4.0)]) {
            c.drawCircle(Offset(box.left + dx, box.top + dy), rr, _fill(_landSoft));
            c.drawCircle(Offset(box.left + dx, box.top + dy), rr, _stroke(_land, 1.2));
          }
      }
      c.drawPath(land, _stroke(_land, 1.6));
      c.restore();
      _text(c, cards[i].$2, Offset(r.center.dx, r.top + 176), size: 12, color: _ink, maxW: r.width - 10);
      _pill(c, Rect.fromLTWH(r.left + 8, r.top + 204, r.width - 16, 28), _sea, cards[i].$3, size: 12);
    }
  }

  @override
  bool shouldRepaint(covariant _CoastPainter o) => false;
}

// ───────────────────────── 계절풍: 겨울로 바꾸기(움직임) ─────────────────────────

class _WindFigure extends StatefulWidget {
  const _WindFigure();
  @override
  State<_WindFigure> createState() => _WindFigureState();
}

class _WindFigureState extends State<_WindFigure> with SingleTickerProviderStateMixin, _OneShot<_WindFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _WindPainter(started ? t : 0),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '겨울로 바꾸기', done: finished, onTap: run))),
        ),
      );
}

class _WindPainter extends CustomPainter {
  _WindPainter(this.t);

  /// 경도 104~148 · 위도 28~46(위 56은 단추 자리).
  static final _g = MsGeoProj(const Rect.fromLTRB(0, 56, 400, 260), lon0: 104, lon1: 148, lat0: 28, lat1: 46);

  /// 0 = 여름, 1 = 겨울.
  final double t;

  @override
  void paint(Canvas c, Size s) {
    // 동아시아 실제 지도(공용 mid_soc_geo): 대륙(왼쪽 위) · 바다(오른쪽 아래) · 한반도(가운데)
    c.drawRect(const Rect.fromLTRB(0, 56, 400, 260), _fill(_seaSoft));
    msGeoDrawKorea(c, _g, land: _land.withValues(alpha: .55), coast: _land, sea: false);
    final at = _g.at;
    _text(c, '우리나라', at(126.2, 32.4), size: 11.5, color: _land);
    _text(c, '대륙', at(112, 40), size: 13, color: _land);
    _text(c, '바다', at(142, 30.5), size: 13, color: _sea);
    final summer = (1 - t * 2).clamp(0.0, 1.0), winter = (t * 2 - 1).clamp(0.0, 1.0);
    if (summer > 0) {
      final col = _warm.withValues(alpha: summer);
      _arrow(c, at(141, 33.5), at(130.2, 36.0), col, w: 4, head: 11);
      _arrow(c, at(118.5, 29.0), at(125.6, 34.2), col, w: 4, head: 11);
      _text(c, '남동풍', at(143.5, 35.6), size: 11.5, color: col);
      _text(c, '남서풍', at(114.5, 30.6), size: 11.5, color: col);
    }
    if (winter > 0) {
      final col = _cold.withValues(alpha: winter);
      _arrow(c, at(109, 41.5), at(124.4, 38.4), col, w: 4, head: 11);
      _arrow(c, at(113, 45.6), at(126.4, 41.0), col, w: 4, head: 11);
      _text(c, '북서풍', at(115, 37.4), size: 11.5, color: col);
    }
    final isWinter = t >= .5;
    final r = const Rect.fromLTWH(252, 64, 140, 44);
    _box(c, r, isWinter ? _cold : _warm, radius: 12);
    _text(c, isWinter ? '겨울: 춥고 건조' : '여름: 덥고 습함', r.center, size: 12.5, color: isWinter ? _cold : _warm, maxW: r.width - 10);
  }

  @override
  bool shouldRepaint(covariant _WindPainter o) => o.t != t;
}

// ───────────────────────── 제주: 빗물이 가는 길(삽화) ─────────────────────────

class _JejuPainter extends CustomPainter {
  const _JejuPainter();

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTRB(0, 196, 400, 260), _fill(_seaSoft));
    final hill = Path()
      ..moveTo(20, 200)
      ..quadraticBezierTo(200, 30, 380, 200)
      ..close();
    c.drawPath(hill, _fill(const Color(0xFF6E6A64).withValues(alpha: .35)));
    c.drawPath(hill, _stroke(const Color(0xFF55514B), 2));
    // 현무암 구멍
    for (final (x, y) in const [(150.0, 150.0), (176.0, 128.0), (220.0, 134.0), (250.0, 160.0), (196.0, 170.0), (120.0, 182.0), (280.0, 184.0)]) {
      c.drawCircle(Offset(x, y), 3, _fill(const Color(0xFF55514B)));
    }
    _text(c, '한라산 · 현무암', const Offset(200, 98), size: 12, color: _ink);
    // 구름과 비
    c.drawOval(const Rect.fromLTWH(150, 6, 100, 30), _fill(Colors.white));
    c.drawOval(const Rect.fromLTWH(150, 6, 100, 30), _stroke(_line, 1.6));
    for (var i = 0; i < 6; i++) {
      c.drawLine(Offset(166.0 + i * 14, 40), Offset(162.0 + i * 14, 54), _stroke(_sea, 2));
    }
    // 땅속으로 스며드는 물 → 바닷가로
    final dash = _stroke(_sea, 2.4);
    for (var y = 120.0; y < 176; y += 10) {
      c.drawLine(Offset(200, y), Offset(200, y + 5), dash);
    }
    _arrow(c, const Offset(196, 186), const Offset(70, 196), _sea, w: 2.4, head: 8);
    _arrow(c, const Offset(204, 186), const Offset(330, 196), _sea, w: 2.4, head: 8);
    _text(c, '스며듦', const Offset(236, 150), size: 11, color: _sea);
    // 용천수 · 해안 마을
    for (final x in const [52.0, 348.0]) {
      c.drawCircle(Offset(x, 190), 6, _fill(_sea));
      _person(c, Offset(x + (x < 200 ? 22 : -22), 184), _warm, s: 1.1);
    }
    _pill(c, const Rect.fromLTWH(10, 222, 120, 28), _sea, '용천수 · 해안 마을', solid: true, size: 11.5);
    _pill(c, const Rect.fromLTWH(270, 222, 120, 28), _sea, '용천수 · 해안 마을', solid: true, size: 11.5);
    _pill(c, const Rect.fromLTWH(150, 222, 100, 28), _green, '논보다 밭', size: 11.5);
    // 돌담
    for (var i = 0; i < 5; i++) {
      c.drawCircle(Offset(92.0 + i * 7, 168 - i * 2.0), 3.4, _fill(const Color(0xFF55514B)));
    }
  }

  @override
  bool shouldRepaint(covariant _JejuPainter o) => false;
}

// ───────────────────────── 두 곳의 기온 막대(삽화, 연교차는 그리지 않음) ─────────────────────────

class _TempsPainter extends CustomPainter {
  const _TempsPainter();

  @override
  void paint(Canvas c, Size s) {
    // 세로축: 30℃ = y 30, −20℃ = y 230 (1℃ = 4).
    double y(double v) => 150 - v * 4;
    c.drawLine(Offset(40, y(0)), Offset(390, y(0)), _stroke(_soft, 1.6));
    _text(c, '0℃', Offset(22, y(0)), size: 11, color: _soft);
    for (final v in const [-20.0, -10.0, 10.0, 20.0, 30.0]) {
      c.drawLine(Offset(40, y(v)), Offset(390, y(v)), _stroke(_line, 1));
      _text(c, '${v.round()}', Offset(22, y(v)), size: 10.5, color: _soft, w: FontWeight.w600);
    }
    const cities = <(String, double, double)>[('중강진(북쪽 내륙)', -18, 22), ('서귀포(남쪽 바닷가)', 6, 26)];
    for (var i = 0; i < 2; i++) {
      final (name, jan, aug) = cities[i];
      final x = 120.0 + i * 170;
      final j = Rect.fromLTRB(x - 34, jan < 0 ? y(0) : y(jan), x - 4, jan < 0 ? y(jan) : y(0));
      final a = Rect.fromLTRB(x + 4, y(aug), x + 34, y(0));
      c.drawRect(j, _fill(_cold));
      c.drawRect(a, _fill(_warm));
      _text(c, '1월 ${jan < 0 ? '영하 ${(-jan).round()}' : jan.round()}℃', jan < 0 ? Offset(x - 72, (j.top + j.bottom) / 2) : Offset(x - 19, j.top - 12), size: 11.5, color: _cold, maxW: 70);
      _text(c, '8월 ${aug.round()}℃', Offset(x + 19, a.top - 12), size: 11.5, color: _warm, maxW: 70);
      _text(c, name, Offset(x, 250), size: 12, color: _ink, maxW: 160);
    }
  }

  @override
  bool shouldRepaint(covariant _TempsPainter o) => false;
}

// ───────────────────────── 연관 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('우리 국토의 자연환경', Offset(200, 130), Offset(316, 110), 1),
    ('동고서저 · 산지와 하천', Offset(92, 72), Offset(226, 32), 1),
    ('해안과 경관', Offset(308, 72), Offset(406, 32), 1),
    ('계절풍과 기후', Offset(92, 188), Offset(226, 188), 1),
    ('지역의 생활과 변화', Offset(308, 188), Offset(406, 188), 1),
    ('중1 세계의 지형', Offset(200, 26), Offset(72, 110), 0),
    ('중1 자연재해', Offset(62, 130), Offset(566, 46), 2),
    ('고등 한국지리', Offset(338, 130), Offset(566, 110), 2),
    ('고등 통합사회\n자연환경', Offset(200, 234), Offset(566, 174), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (1, 5), (3, 6), (0, 7), (4, 8)];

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
