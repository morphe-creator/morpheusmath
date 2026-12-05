/// 중사1-09 인구 분포 · 인구 이동 · 인구 문제 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:po_xxx:값 | 설명` 으로 부른다. [registerMidSocMs109Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(촌락에서 도시로 이동)은 짧은 애니메이션,
///   나머지(인구 분포 · 우리나라 분포 변화 · 인구 변천 곡선 · 인구 피라미드 · 연관관계)는 정지 그림(삽화)이다.
/// - 그림 안 글자는 폰 가로에서 12px 이상(칸 크기 그대로 그림 · _Direct).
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
import 'ms109_devices.dart';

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
const kMidSocMs109FigureNames = ['po_dist', 'po_force', 'po_korea', 'po_move', 'po_phase', 'po_pyr', 'po_links', 'po_chain', 'po_contrast', 'po_whatif'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs109Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('po_dist', (c, f) => _Direct(painter: (s) => _DistPainter(s)));
  ElemExternalFigures.register('po_force', (c, f) => _Direct(painter: (s) => _ForcePainter(s)));
  ElemExternalFigures.register('po_korea', (c, f) => _Direct(painter: (s) => _KoreaPainter(s)));
  ElemExternalFigures.register('po_move', (c, f) => const _MoveFigure());
  ElemExternalFigures.register('po_phase', (c, f) => _Direct(painter: (s) => _PhasePainter(s)));
  ElemExternalFigures.register('po_pyr', (c, f) => _Direct(painter: (s) => _PyrPainter(s)));
  ElemExternalFigures.register('po_links', (c, f) => _Direct(painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9)));
  ElemExternalFigures.register('po_chain', (c, f) {
    final spec = ms109Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('po-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('po_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms109Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('po_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms109WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('po-do-$label'),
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
String? ms109FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms109FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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


// ───────────────────────── 환경이 다르면 문화도 달라요(삽화) ─────────────────────────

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
    text: TextSpan(text: t, style: TextStyle(fontFamily: ms109FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: size, color: color, fontWeight: w, height: 1.15)),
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

// ───────────────────────── 환경에 따라 달라지는 의식주 ─────────────────────────

// ───────────────────────── 세계의 인구 분포(막대) ─────────────────────────

class _DistPainter extends CustomPainter {
  const _DistPainter(this.s);
  final Size s;

  static const rows = <(String, double, String)>[
    ('동아시아 · 남아시아', .95, '계절풍 · 큰 강 · 평야'),
    ('유럽 서부', .75, '온화한 기후'),
    ('북아메리카 동부', .6, '평야 · 산업'),
    ('아마존 열대 우림', .2, '덥고 습함'),
    ('사하라 사막', .1, '건조함'),
    ('시베리아 · 극지방', .06, '혹독한 추위'),
  ];

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final roomy = s.width >= 330;
    const g = 4.0;
    final rh = (s.height - g * 7) / 6;
    final labW = (fs * 9.2).clamp(0.0, s.width * .46);
    for (var i = 0; i < rows.length; i++) {
      final many = rows[i].$2 > .4;
      final col = many ? _acc : _warm;
      final top = g + i * (rh + g);
      final lab = Rect.fromLTWH(g, top, labW, rh);
      _dt(c, rows[i].$1, lab.center, size: fs - .5, color: _ink, maxW: labW - 4);
      final track = Rect.fromLTWH(g + labW + 4, top, s.width - labW - g * 2 - 4, rh);
      c.drawRRect(RRect.fromRectAndRadius(track, Radius.circular(rh / 3)), _fill(const Color(0xFFF3ECDC)));
      final bar = Rect.fromLTWH(track.left, track.top, (track.width * rows[i].$2).clamp(14.0, track.width), rh);
      c.drawRRect(RRect.fromRectAndRadius(bar, Radius.circular(rh / 3)), _fill(col.withValues(alpha: .85)));
      if (roomy) {
        final inBar = bar.width > fs * 9;
        _dt(c, rows[i].$3, inBar ? bar.center : Offset(bar.right + 6 + (track.right - bar.right - 6) / 2, bar.center.dy),
            size: fs - 1, color: inBar ? Colors.white : _soft, maxW: inBar ? bar.width - 8 : track.right - bar.right - 8);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DistPainter o) => o.s != s;
}

// ───────────────────────── 우리나라 인구 분포 변화(막대 짝) ─────────────────────────

class _KoreaPainter extends CustomPainter {
  const _KoreaPainter(this.s);
  final Size s;

  static const rows = <(String, double, double)>[
    ('수도권', .2, .5),
    ('남서부 평야', .4, .2),
    ('남동 임해', .15, .35),
    ('강원 산간', .08, .06),
  ];

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    const g = 5.0;
    final headH = fs + 12;
    final labW = (fs * 6.2).clamp(0.0, s.width * .34);
    final x0 = g + labW + 4, bw = s.width - x0 - g;
    final half = (bw - 8) / 2;
    _dpill(c, Rect.fromLTWH(x0, g, half, headH), _soft, '산업화 전', fs - .5);
    _dpill(c, Rect.fromLTWH(x0 + half + 8, g, half, headH), _acc, '1960년대 이후', fs - .5);
    final rh = (s.height - headH - g * 6) / 4;
    for (var i = 0; i < rows.length; i++) {
      final top = g * 2 + headH + i * (rh + g);
      _dt(c, rows[i].$1, Offset(g + labW / 2, top + rh / 2), size: fs - .5, maxW: labW);
      final bh = rh - 4;
      for (var k = 0; k < 2; k++) {
        final v = k == 0 ? rows[i].$2 : rows[i].$3;
        final left = x0 + k * (half + 8);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(left, top + 2, half, bh), Radius.circular(bh / 3)), _fill(const Color(0xFFF3ECDC)));
        final bar = Rect.fromLTWH(left, top + 2, (half * v / .5).clamp(10.0, half), bh);
        c.drawRRect(RRect.fromRectAndRadius(bar, Radius.circular(bh / 3)), _fill((k == 0 ? _soft : _acc).withValues(alpha: .85)));
      }
      if (i == 0) {
        _dt(c, '약 20%', Offset(x0 + 8 + (half * .2 / .5) / 2, top + rh / 2), size: fs - 1.5, color: Colors.white, maxW: half * .4);
        _dt(c, '약 50%', Offset(x0 + half + 8 + half / 2, top + rh / 2), size: fs - 1.5, color: Colors.white, maxW: half - 8);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _KoreaPainter o) => o.s != s;
}

// ───────────────────────── 밀어내는 힘 · 끌어당기는 힘 ─────────────────────────

class _ForcePainter extends CustomPainter {
  const _ForcePainter(this.s);
  final Size s;

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    const g = 6.0;
    final aw = fs * 2.6;
    final bw = (s.width - g * 2 - aw) / 2;
    final left = Rect.fromLTWH(g, g, bw, s.height - g * 2);
    final right = Rect.fromLTWH(s.width - g - bw, g, bw, s.height - g * 2);
    final cols = [_warm, _acc];
    final heads = [('살던 곳', '배출 요인'), ('새로운 곳', '흡인 요인')];
    final items = [
      ['일자리 부족', '낮은 임금', '분쟁'],
      ['많은 일자리', '높은 임금', '교육 · 의료'],
    ];
    for (var k = 0; k < 2; k++) {
      final r = k == 0 ? left : right;
      _box(c, r, cols[k], radius: 12);
      _dt(c, heads[k].$1, Offset(r.center.dx, r.top + fs * .95), size: fs, color: cols[k], maxW: r.width - 8);
      _dpill(c, Rect.fromLTWH(r.left + 8, r.top + fs * 1.9 + 2, r.width - 16, fs + 9), cols[k], heads[k].$2, fs - .5);
      final y0 = r.top + fs * 1.9 + fs + 16;
      final rh = (r.bottom - y0 - 4) / 3;
      for (var i = 0; i < 3; i++) {
        _dt(c, items[k][i], Offset(r.center.dx, y0 + rh * (i + .5)), size: fs - .5, color: _ink, maxW: r.width - 10);
      }
    }
    final mid = Offset(s.width / 2, s.height / 2);
    _arrow(c, mid.translate(-aw * .4, 0), mid.translate(aw * .4, 0), _soft, w: 3);
  }

  @override
  bool shouldRepaint(covariant _ForcePainter o) => o.s != s;
}

// ───────────────────────── 이촌향도(움직임) ─────────────────────────

class _MoveFigure extends StatefulWidget {
  const _MoveFigure();
  @override
  State<_MoveFigure> createState() => _MoveFigureState();
}

class _MoveFigureState extends State<_MoveFigure> with SingleTickerProviderStateMixin, _OneShot<_MoveFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => Stack(children: [
          Positioned.fill(child: _Direct(painter: (s) => _MovePainter(s, started ? t : 0))),
          Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '이사 가기', done: finished, onTap: run))),
        ]),
      );
}

