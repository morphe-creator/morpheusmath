/// 중사2-06 국민 경제와 경제 성장 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 사회 그림.
///
/// 원고에서 `그림: ext:ge_xxx:값 | 설명` 으로 부른다. [registerMidSocMs206Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(단계마다 가치가 쌓이는 빵 · 시대마다 커지는 1인당 국내 총생산 · 돈만 늘 때 오르는 가격표)은 짧은 애니메이션,
///   나머지(국내 총생산 문제의 생산 단계 · 15세 이상 인구 나누기 · 연관관계)는 정지 그림(삽화)이다.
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
import 'ms206_devices.dart';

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
const kMidSocMs206FigureNames = ['ge_bread', 'ge_growth', 'ge_money', 'ge_steps', 'ge_people', 'ge_links', 'ge_chain', 'ge_contrast', 'ge_whatif', 'ge_gdp', 'ge_price', 'ge_wrap'];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSocMs206Figures() {
  if (_registered) return;
  _registered = true;
  ElemExternalFigures.register('ge_bread', (c, f) => const _BreadFigure());
  ElemExternalFigures.register('ge_growth', (c, f) => const _GrowthFigure());
  ElemExternalFigures.register('ge_money', (c, f) => const _MoneyFigure());
  ElemExternalFigures.register('ge_steps', (c, f) => const _Still(painter: _StepsPainter()));
  ElemExternalFigures.register('ge_people', (c, f) => const _Still(painter: _PeoplePainter()));
  ElemExternalFigures.register('ge_gdp', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'gdp')));
  ElemExternalFigures.register('ge_price', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'price')));
  ElemExternalFigures.register('ge_wrap', (c, f) => _Direct(painter: (s) => _RowsPainter(s, 'wrap')));
  ElemExternalFigures.register('ge_links', (c, f) => _Direct(painter: (s) => _LinksDirect(s, int.tryParse(_arg(f, 0, '9')) ?? 9)));
  ElemExternalFigures.register('ge_chain', (c, f) {
    final spec = ms206Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('ge-chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('ge_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: ms206Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('ge_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: ms206WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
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
        key: ValueKey('ge-do-$label'),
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
String? ms206FigureFont;

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: ms206FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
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

// ───────────────────────── 가치 더하기: 밀 → 밀가루 → 빵(움직임) ─────────────────────────

class _BreadFigure extends StatefulWidget {
  const _BreadFigure();
  @override
  State<_BreadFigure> createState() => _BreadFigureState();
}

class _BreadFigureState extends State<_BreadFigure> with SingleTickerProviderStateMixin, _OneShot<_BreadFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3600);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _BreadPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '가치 더하기', done: finished, onTap: run))),
        ),
      );
}

class _BreadPainter extends CustomPainter {
  _BreadPainter(this.t, {required this.started});
  final double t;
  final bool started;

  static const _names = ['밀', '밀가루', '빵'];
  static const _price = ['1,000원', '3,000원', '5,000원'];
  static const _add = [1000.0, 2000.0, 2000.0];
  static const _cols = [_green, _land, _warm];

