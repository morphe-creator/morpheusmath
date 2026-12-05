/// 중사2-10 현대 사회의 변동과 국제 사회 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:gl_xxx:값 | 설명` 으로 부른다. [registerMidSocMs210Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(세월이 흐르며 일하는 사람은 줄고 노인이 느는 모습)은 짧은 애니메이션,
///   나머지(사회가 변해 온 길 · 정보화의 두 얼굴 · 사회 보장 · 행위 주체 · 국제 연합 · 연관관계)는 정지 그림(삽화)이다.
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
import 'ms210_devices.dart';

/// 사회② 과목 색(단원 지도 · 노드 · 인과 장치에 같은 색, #2F5D8A).
final Color _acc = Color(midSocCourseAccent(2));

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
const kMidSocMs210FigureNames = ['gl_shift', 'gl_two', 'gl_age', 'gl_ins', 'gl_actors', 'gl_un', 'gl_links', 'gl_chain', 'gl_contrast', 'gl_whatif'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs210Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('gl_shift', (c, f) => _Direct(painter: (s) => _ShiftPainter(s)));
  ElemExternalFigures.register('gl_two', (c, f) => _Direct(painter: (s) => _TwoPainter(s, _arg(f, 0, 'info'))));
  ElemExternalFigures.register('gl_age', (c, f) => const _AgeFigure());
  ElemExternalFigures.register('gl_ins', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'ins')));
  ElemExternalFigures.register('gl_actors', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'actors')));
  ElemExternalFigures.register('gl_un', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'un')));
  ElemExternalFigures.register('gl_links', (c, f) => _Direct(painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9)));
  ElemExternalFigures.register('gl_chain', (c, f) {
    final spec = ms210Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('gl-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('gl_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms210Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('gl_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms210WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('gl-do-$label'),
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
String? ms210FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms210FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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
    text: TextSpan(text: t, style: TextStyle(fontFamily: ms210FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: size, color: color, fontWeight: w, height: 1.15)),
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


// ───────────────────────── 사회가 변해 온 길(삽화) ─────────────────────────

class _ShiftPainter extends CustomPainter {
  const _ShiftPainter(this.s);
  final Size s;

  static const stages = <(String, String, String)>[
    ('농업 사회', '땅', '농사가 중심'),
    ('산업 사회', '기계 · 공장', '도시화'),
    ('정보 사회', '지식 · 정보', '정보화'),
  ];

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final row = s.width / s.height >= 1.7;
    const g = 8.0;
    final aw = row ? fs * 1.4 : fs * 1.1;
    final cw = row ? (s.width - g * 2 - aw * 2) / 3 : s.width - g * 2;
    final ch = row ? s.height - g * 2 : (s.height - g * 2 - aw * 2) / 3;
    final cols = [const Color(0xFFB08A5A), _cold, _acc];
    for (var i = 0; i < 3; i++) {
      final r = row ? Rect.fromLTWH(g + i * (cw + aw), g, cw, ch) : Rect.fromLTWH(g, g + i * (ch + aw), cw, ch);
      _box(c, r, cols[i], radius: 12, solid: i == 2);
      final tc = i == 2 ? Colors.white : cols[i];
      if (row) {
        _dt(c, stages[i].$1, Offset(r.center.dx, r.top + ch * .24), size: fs, color: tc, maxW: cw - 8);
        _dt(c, '가장 중요한 자원', Offset(r.center.dx, r.top + ch * .46), size: fs - 2, color: i == 2 ? Colors.white : _soft, maxW: cw - 8);
        _dt(c, stages[i].$2, Offset(r.center.dx, r.top + ch * .66), size: fs, color: i == 2 ? Colors.white : _ink, maxW: cw - 8);
        _dt(c, stages[i].$3, Offset(r.center.dx, r.top + ch * .87), size: fs - 1.5, color: i == 2 ? Colors.white : _soft, maxW: cw - 8);
      } else {
        _dt(c, stages[i].$1, Offset(r.left + cw * .22, r.center.dy), size: fs, color: tc, maxW: cw * .38);
        _dt(c, '${stages[i].$2} · ${stages[i].$3}', Offset(r.left + cw * .68, r.center.dy), size: fs - .5, color: i == 2 ? Colors.white : _ink, maxW: cw * .56);
      }
      if (i < 2) {
        if (row) {
          _arrow(c, Offset(r.right + 2, r.center.dy), Offset(r.right + aw - 2, r.center.dy), _soft, w: 3);
        } else {
          _arrow(c, Offset(r.center.dx, r.bottom + 2), Offset(r.center.dx, r.bottom + aw - 2), _soft, w: 3);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ShiftPainter o) => o.s != s;
}

// ───────────────────────── 두 칸 비교(밝은 면 · 그늘) ─────────────────────────

class _TwoPainter extends CustomPainter {
  const _TwoPainter(this.s, this.kind);
  final Size s;
  final String kind;

  static const data = <String, ((String, String), List<List<String>>)>{
    'info': (('편리해진 점', '생긴 문제'), [
      ['원격 수업', '전자 상거래', '빠른 소통'],
      ['개인 정보 유출', '사이버 범죄', '정보 격차'],
    ]),
  };

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final d = data[kind] ?? data['info']!;
    const g = 6.0;
    final bw = (s.width - g * 3) / 2;
    final cols = [_acc, _warm];
    for (var k = 0; k < 2; k++) {
      final r = Rect.fromLTWH(g + k * (bw + g), g, bw, s.height - g * 2);
      _box(c, r, cols[k], radius: 12);
      _dpill(c, Rect.fromLTWH(r.left + 8, r.top + 8, r.width - 16, fs + 9), cols[k], k == 0 ? d.$1.$1 : d.$1.$2, fs);
      final y0 = r.top + fs + 24;
      final rh = (r.bottom - y0 - 4) / 3;
      for (var i = 0; i < 3; i++) {
        _dt(c, d.$2[k][i], Offset(r.center.dx, y0 + rh * (i + .5)), size: fs - .5, color: _ink, maxW: r.width - 10);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TwoPainter o) => o.s != s || o.kind != kind;
}

// ───────────────────────── 세월 보내기(움직임): 일하는 사람은 줄고 노인은 늘어요 ─────────────────────────

class _AgeFigure extends StatefulWidget {
  const _AgeFigure();
  @override
  State<_AgeFigure> createState() => _AgeFigureState();
}

class _AgeFigureState extends State<_AgeFigure> with SingleTickerProviderStateMixin, _OneShot<_AgeFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3000);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => Stack(children: [
          Positioned.fill(child: _Direct(painter: (s) => _AgePainter(s, started ? t : 0))),
          Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '세월 보내기', done: finished, onTap: run))),
        ]),
      );
}

class _AgePainter extends CustomPainter {
  _AgePainter(this.s, this.t);
  final Size s;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    const g = 6.0;
    final top = 50.0;
    final rowH = (s.height - top - g * 3) / 2;
    final labW = fs * 7.0;
    final r = (rowH * .3).clamp(6.0, 13.0);
    final rows = [(t >= .95 ? '일하는 사람 ↓' : '일하는 사람', _acc), (t >= .95 ? '노인 ↑' : '노인', _warm)];
    for (var i = 0; i < 2; i++) {
      final y = top + i * (rowH + g);
      final box = Rect.fromLTWH(g, y, s.width - g * 2, rowH);
      _box(c, box, rows[i].$2, radius: 12);
      _dt(c, rows[i].$1, Offset(box.left + labW / 2 + 4, box.center.dy), size: fs, color: rows[i].$2, maxW: labW);
      final x0 = box.left + labW + 14, x1 = box.right - 10;
      final step = (x1 - x0) / 6;
      for (var k = 0; k < 6; k++) {
        final shown = i == 0 ? (k < 3 ? 1.0 : 1 - t) : (k < 1 ? 1.0 : (k < 4 ? t : 0.0));
        if (shown <= 0) continue;
        c.drawCircle(Offset(x0 + step * (k + .5), box.center.dy), r, _fill(rows[i].$2.withValues(alpha: .15 + .8 * shown)));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AgePainter o) => o.t != t || o.s != s;
}

// ───────────────────────── 줄 그림: 사회 보장 · 행위 주체 · 국제 연합 ─────────────────────────

class _RowsPainter extends CustomPainter {
  const _RowsPainter(this.s, this.kind);
  final Size s;
  final String kind;

  static const _short = {'정부 간 국제기구': '국제기구', '국제 비정부 기구': '비정부 기구', '다국적 기업 · 개인': '다국적 기업', '안전 보장 이사회': '안보 이사회', '국제 사법 재판소': '사법 재판소'};

  // (이름, 긴 설명, 짧은 설명)
  static const data = <String, List<(String, String, String)>>{
    'ins': [
      ('사회 보험', '나누어 부담 (국민연금 · 건강 보험)', '나누어 부담해요'),
      ('공공 부조', '국가가 모두 부담 (기초 생활 보장)', '국가가 모두 부담해요'),
      ('사회 서비스', '돌봄 · 상담 도움 (노인 돌봄)', '돌봄 · 상담 도움'),
    ],
    'actors': [
      ('국가', '주권을 가진 각 나라', '주권을 가진 나라'),
      ('정부 간 국제기구', '국제 연합 · 세계 보건 기구', '국제 연합 등'),
      ('국제 비정부 기구', '국경 없는 의사회 · 그린피스', '국경 없는 의사회'),
      ('다국적 기업 · 개인', '여러 나라에서 활동하며 영향', '여러 나라 활동'),
    ],
    'un': [
      ('총회', '모든 회원국이 한 표씩 토의', '모든 회원국 토의'),
      ('안전 보장 이사회', '평화 · 안전 책임 (상임 이사국 5개국)', '평화 · 안전 책임'),
      ('국제 사법 재판소', '나라 사이 법적 분쟁 재판 (헤이그)', '법적 분쟁 재판'),
      ('사무국', '국제 연합의 행정 업무', '행정 업무'),
    ],
  };

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final rows = data[kind] ?? data['ins']!;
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

  static const names = ['변동과 국제 사회', '정보화와 사회 변동', '저출산 · 고령화와 보장', '국제 사회의 주체', '국제 연합과 갈등 해결', '중2 국제 거래와 환율', '고등 세계 시민', '고등 미래 사회', '고등 복지 국가'];
  static const kinds = [1, 1, 1, 1, 1, 0, 2, 2, 2];
  static const cells = [(1, 1), (0, 0), (2, 0), (0, 2), (2, 2), (1, 0), (1, 2), (0, 1), (2, 1)];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (3, 5), (4, 6), (0, 7), (2, 8)];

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
