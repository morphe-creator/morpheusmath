/// 중사1-07 문화의 의미와 다양성 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:cu_xxx:값 | 설명` 으로 부른다. [registerMidSocMs107Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(세대가 쌓이며 전해지는 문화)은 짧은 애니메이션,
///   나머지(문화의 범위 · 다섯 속성 · 환경과 문화 · 세 가지 태도 · 연관관계)는 정지 그림(삽화)이다.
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
import 'ms107_devices.dart';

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
const kMidSocMs107FigureNames = ['cu_circles', 'cu_attr', 'cu_env', 'cu_stance', 'cu_stack', 'cu_links', 'cu_chain', 'cu_contrast', 'cu_whatif'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs107Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('cu_circles', (c, f) => _Direct(painter: (s) => _CirclesPainter(s)));
  ElemExternalFigures.register('cu_attr', (c, f) => _Direct(painter: (s) => _AttrPainter(s)));
  ElemExternalFigures.register('cu_env', (c, f) => _Direct(painter: (s) => _EnvPainter(s)));
  ElemExternalFigures.register('cu_stance', (c, f) => _Direct(painter: (s) => _StancePainter(s)));
  ElemExternalFigures.register('cu_stack', (c, f) => const _StackFigure());
  ElemExternalFigures.register('cu_links', (c, f) => _Direct(painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9)));
  ElemExternalFigures.register('cu_chain', (c, f) {
    final spec = ms107Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('cu-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('cu_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms107Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('cu_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms107WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('cu-do-$label'),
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
String? ms107FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms107FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

// ───────────────────────── 문화의 범위(삽화) ─────────────────────────

class _CirclesPainter extends CustomPainter {
  const _CirclesPainter(this.s);
  final Size s;

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final w = s.width, h = s.height;
    final big = Rect.fromLTWH(6, 4, w * .63, h - 8);
    c.drawOval(big, _fill(_acc.withValues(alpha: .09)));
    c.drawOval(big, _stroke(_acc, 2.2));
    final cx = big.center.dx, tw = big.width * .82;
    _dt(c, '넓은 의미의 문화', Offset(cx, h * .17), size: fs + 1, color: _acc, maxW: tw);
    _dt(c, '먹고 입고 사는 방식', Offset(cx, h * .33), size: fs, maxW: tw);
    _dt(c, '언어 · 종교 · 가치관 · 예절', Offset(cx, h * .48), size: fs, maxW: tw);
    final small = Rect.fromCenter(center: Offset(cx, h * .75), width: big.width * .52, height: h * .36);
    c.drawOval(small, _fill(Colors.white));
    c.drawOval(small, _stroke(_green, 2));
    _dt(c, '좁은 의미', Offset(cx, small.center.dy - fs * .62), size: fs, color: _green, maxW: small.width * .8);
    _dt(c, '예술 · 교양', Offset(cx, small.center.dy + fs * .62), size: fs, color: _green, maxW: small.width * .8);
    final box = Rect.fromLTRB(big.right + 8, 4, w - 6, h - 4);
    _box(c, box, _line, radius: 10);
    _dt(c, '문화가 아닌 것', Offset(box.center.dx, h * .17), size: fs, color: _warm, maxW: box.width - 8);
    _dpill(c, Rect.fromCenter(center: Offset(box.center.dx, h * .44), width: box.width - 14, height: fs + 9), _warm, '타고난 본능', fs - .5);
    _dpill(c, Rect.fromCenter(center: Offset(box.center.dx, h * .72), width: box.width - 14, height: fs + 9), _warm, '혼자만의 버릇', fs - .5);
  }

  @override
  bool shouldRepaint(covariant _CirclesPainter o) => o.s != s;
}

// ───────────────────────── 문화의 다섯 속성(삽화) ─────────────────────────

class _AttrPainter extends CustomPainter {
  const _AttrPainter(this.s);
  final Size s;

  @override
  void paint(Canvas c, Size size) {
    final fs = (s.width / 33).clamp(12.0, 24.0);
    final roomy = s.width >= 330;
    const rows = <(String, String, String)>[
      ('학습성', '배워서 익혀요', '젓가락질'),
      ('공유성', '함께 지녀요', '설날 떡국'),
      ('축적성', '쌓여서 전해져요', '인쇄술 → 컴퓨터'),
      ('변동성', '시간 따라 바뀌어요', '혼례 → 결혼식'),
      ('전체성', '함께 바뀌어요', '스마트폰 → 생활'),
    ];
    const g = 4.0;
    final rh = (s.height - g * 6) / 5;
    final pw = fs * 4.4;
    for (var i = 0; i < rows.length; i++) {
      final r = Rect.fromLTWH(g, g + i * (rh + g), s.width - g * 2, rh);
      _dpill(c, Rect.fromLTWH(r.left, r.top, pw, rh), _acc, rows[i].$1, fs);
      final exW = roomy ? r.width * .38 : r.width - pw - 6;
      final ex = Rect.fromLTWH(r.right - exW, r.top, exW, rh);
      _box(c, ex, _line, radius: rh / 2.4);
      _dt(c, rows[i].$3, ex.center, size: fs - .5, color: _soft, maxW: ex.width - 8);
      if (roomy) {
        final dx = r.left + pw + 6, dw = ex.left - 6 - dx;
        _dt(c, rows[i].$2, Offset(dx + dw / 2, r.center.dy), size: fs, maxW: dw);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AttrPainter o) => o.s != s;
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
    text: TextSpan(text: t, style: TextStyle(fontFamily: ms107FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: size, color: color, fontWeight: w, height: 1.15)),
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

class _EnvPainter extends CustomPainter {
  const _EnvPainter(this.s);
  final Size s;

  static const rows = <(String, String, String)>[
    ('추운 지역', '털옷 · 두꺼운 벽', '자연환경'),
    ('건조 지역', '긴 옷 · 흙벽집', '자연환경'),
    ('열대 지역', '얇은 옷 · 띄운 집', '자연환경'),
    ('이슬람 신자', '히잡 · 할랄 음식', '종교'),
  ];

  void _icon(Canvas c, int i, Rect at) {
    c.save();
    c.translate(at.left, at.top);
    c.scale(at.width / 76, at.height / 66);
    final icon = const Rect.fromLTWH(0, 0, 76, 66);
    c.clipRRect(RRect.fromRectAndRadius(icon, const Radius.circular(8)));
      switch (i) {
        case 0: // 눈 쌓인 땅 + 눈송이
          c.drawRect(icon, _fill(_seaSoft));
          c.drawRect(Rect.fromLTRB(icon.left, icon.bottom - 18, icon.right, icon.bottom), _fill(Colors.white));
          for (var k = 0; k < 6; k++) {
            c.drawCircle(Offset(icon.left + 10 + k * 12.0, icon.top + 12 + (k % 3) * 16.0), 2.6, _fill(Colors.white));
          }
        case 1: // 해 + 모래 언덕
          c.drawRect(icon, _fill(const Color(0xFFFBEFD0)));
          c.drawCircle(Offset(icon.right - 20, icon.top + 18), 11, _fill(const Color(0xFFF2B33D)));
          final dune = Path()
            ..moveTo(icon.left, icon.bottom)
            ..quadraticBezierTo(icon.left + 28, icon.bottom - 34, icon.center.dx + 6, icon.bottom - 12)
            ..quadraticBezierTo(icon.right - 14, icon.bottom - 26, icon.right, icon.bottom - 8)
            ..lineTo(icon.right, icon.bottom)
            ..close();
          c.drawPath(dune, _fill(const Color(0xFFE9CE8E)));
        case 2: // 빗줄기 + 기둥 위 집
          c.drawRect(icon, _fill(const Color(0xFFDDEFD5)));
          for (var k = 0; k < 5; k++) {
            c.drawLine(Offset(icon.left + 8 + k * 14.0, icon.top + 6), Offset(icon.left + 4 + k * 14.0, icon.top + 18), _stroke(_sea, 1.8));
          }
          c.drawRect(Rect.fromLTWH(icon.center.dx - 18, icon.bottom - 40, 36, 20), _fill(_landSoft));
          c.drawLine(Offset(icon.center.dx - 22, icon.bottom - 40), Offset(icon.center.dx, icon.bottom - 54), _stroke(_land, 3));
          c.drawLine(Offset(icon.center.dx + 22, icon.bottom - 40), Offset(icon.center.dx, icon.bottom - 54), _stroke(_land, 3));
          c.drawLine(Offset(icon.center.dx - 12, icon.bottom - 20), Offset(icon.center.dx - 12, icon.bottom - 4), _stroke(_land, 3));
          c.drawLine(Offset(icon.center.dx + 12, icon.bottom - 20), Offset(icon.center.dx + 12, icon.bottom - 4), _stroke(_land, 3));
        default: // 초승달
          c.drawRect(icon, _fill(const Color(0xFFF7E4D8)));
          c.drawCircle(icon.center, 22, _fill(_warm));
          c.drawCircle(icon.center.translate(9, -4), 19, _fill(const Color(0xFFF7E4D8)));
          c.drawCircle(icon.center.translate(24, -18), 2.6, _fill(_warm));
      }
    c.restore();
  }

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final wideCells = s.width / s.height >= 1.8; // 낮고 넓은 칸: 2 × 2
    const g = 6.0;
    final cw = wideCells ? (s.width - g * 3) / 2 : s.width - g * 2;
    final ch = wideCells ? (s.height - g * 3) / 2 : (s.height - g * 5) / 4;
    for (var i = 0; i < 4; i++) {
      final col = i == 3 ? _warm : _acc;
      final r = wideCells ? Rect.fromLTWH(g + (i % 2) * (cw + g), g + (i ~/ 2) * (ch + g), cw, ch) : Rect.fromLTWH(g, g + i * (ch + g), cw, ch);
      _box(c, r, _line, radius: 10);
      final side = (ch - 12).clamp(24.0, 70.0);
      _icon(c, i, Rect.fromLTWH(r.left + 6, r.center.dy - side * .43, side * 1.15, side * .86));
      final tx = r.left + 6 + side * 1.15 + 6;
      final tw = r.right - 6 - tx;
      if (wideCells) {
        final cx = tx + tw / 2;
        _dt(c, rows[i].$1, Offset(cx, r.top + ch * .22), size: fs, color: col, maxW: tw);
        _dt(c, rows[i].$2, Offset(cx, r.top + ch * .52), size: fs - .5, maxW: tw);
        _dpill(c, Rect.fromCenter(center: Offset(cx, r.top + ch * .82), width: (fs * 5.6).clamp(0, tw), height: fs + 7), col, rows[i].$3, fs - 1);
      } else {
        final pw = fs * 5.8;
        final cx = tx + (tw - pw - 6) / 2;
        _dt(c, rows[i].$1, Offset(cx, r.top + ch * .3), size: fs, color: col, maxW: tw - pw - 6);
        _dt(c, rows[i].$2, Offset(cx, r.top + ch * .7), size: fs - .5, maxW: tw - pw - 6);
        _dpill(c, Rect.fromCenter(center: Offset(r.right - 6 - pw / 2, r.center.dy), width: pw, height: fs + 9), col, rows[i].$3, fs - 1);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EnvPainter o) => o.s != s;
}

// ───────────────────────── 문화를 바라보는 세 태도(삽화) ─────────────────────────

class _StancePainter extends CustomPainter {
  const _StancePainter(this.s);
  final Size s;

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    final roomy = s.width >= 330; // 넓으면 한 줄에 전체 설명, 좁으면 짧은 설명
    final rows = roomy
        ? const [('자문화 중심주의', '우리 것만 높여요'), ('문화 사대주의', '남의 것만 높여요'), ('문화 상대주의', '그 사회 속에서 이해해요'), ('보편 윤리', '생명 · 자유 · 평등은 지켜요')]
        : const [('자문화 중심주의', '우리 것만'), ('문화 사대주의', '남의 것만'), ('문화 상대주의', '이해하기'), ('보편 윤리', '인권은 지키기')];
    const g = 5.0;
    final rh = (s.height - g * 5) / 4;
    final cols = [_warm, _cold, _acc, _ok];
    for (var i = 0; i < 4; i++) {
      final r = Rect.fromLTWH(g, g + i * (rh + g), s.width - g * 2, rh);
      final solid = i >= 2;
      _box(c, r, cols[i], solid: solid, radius: 9);
      _dt(c, '${rows[i].$1}: ${rows[i].$2}', r.center, size: fs, color: solid ? Colors.white : cols[i], maxW: r.width - 8);
    }
  }

  @override
  bool shouldRepaint(covariant _StancePainter o) => o.s != s;
}

// ───────────────────────── 연관 지도(칸 크기 그대로) ─────────────────────────

class _LinksDirect extends CustomPainter {
  const _LinksDirect(this.s, this.revealed);
  final Size s;
  final int revealed;

  static const names = ['문화의 의미와 다양성', '문화의 의미 · 속성', '환경과 문화 다양성', '자문화 · 사대주의', '상대주의와 보편 윤리', '중1 기후와 주민 생활', '중1 인권과 헌법', '고등 통합사회 문화', '다문화 사회와 공존'];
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

// ───────────────────────── 세대가 쌓여요: 축적성(움직임) ─────────────────────────

class _StackFigure extends StatefulWidget {
  const _StackFigure();
  @override
  State<_StackFigure> createState() => _StackFigureState();
}

class _StackFigureState extends State<_StackFigure> with SingleTickerProviderStateMixin, _OneShot<_StackFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3600);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => Stack(children: [
          Positioned.fill(child: _Direct(painter: (s) => _StackPainter(s, started ? t : 0))),
          Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '세대 더하기', done: finished, onTap: run))),
        ]),
      );
}

class _StackPainter extends CustomPainter {
  _StackPainter(this.s, this.t);
  final Size s;
  final double t;

  @override
  void paint(Canvas c, Size size) {
    final fs = _fs(s);
    const labels = <(String, String)>[('옛 세대', '손으로 쓴 편지'), ('부모 세대', '전화와 문자 메시지'), ('우리 세대', '메신저 · 영상 통화')];
    final cols = [const Color(0xFFB08A5A), const Color(0xFF6E9A68), const Color(0xFF4F86B8)];
    const g = 5.0;
    final top = 46.0, bottom = s.height - 3;
    final lh = ((bottom - top) - g * 2) / 3;
    final left = 26.0, right = s.width - 112;
    for (var i = 0; i < 3; i++) {
      final a = i == 0 ? 1.0 : ((t - (i - 1) / 2 * .6 - .1) / .3).clamp(0.0, 1.0);
      if (a <= 0) continue;
      final y = bottom - lh - i * (lh + g) + (1 - a) * 24;
      final r = Rect.fromLTWH(left, y, right - left, lh);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _fill(cols[i].withValues(alpha: .18 * a + .02)));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _stroke(cols[i].withValues(alpha: a), 2));
      _dt(c, labels[i].$1, Offset(r.left + r.width * .2, r.center.dy), size: fs, color: cols[i].withValues(alpha: a), maxW: r.width * .34);
      _dt(c, labels[i].$2, Offset(r.left + r.width * .64, r.center.dy), size: fs, color: _ink.withValues(alpha: a), maxW: r.width * .6);
    }
    if (t >= .95) {
      _arrow(c, Offset(14, bottom), Offset(14, top), _acc, w: 3);
      final px = right + 8, pw = s.width - px - 6;
      _dpill(c, Rect.fromLTWH(px, top + 2, pw, lh * .9), _acc, '쌓여서 전해져요', fs - 1);
      _dpill(c, Rect.fromLTWH(px, top + lh + g + 6, pw, lh * .9), _warm, '바뀌어요', fs - 1);
    }
  }

  @override
  bool shouldRepaint(covariant _StackPainter o) => o.t != t || o.s != s;
}