  @override
  void paint(Canvas c, Size s) {
    const base = 206.0, unit = 0.022; // 1,000원 = 22칸
    for (var i = 0; i < 3; i++) {
      final cx = 80.0 + i * 120;
      _text(c, _names[i], Offset(cx, 224), size: 13.5);
      _text(c, _price[i], Offset(cx, 244), size: 12, color: _soft);
      if (i < 2) _arrow(c, Offset(cx + 34, 190), Offset(cx + 84, 190), _line, w: 2.2);
      // 이 단계까지 쌓인 가치: 앞 단계 몫(옅게) + 새로 더한 몫(진하게)
      final show = started ? ((t - i * .3) / .3).clamp(0.0, 1.0) : (i == 0 ? 0.0 : 0.0);
      var y = base;
      for (var k = 0; k <= i; k++) {
        final full = _add[k] * unit;
        final h = k < i ? (started && t >= i * .3 ? full : 0.0) : full * show;
        if (h <= 0) continue;
        final r = Rect.fromLTWH(cx - 26, y - h, 52, h);
        c.drawRect(r, _fill(k < i ? _cols[k].withValues(alpha: .28) : _cols[k].withValues(alpha: .85)));
        c.drawRect(r, _stroke(Colors.white, 1));
        y -= h;
      }
      if (show >= 1) _text(c, '+${(_add[i] / 1000).round()},000', Offset(cx + 46, y + _add[i] * unit / 2), size: 11, color: _cols[i]);
    }
    c.drawLine(const Offset(30, base), const Offset(370, base), _stroke(_line, 1.4));
    if (!started) {
      _text(c, '단계마다 새로 더해진 가치를 보세요', const Offset(200, 96), size: 12, color: _soft, maxW: 300);
      return;
    }
    if (t >= .98) {
      _pill(c, const Rect.fromLTWH(8, 64, 196, 30), _acc, '빵 5,000원만 세요', solid: true, size: 13);
      _pill(c, const Rect.fromLTWH(8, 102, 190, 30), _warm, '9,000원은 두 번 센 값', size: 12);
    }
  }

  @override
  bool shouldRepaint(covariant _BreadPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 우리나라 성장: 시대 넘기기(움직임) ─────────────────────────

class _GrowthFigure extends StatefulWidget {
  const _GrowthFigure();
  @override
  State<_GrowthFigure> createState() => _GrowthFigureState();
}

class _GrowthFigureState extends State<_GrowthFigure> with SingleTickerProviderStateMixin, _OneShot<_GrowthFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 4000);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _GrowthPainter(started ? t : 0, started: started),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '시대 넘기기', done: finished, onTap: run))),
        ),
      );
}

class _GrowthPainter extends CustomPainter {
  _GrowthPainter(this.t, {required this.started});
  final double t;
  final bool started;

  /// (시대, 대표 산업, 1인당 국내 총생산 어림, 10배 눈금 높이 0~3)
  static const _eras = <(String, String, String, double)>[
    ('1960년대', '섬유 · 신발', '100달러 안팎', 0),
    ('1970년대', '철강 · 조선', '약 1천 달러', 1),
    ('1990년대', '반도체', '약 1만 달러', 2),
    ('2010년대~', '인공 지능', '3만 달러 넘음', 2.5),
  ];

  @override
  void paint(Canvas c, Size s) {
    const base = 196.0;
    c.drawLine(const Offset(24, base), const Offset(376, base), _stroke(_line, 1.4));
    final shown = started ? (t * 4).clamp(0.0, 4.0) : 1.0;
    for (var i = 0; i < 4; i++) {
      final cx = 62.0 + i * 92;
      final on = (shown - i).clamp(0.0, 1.0);
      final e = _eras[i];
      _text(c, e.$1, Offset(cx, 212), size: 12.5, color: on > 0 ? _ink : _line);
      _text(c, e.$2, Offset(cx, 236), size: 11, color: on > 0 ? _acc : _line, maxW: 88);
      if (on <= 0) continue;
      final h = (14 + e.$4 * 32) * on;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx - 20, base - h, 40, h), const Radius.circular(4)), _fill(_acc.withValues(alpha: .25 + .2 * i)));
      if (on >= 1) _text(c, e.$3, Offset(cx, base - h - 12), size: 11, color: _ink, maxW: 90);
    }
    _text(c, '1인당 국내 총생산(어림) · 눈금은 10배씩', const Offset(200, 68), size: 11.5, color: _soft, maxW: 320);
  }

  @override
  bool shouldRepaint(covariant _GrowthPainter o) => o.t != t || o.started != started;
}

// ───────────────────────── 돈 더 풀기: 물건은 그대로, 돈만 두 배(움직임) ─────────────────────────

class _MoneyFigure extends StatefulWidget {
  const _MoneyFigure();
  @override
  State<_MoneyFigure> createState() => _MoneyFigureState();
}