class _MovePainter extends CustomPainter {
  _MovePainter(this.s, this.t);
  final Size s;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    const g = 6.0;
    final top = 46.0, bottom = s.height - g;
    final bw = (s.width - g * 2 - fs * 4.2) / 2;
    final village = Rect.fromLTWH(g, top, bw, bottom - top);
    final city = Rect.fromLTWH(s.width - g - bw, top, bw, bottom - top);
    _box(c, village, _green, radius: 12);
    _box(c, city, _acc, radius: 12);
    final done = t >= .95;
    _dt(c, done ? '촌락 4명' : '촌락 9명', Offset(village.center.dx, village.top + fs * .95), size: fs, color: _green, maxW: bw - 8);
    _dt(c, done ? '도시 9명' : '도시 4명', Offset(city.center.dx, city.top + fs * .95), size: fs, color: _acc, maxW: bw - 8);
    final r = ((bottom - top - fs * 2.2) / 5.4).clamp(5.0, 12.0);
    const cols = 5;
    Offset slot(Rect b, int i) {
      final cw = (b.width - 14) / cols;
      return Offset(b.left + 7 + cw * (i % cols + .5), b.top + fs * 2.2 + r + (i ~/ cols) * (r * 2.7));
    }
    const total = 9, moving = 5;
    for (var i = 0; i < total; i++) {
      final from = slot(village, i);
      if (i < moving) {
        final k = ((t - i * .09) / .55).clamp(0.0, 1.0);
        final to = slot(city, 4 + i);
        final p = Offset.lerp(from, to, Curves.easeInOut.transform(k))! + Offset(0, -math.sin(k * math.pi) * 12);
        c.drawCircle(p, r, _fill(Color.lerp(_green, _acc, k)!));
      } else {
        c.drawCircle(from, r, _fill(_green));
      }
    }
    for (var i = 0; i < 4; i++) {
      c.drawCircle(slot(city, i), r, _fill(_acc));
    }
    final mid = Offset(s.width / 2, village.center.dy + fs * .6);
    _arrow(c, mid.translate(-fs * 1.5, 0), mid.translate(fs * 1.5, 0), _soft, w: 3);
    if (done) {
      _dpill(c, Rect.fromCenter(center: mid.translate(0, -fs * 1.6), width: fs * 4.4, height: fs + 8), _warm, '이촌향도', fs - 1);
    }
  }

  @override
  bool shouldRepaint(covariant _MovePainter o) => o.t != t || o.s != s;
}