class _MoneyFigureState extends State<_MoneyFigure> with SingleTickerProviderStateMixin, _OneShot<_MoneyFigure> {
  @override
  Duration get duration => const Duration(milliseconds: 3200);

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => _stage(
          _MoneyPainter(started ? t : 0),
          overlay: Positioned(left: 0, right: 0, top: 2, child: Center(child: _DoButton(label: '돈 더 풀기', done: finished, onTap: run))),
        ),
      );
}

class _MoneyPainter extends CustomPainter {
  _MoneyPainter(this.t);
  final double t;

  @override
  void paint(Canvas c, Size s) {
    // 왼쪽: 물건(그대로 5개)
    _box(c, const Rect.fromLTWH(14, 60, 176, 160), _line, radius: 12);
    _text(c, '물건', const Offset(102, 76), size: 13, color: _soft);
    for (var i = 0; i < 5; i++) {
      final r = Rect.fromLTWH(30 + (i % 3) * 52.0, 96 + (i ~/ 3) * 52.0, 40, 40);
      _box(c, r, _land, radius: 6);
      c.drawLine(Offset(r.left, r.top + 14), Offset(r.right, r.top + 14), _stroke(_land, 1.4));
    }
    _text(c, '5개 그대로', const Offset(102, 206), size: 11.5, color: _land);
    // 오른쪽: 돈(5 → 10)
    _box(c, const Rect.fromLTWH(210, 60, 176, 160), _line, radius: 12);
    _text(c, '사람들 손의 돈', const Offset(298, 76), size: 13, color: _soft);
    final coins = 5 + (5 * t).round();
    for (var i = 0; i < coins; i++) {
      final o = Offset(236 + (i % 5) * 31.0, 112 + (i ~/ 5) * 38.0);
      c.drawCircle(o, 12, _fill(i < 5 ? const Color(0xFFE8C766) : const Color(0xFFF2D98A)));
      c.drawCircle(o, 12, _stroke(const Color(0xFFB8922E), 1.6));
    }
    _text(c, t >= 1 ? '10개로 두 배' : '5개', const Offset(298, 206), size: 11.5, color: const Color(0xFFB8922E));
    // 가격표
    final price = 1000 + (1000 * t).round() ~/ 100 * 100;
    final txt = '물건 한 개 ${price ~/ 1000},${(price % 1000).toString().padLeft(3, '0')}원';
    _pill(c, const Rect.fromLTWH(110, 228, 180, 28), t >= 1 ? _warm : _acc, txt, solid: t >= 1, size: 12);
  }

  @override
  bool shouldRepaint(covariant _MoneyPainter o) => o.t != t;
}

// ───────────────────────── 국내 총생산 문제의 생산 단계(삽화) ─────────────────────────

class _StepsPainter extends CustomPainter {
  const _StepsPainter();

  @override
  void paint(Canvas c, Size s) {
    _box(c, const Rect.fromLTWH(8, 14, 384, 136), _acc, radius: 12);
    _pill(c, const Rect.fromLTWH(20, 4, 120, 22), _acc, '우리나라 안', solid: true, size: 11);
    const items = <(String, String)>[('밀', '20만 원'), ('밀가루', '50만 원'), ('빵', '80만 원')];
    for (var i = 0; i < 3; i++) {
      final r = Rect.fromLTWH(22 + i * 128.0, 42, 100, 84);
      _box(c, r, _land, radius: 10);
      _text(c, items[i].$1, Offset(r.center.dx, r.top + 28), size: 15);
      _text(c, items[i].$2, Offset(r.center.dx, r.top + 58), size: 13, color: _warm);
      if (i < 2) _arrow(c, Offset(r.right + 4, r.center.dy), Offset(r.right + 24, r.center.dy), _soft, w: 2.2);
    }
    final dash = _stroke(_sea, 2);
    const v = Rect.fromLTWH(96, 172, 208, 76);
    for (var x = v.left; x < v.right; x += 12) {
      c.drawLine(Offset(x, v.top), Offset(math.min(x + 6, v.right), v.top), dash);
      c.drawLine(Offset(x, v.bottom), Offset(math.min(x + 6, v.right), v.bottom), dash);
    }
    c.drawLine(Offset(v.left, v.top), Offset(v.left, v.bottom), dash);
    c.drawLine(Offset(v.right, v.top), Offset(v.right, v.bottom), dash);
    _pill(c, const Rect.fromLTWH(108, 162, 110, 22), _sea, '베트남 공장', solid: true, size: 11);
    _text(c, '휴대 전화 100만 원', const Offset(200, 216), size: 13.5, color: _sea, maxW: 190);
  }

  @override
  bool shouldRepaint(covariant _StepsPainter o) => false;
}

// ───────────────────────── 15세 이상 인구 나누기(삽화) ─────────────────────────

class _PeoplePainter extends CustomPainter {
  const _PeoplePainter();

  @override
  void paint(Canvas c, Size s) {
    void node(Rect r, Color col, String a, String b, {bool solid = false}) {
      _box(c, r, col, solid: solid, radius: 10);
      _text(c, a, Offset(r.center.dx, r.top + (b.isEmpty ? r.height / 2 : 20)), size: 13, color: solid ? Colors.white : col, maxW: r.width - 8);
      if (b.isNotEmpty) _text(c, b, Offset(r.center.dx, r.top + 42), size: 10.5, color: solid ? Colors.white : _soft, w: FontWeight.w700, maxW: r.width - 8);
    }

    const top = Rect.fromLTWH(130, 8, 140, 40);
    const act = Rect.fromLTWH(18, 82, 200, 58);
    const non = Rect.fromLTWH(238, 82, 150, 58);
    const emp = Rect.fromLTWH(18, 182, 94, 58);
    const une = Rect.fromLTWH(124, 182, 94, 58);
    node(top, _ink, '15세 이상 인구', '');
    node(act, _acc, '경제 활동 인구', '일할 뜻이 있음', solid: true);
    node(non, _soft, '비경제 활동 인구', '학생 · 은퇴 · 가사 등');
    node(emp, _ok, '취업자', '일하고 있음');
    node(une, _warm, '실업자', '일자리를 찾는 중');
    _arrow(c, top.bottomCenter, act.topCenter.translate(20, 0), _soft, w: 2);
    _arrow(c, top.bottomCenter, non.topCenter, _soft, w: 2);
    _arrow(c, act.bottomCenter.translate(-18, 0), emp.topCenter, _acc, w: 2);
    _arrow(c, act.bottomCenter.translate(18, 0), une.topCenter, _acc, w: 2);
  }

  @override
  bool shouldRepaint(covariant _PeoplePainter o) => false;
}


// ───────────────────────── 그림 모음: 국민 경제 ─────────────────────────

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
    text: TextSpan(text: t, style: TextStyle(fontFamily: ms206FigureFont, fontFamilyFallback: AppTypography.fontFallback, fontSize: size, color: color, fontWeight: w, height: 1.15)),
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
    'gdp': [
      ('최종 생산물', '올해 국내에서 새로 만든 것 · 중간재는 뺌', '새로 만든 것'),
      ('생산 장소', '국내에서 만든 것만 · 기준은 장소', '국내 생산'),
      ('시장 서비스', '거래된 서비스만 · 가사 노동은 뺌', '시장 거래'),
      ('새 집', '올해 지은 것만 · 중고 거래는 뺌', '올해 새것'),
    ],
    'price': [
      ('작년', '20000원 · 물가 지수 100(기준)', '100'),
      ('올해', '22000원 · 물가 지수 110', '110'),
      ('내년 예상', '24000원 · 물가 지수 120', '120'),
    ],
    'wrap': [
      ('기술 혁신', '생산 증가 → 성장 · 열매 나누기', '성장'),
      ('돈이 늘어남', '물가 상승 → 이자율 인상 등', '물가'),
      ('경기 침체', '경기적 실업 → 공공 투자', '경기적'),
      ('산업 변화', '구조적 실업 → 직업 훈련', '구조적'),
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

  static const names = ['국민 경제', '국내 총생산', '경제 성장', '물가', '실업', '시장과 가격', '국제 거래와 환율', '고등 시장 경제', '고등 경제 정책'];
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