// ───────────────────────── 인구 변천 모형(곡선) ─────────────────────────

class _PhasePainter extends CustomPainter {
  const _PhasePainter(this.s);
  final Size s;

  static double _ss(double a, double b, double x) {
    final k = ((x - a) / (b - a)).clamp(0.0, 1.0);
    return k * k * (3 - 2 * k);
  }

  static double birth(double x) => .86 - .66 * _ss(.42, .82, x);
  static double death(double x) => .86 - .68 * _ss(.1, .52, x);

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    const g = 6.0;
    final legH = fs + 8;
    final labH = fs * 2.5 + 4;
    final plot = Rect.fromLTRB(g, g + legH + 6, s.width - g, s.height - labH - g);
    // 범례
    final lw = (s.width - g * 3) / 3;
    _dpill(c, Rect.fromLTWH(g, g, lw, legH), _warm, '출생률', fs - 1);
    _dpill(c, Rect.fromLTWH(g * 2 + lw, g, lw, legH), _cold, '사망률', fs - 1);
    _dpill(c, Rect.fromLTWH(g * 3 + lw * 2, g, lw, legH), _acc, '인구 증가', fs - 1);
    c.drawRRect(RRect.fromRectAndRadius(plot, const Radius.circular(10)), _fill(Colors.white));
    c.drawRRect(RRect.fromRectAndRadius(plot, const Radius.circular(10)), _stroke(_line, 1.6));
    for (var k = 1; k < 4; k++) {
      final x = plot.left + plot.width * k / 4;
      c.drawLine(Offset(x, plot.top + 4), Offset(x, plot.bottom - 4), _stroke(_line, 1.2));
    }
    Offset pt(double x, double v) => Offset(plot.left + plot.width * x, plot.bottom - 8 - (plot.height - 16) * v);
    final gap = Path()..moveTo(pt(0, birth(0)).dx, pt(0, birth(0)).dy);
    final bp = Path()..moveTo(pt(0, birth(0)).dx, pt(0, birth(0)).dy);
    final dp = Path()..moveTo(pt(0, death(0)).dx, pt(0, death(0)).dy);
    const n = 48;
    for (var i = 1; i <= n; i++) {
      final x = i / n;
      bp.lineTo(pt(x, birth(x)).dx, pt(x, birth(x)).dy);
      dp.lineTo(pt(x, death(x)).dx, pt(x, death(x)).dy);
      gap.lineTo(pt(x, birth(x)).dx, pt(x, birth(x)).dy);
    }
    for (var i = n; i >= 0; i--) {
      final x = i / n;
      gap.lineTo(pt(x, death(x)).dx, pt(x, death(x)).dy);
    }
    gap.close();
    c.drawPath(gap, _fill(_acc.withValues(alpha: .22)));
    c.drawPath(bp, _stroke(_warm, 3.4));
    c.drawPath(dp, _stroke(_cold, 3.4));
    const names = ['1단계', '2단계', '3단계', '4단계'];
    const subs = ['느린 증가', '폭발적 증가', '증가 둔화', '정체'];
    for (var k = 0; k < 4; k++) {
      final cx = plot.left + plot.width * (k + .5) / 4;
      _dt(c, names[k], Offset(cx, plot.bottom + fs * .85 + 2), size: fs, color: _acc, maxW: plot.width / 4 - 4);
      _dt(c, subs[k], Offset(cx, plot.bottom + fs * 2.0 + 4), size: fs - 1.5, color: _soft, maxW: plot.width / 4 - 2);
    }
  }

  @override
  bool shouldRepaint(covariant _PhasePainter o) => o.s != s;
}

// ───────────────────────── 인구 피라미드(네 모양) ─────────────────────────

class _PyrPainter extends CustomPainter {
  const _PyrPainter(this.s);
  final Size s;

  // 아래(어린 나이)에서 위(많은 나이)로 7줄의 너비(0~1).
  static const shapes = <(String, String, List<double>, bool)>[
    ('피라미드형', '개발도상국', [1.0, .9, .78, .62, .45, .28, .14], false),
    ('방추형', '선진국', [.42, .52, .68, .82, .86, .7, .44], false),
    ('별형', '도시', [.42, .5, .86, 1.0, .82, .5, .26], false),
    ('표주박형', '촌락', [.5, .44, .3, .24, .46, .7, .76], true),
  ];

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final row = s.width / s.height >= 2.2;
    const g = 6.0;
    final cw = row ? (s.width - g * 5) / 4 : (s.width - g * 3) / 2;
    final ch = row ? s.height - g * 2 : (s.height - g * 3) / 2;
    final cols = [_acc, _green, _cold, _warm];
    for (var i = 0; i < 4; i++) {
      final cell = row ? Rect.fromLTWH(g + i * (cw + g), g, cw, ch) : Rect.fromLTWH(g + (i % 2) * (cw + g), g + (i ~/ 2) * (ch + g), cw, ch);
      _box(c, cell, _line, radius: 10);
      final labH = fs * 2.7 + 4;
      final area = Rect.fromLTWH(cell.left + 8, cell.top + 6, cell.width - 16, cell.height - labH - 10);
      final prof = shapes[i].$3;
      final bh = area.height / prof.length;
      for (var k = 0; k < prof.length; k++) {
        final w = area.width * prof[k];
        final y = area.bottom - (k + 1) * bh;
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(area.center.dx - w / 2, y + 1, w, bh - 2), const Radius.circular(3)), _fill(cols[i].withValues(alpha: .8)));
      }
      _dt(c, shapes[i].$1, Offset(cell.center.dx, cell.bottom - fs * 1.95 - 2), size: fs - .5, color: cols[i], maxW: cell.width - 8);
      _dt(c, shapes[i].$2, Offset(cell.center.dx, cell.bottom - fs * .75 - 2), size: fs - 1.5, color: _soft, maxW: cell.width - 8);
    }
  }

  @override
  bool shouldRepaint(covariant _PyrPainter o) => o.s != s;
}

// ───────────────────────── 연관 지도(칸 크기 그대로) ─────────────────────────

class _LinksDirect extends CustomPainter {
  const _LinksDirect(this.s, this.revealed);
  final Size s;
  final int revealed;

  static const names = ['인구 분포 · 이동 · 문제', '세계와 우리나라 분포', '인구 이동과 요인', '인구 변천과 구조', '인구 문제와 대책', '중1 문화 변동', '중1 도시화 · 문제', '고등 통합사회 인구', '다문화 사회와 공존'];
  static const kinds = [1, 1, 1, 1, 1, 0, 2, 2, 2];
  static const cells = [(1, 1), (0, 0), (2, 0), (0, 2), (2, 2), (1, 0), (1, 2), (0, 1), (2, 1)];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (2, 5), (4, 6), (0, 7), (2, 8)];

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
