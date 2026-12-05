/// 중과 (8) 물질의 특성 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:sci_xxx:값 | 설명` 으로 부른다. [registerMidSciG2u08Figures] 가 등록한다.
/// - 움직임이 있어야 이해되는 곳(층이 나뉨 · 끓는 동안 온도 · 증류 · 크로마토그래피 · 식으면 결정)은 짧은 애니메이션,
///   나머지는 정지 그림(삽화)이다. 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 끝 모습만 바로 그린다.
/// - 직접 해 보기(저어 보기 · 마개 열기 · 돌 넣기)는 그림 안 단추로 하고, 건너뛰어도 다음으로 갈 수 있다(질문은 호롱이 말에서).
/// - 그림 속 글자는 짧은 이름표(물 · 식용유 · 78 °C 등)만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../common.dart' show gFont, gFontFallback;
import '../../graph.dart' show monotoneSlopes, plotPath;
import '../../template/spec.dart' show SciGrade;
import 'g2u08_devices.dart';

/// 과학 2 학년 색(단원 지도 · 노드와 같은 색).
final Color _acc = SciGrade.g2.color;

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _glass = Color(0xFF9DB3C4);
const _water = Color(0xFF8FC1E3);
const _oil = Color(0xFFF2D46B);
const _honey = Color(0xFFC98A2B);
const _salt = Color(0xFF6FA5D2);
const _paper = Color(0xFFFFFDF8);
const _red = Color(0xFFD9442B);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSciG2u08FigureNames = [
  'sci_cup', 'sci_cylinder', 'sci_cubes', 'sci_heat', 'sci_particles', 'sci_dissolve', 'sci_solcurve',
  'sci_cool', 'sci_gas', 'sci_distill', 'sci_tower', 'sci_chroma', 'sci_methods', 'sci_links',
  'sci_chain', 'sci_contrast', 'sci_whatif',
  'u08_br_bottle',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSciG2u08Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  ElemExternalFigures.register('sci_cup', (c, f) => _CupFigure(mode: _arg(f, 0, 'tower')));
  ElemExternalFigures.register('sci_cylinder', (c, f) => const _CylinderFigure());
  ElemExternalFigures.register('sci_cubes', (c, f) => const _Still(painter: _CubesPainter()));
  ElemExternalFigures.register('sci_heat', (c, f) => _Anim(key: ValueKey('heat-${f.args}'), ms: 2600, paint: (t) => _HeatPainter(_arg(f, 0, 'pure'), t)));
  ElemExternalFigures.register('sci_particles', (c, f) => _Still(painter: _ParticlesPainter(_arg(f, 0, 'all'))));
  ElemExternalFigures.register('sci_dissolve', (c, f) => _Anim(key: const ValueKey('dissolve'), ms: 3000, paint: (t) => _DissolvePainter(t)));
  ElemExternalFigures.register('sci_solcurve', (c, f) => _Anim(
        key: ValueKey('sol-${f.args}'),
        ms: f.args.length >= 2 ? 2400 : 1400,
        paint: (t) => _SolCurvePainter(t, hi: int.tryParse(_arg(f, 0, '')), lo: int.tryParse(_arg(f, 1, '')), water: int.tryParse(_arg(f, 2, '100')) ?? 100, quiz: _arg(f, 3, '') == 'q'),
      ));
  ElemExternalFigures.register('sci_cool', (c, f) => _Anim(key: const ValueKey('cool'), ms: 3000, paint: (t) => _CoolPainter(t)));
  ElemExternalFigures.register('sci_gas', (c, f) => _Anim(key: const ValueKey('gas'), ms: 2800, loop: true, paint: (t) => _GasPainter(t)));
  ElemExternalFigures.register('sci_distill', (c, f) => _Anim(key: const ValueKey('distill'), ms: 4200, paint: (t) => _DistillPainter(t)));
  ElemExternalFigures.register('sci_tower', (c, f) => const _Still(painter: _TowerPainter()));
  ElemExternalFigures.register('sci_chroma', (c, f) => _Anim(key: const ValueKey('chroma'), ms: 4000, paint: (t) => _ChromaPainter(t)));
  ElemExternalFigures.register('sci_methods', (c, f) => const _Still(painter: _MethodsPainter()));
  ElemExternalFigures.register('sci_links', (c, f) => _LinksFigure(revealed: int.tryParse(_arg(f, 0, '9')) ?? 9));
  ElemExternalFigures.register('sci_chain', (c, f) {
    final spec = g2u08Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('sci_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: g2u08Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
  ElemExternalFigures.register('sci_whatif', (c, f) =>
      _Card(child: CausalWhatIfCard(spec: g2u08WhatIfs[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c))));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;

// ───────────────────────── 공용 틀 ─────────────────────────

/// 인과 카드(사슬 · 대비 · 만약)는 칸 안에서 위아래로 스크롤한다.
class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

/// 400 × 260 설계 칸을 비율 그대로 줄이거나 늘린다(폰 · 태블릿 같은 모양).
Widget _stage(CustomPainter p, {Widget? overlay}) => ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 한 번 움직이고 멈추는 그림(↻ 다시 보기). [loop]이면 계속 돈다(움직임 줄이기면 멈춘 끝 모습).
class _Anim extends StatefulWidget {
  const _Anim({super.key, required this.ms, required this.paint, this.loop = false});
  final int ms;
  final CustomPainter Function(double t) paint;
  final bool loop;
  @override
  State<_Anim> createState() => _AnimState();
}

class _AnimState extends State<_Anim> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _play();
    }
  }

  void _play() {
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else if (widget.loop) {
      _c.repeat();
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _stage(
          widget.paint(widget.loop ? _c.value : Curves.easeInOut.transform(_c.value)),
          overlay: widget.loop ? null : Positioned(right: 0, top: 0, child: _ReplayButton(onTap: _play)),
        ),
      );
}

class _ReplayButton extends StatelessWidget {
  const _ReplayButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton(
        key: const ValueKey('sci-fig-replay'),
        tooltip: '다시 보기',
        visualDensity: VisualDensity.compact,
        onPressed: onTap,
        icon: const Icon(Icons.replay_rounded, size: 22, color: _ink),
      );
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
        key: ValueKey('sci-do-$label'),
        style: FilledButton.styleFrom(
          backgroundColor: done ? const Color(0xFFE5F4EC) : _acc,
          foregroundColor: done ? const Color(0xFF1B5E20) : Colors.white,
          minimumSize: Size(0, 40 * k),
          padding: EdgeInsets.symmetric(horizontal: 14 * k),
          shape: const StadiumBorder(),
        ),
        onPressed: onTap,
        icon: Icon(done ? Icons.replay_rounded : Icons.touch_app_rounded, size: 18 * k),
        label: Text(done ? '다시 해 보기' : label, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: 15 * k, fontWeight: FontWeight.w900)),
      );
}

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 200}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, [double w = 2]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

/// 비커(위가 열린 컵) 테두리.
void _beaker(Canvas c, Rect r) {
  final p = Path()
    ..moveTo(r.left, r.top)
    ..lineTo(r.left, r.bottom - 8)
    ..quadraticBezierTo(r.left, r.bottom, r.left + 8, r.bottom)
    ..lineTo(r.right - 8, r.bottom)
    ..quadraticBezierTo(r.right, r.bottom, r.right, r.bottom - 8)
    ..lineTo(r.right, r.top);
  c.drawPath(p, _stroke(_glass, 3));
}

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

// ───────────────────────── 컵: 저어 보기 · 밀도 탑 · 달걀 · 분별 깔때기 ─────────────────────────

class _CupFigure extends StatefulWidget {
  const _CupFigure({required this.mode});
  final String mode; // stir · tower · egg · funnel
  @override
  State<_CupFigure> createState() => _CupFigureState();
}

class _CupFigureState extends State<_CupFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: _interactive ? 3200 : 2400));
  bool _did = false;
  bool _started = false;

  bool get _interactive => widget.mode == 'stir' || widget.mode == 'funnel';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!_interactive) _run();
  }

  void _run() {
    _did = true;
    if (ElemPageMotion.off(context)) {
      setState(() => _c.value = 1);
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final painter = switch (widget.mode) {
            'stir' => _StirPainter(_did ? t : -1),
            'egg' => _EggPainter(t),
            'funnel' => _FunnelPainter(_did ? t : 0),
            _ => _TowerCupPainter(t),
          };
          return _stage(
            painter,
            overlay: _interactive
                ? Positioned(
                    left: 0,
                    right: 0,
                    bottom: 4,
                    child: Center(
                      child: _DoButton(
                        label: widget.mode == 'stir' ? '저어 보기' : '마개 열기',
                        done: _did && t >= 1,
                        onTap: _run,
                      ),
                    ),
                  )
                : Positioned(right: 0, top: 0, child: _ReplayButton(onTap: _run)),
          );
        },
      );
}

/// 식용유와 물: t < 0 = 처음(두 층), 0 ~ .3 = 저어서 섞임, .3 ~ 1 = 기름방울이 떠올라 다시 두 층.
class _StirPainter extends CustomPainter {
  _StirPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final r = const Rect.fromLTWH(140, 40, 120, 170);
    final top = r.top + 30;
    final mid = top + 45; // 기름 45 · 물 95
    final rng = math.Random(7);
    if (t < 0) {
      c.drawRect(Rect.fromLTRB(r.left, top, r.right, mid), _fill(_oil));
      c.drawRect(Rect.fromLTRB(r.left, mid, r.right, r.bottom), _fill(_water));
    } else {
      final mix = t < .3 ? _seg(t, 0, .12) : 1 - _seg(t, .3, 1);
      c.drawRect(Rect.fromLTRB(r.left, top, r.right, r.bottom), _fill(Color.lerp(_water, const Color(0xFFC9D9A8), mix * .8)!));
      final layer = _seg(t, .35, 1);
      c.drawRect(Rect.fromLTRB(r.left, top, r.right, top + 45 * layer), _fill(_oil));
      // 떠오르는 기름방울
      for (var i = 0; i < 26; i++) {
        final x = r.left + 10 + rng.nextDouble() * (r.width - 20);
        final y0 = top + 20 + rng.nextDouble() * (r.height - 50);
        final rise = _seg(t, .3 + i * .01, .95);
        final y = y0 - (y0 - top - 20) * rise;
        final a = (1 - _seg(t, .85, 1)) * (t < .1 ? _seg(t, 0, .1) : 1);
        if (a > 0) c.drawCircle(Offset(x, y), 5, _fill(_oil.withValues(alpha: a)));
      }
      if (t < .3) {
        // 숟가락
        final ang = t * 40;
        final cx = r.center.dx + math.cos(ang) * 30;
        c.drawLine(Offset(cx, r.top - 20), Offset(cx + 6, r.bottom - 30), _stroke(const Color(0xFF8A8A8A), 5));
      }
    }
    _beaker(c, r);
    _text(c, '식용유', Offset(r.right + 34, top + 22), color: _soft);
    _text(c, '물', Offset(r.right + 26, mid + 40), color: _soft);
  }

  @override
  bool shouldRepaint(covariant _StirPainter o) => o.t != t;
}

/// 꿀 · 물 · 식용유 탑에 코르크 · 얼음 · 방울토마토 · 볼트가 떨어져 제자리에 멈춘다.
class _TowerCupPainter extends CustomPainter {
  _TowerCupPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(120, 30, 160, 200);
    const top = 70.0, oilB = 115.0, waterB = 170.0;
    c.drawRect(const Rect.fromLTRB(120, top, 280, oilB), _fill(_oil));
    c.drawRect(const Rect.fromLTRB(120, oilB, 280, waterB), _fill(_water));
    c.drawRect(const Rect.fromLTRB(120, waterB, 280, 230), _fill(_honey));
    _beaker(c, r);
    // (x, 멈출 y, 색, 모양)
    final items = [
      (145.0, top + 6, const Color(0xFFB07A4A), 0), // 코르크: 식용유 위
      (180.0, oilB - 2, const Color(0xFFE9F4FB), 1), // 얼음: 식용유와 물 사이
      (215.0, waterB - 4, const Color(0xFFD9442B), 2), // 방울토마토: 물과 꿀 사이
      (250.0, 222.0, const Color(0xFF7D8590), 3), // 볼트: 바닥
    ];
    for (var i = 0; i < items.length; i++) {
      final (x, stopY, col, shape) = items[i];
      final k = _seg(t, i * .12, .55 + i * .12);
      final y = 10 + (stopY - 10) * Curves.easeOut.transform(k);
      switch (shape) {
        case 0:
          c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, y), width: 22, height: 14), const Radius.circular(4)), _fill(col));
        case 1:
          c.drawRect(Rect.fromCenter(center: Offset(x, y), width: 18, height: 18), _fill(col));
          c.drawRect(Rect.fromCenter(center: Offset(x, y), width: 18, height: 18), _stroke(_glass, 1.5));
        case 2:
          c.drawCircle(Offset(x, y), 9, _fill(col));
        default:
          c.drawRect(Rect.fromCenter(center: Offset(x, y - 6), width: 10, height: 14), _fill(col));
          c.drawRect(Rect.fromCenter(center: Offset(x, y - 14), width: 18, height: 5), _fill(col));
      }
    }
    _text(c, '식용유 약 0.9', const Offset(342, 92), size: 12, color: _soft);
    _text(c, '물 1.0', const Offset(330, 142), size: 12, color: _soft);
    _text(c, '꿀 약 1.4', const Offset(334, 200), size: 12, color: _soft);
    _text(c, '(g/mL)', const Offset(56, 240), size: 11, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _TowerCupPainter o) => o.t != t;
}

/// 맹물과 진한 소금물에 달걀을 넣으면: 맹물에서는 가라앉고 소금물에서는 뜬다.
class _EggPainter extends CustomPainter {
  _EggPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    for (final (i, col, stop, name) in [(0, _water, 196.0, '물'), (1, _salt, 92.0, '진한 소금물')]) {
      final r = Rect.fromLTWH(70.0 + i * 160, 60, 110, 150);
      c.drawRect(Rect.fromLTRB(r.left, r.top + 18, r.right, r.bottom), _fill(col));
      final k = Curves.easeOut.transform(_seg(t, .1 + i * .1, .8 + i * .1));
      final y = 30 + (stop - 30) * k;
      c.drawOval(Rect.fromCenter(center: Offset(r.center.dx, y), width: 30, height: 38), _fill(const Color(0xFFF7EBD8)));
      c.drawOval(Rect.fromCenter(center: Offset(r.center.dx, y), width: 30, height: 38), _stroke(const Color(0xFFBFA47E), 1.5));
      _beaker(c, r);
      _text(c, name, Offset(r.center.dx, 232), color: _soft);
    }
  }

  @override
  bool shouldRepaint(covariant _EggPainter o) => o.t != t;
}

/// 분별 깔때기: 마개를 열면 아래층(물)만 비커로 빠지고 식용유는 남는다.
class _FunnelPainter extends CustomPainter {
  _FunnelPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final drain = _seg(t, .1, .9);
    // 깔때기 몸통(위 넓고 아래 좁음)
    final body = Path()
      ..moveTo(150, 20)
      ..lineTo(250, 20)
      ..lineTo(250, 70)
      ..lineTo(208, 150)
      ..lineTo(192, 150)
      ..lineTo(150, 70)
      ..close();
    c.save();
    c.clipPath(body);
    final waterTop = 85 + 65 * drain; // 물 위쪽 경계가 내려간다
    c.drawRect(Rect.fromLTRB(140, waterTop - 40, 260, waterTop), _fill(_oil));
    c.drawRect(Rect.fromLTRB(140, waterTop, 260, 150), _fill(_water));
    c.restore();
    c.drawPath(body, _stroke(_glass, 3));
    c.drawLine(const Offset(200, 150), const Offset(200, 185), _stroke(_glass, 4));
    // 마개
    c.drawRect(Rect.fromCenter(center: const Offset(200, 165), width: drain > 0 && drain < 1 ? 6 : 18, height: 6), _fill(_red));
    // 떨어지는 물
    if (drain > 0 && drain < 1) {
      for (var i = 0; i < 3; i++) {
        final y = 190 + ((t * 600 + i * 12) % 30);
        c.drawCircle(Offset(200, y), 3, _fill(_water));
      }
    }
    const b = Rect.fromLTWH(160, 205, 80, 50);
    c.drawRect(Rect.fromLTRB(b.left, b.bottom - 40 * drain, b.right, b.bottom), _fill(_water));
    _beaker(c, b);
    _text(c, '식용유', const Offset(305, 60), color: _soft);
    _text(c, '물', const Offset(300, 120), color: _soft);
  }

  @override
  bool shouldRepaint(covariant _FunnelPainter o) => o.t != t;
}

// ───────────────────────── 눈금실린더: 돌을 넣으면 50 → 70 mL ─────────────────────────

class _CylinderFigure extends StatefulWidget {
  const _CylinderFigure();
  @override
  State<_CylinderFigure> createState() => _CylinderFigureState();
}

class _CylinderFigureState extends State<_CylinderFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
  bool _did = false;

  void _run() {
    _did = true;
    if (ElemPageMotion.off(context)) {
      setState(() => _c.value = 1);
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (context, _) => _stage(
          _CylinderPainter(_did ? _c.value : 0),
          overlay: Positioned(left: 0, right: 0, bottom: 4, child: Center(child: _DoButton(label: '돌 넣기', done: _did && _c.value >= 1, onTap: _run))),
        ),
      );
}

class _CylinderPainter extends CustomPainter {
  _CylinderPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    // 눈금 0~100 mL: y = 210 - mL * 1.7
    double y(double ml) => 210 - ml * 1.7;
    const r = Rect.fromLTRB(170, 25, 230, 210);
    final fall = Curves.easeIn.transform(_seg(t, 0, .5));
    final rise = _seg(t, .45, 1);
    final level = 50 + 20 * rise;
    c.drawRect(Rect.fromLTRB(r.left, y(level), r.right, r.bottom), _fill(_water));
    // 돌
    final sy = 10 + (y(0) - 22 - 10) * fall;
    c.drawOval(Rect.fromCenter(center: Offset(200, sy + 6), width: 34, height: 26), _fill(const Color(0xFF8C8177)));
    c.drawRect(r, _stroke(_glass, 3));
    for (var ml = 0; ml <= 100; ml += 10) {
      c.drawLine(Offset(r.right, y(ml.toDouble())), Offset(r.right + (ml % 50 == 0 ? 14 : 8), y(ml.toDouble())), _stroke(_soft, 1.4));
      if (ml % 20 == 0) _text(c, '$ml', Offset(r.right + 30, y(ml.toDouble())), size: 11, color: _soft);
    }
    _text(c, 'mL', const Offset(268, 20), size: 11, color: _soft);
    _text(c, '${level.round()} mL', Offset(110, y(level)), color: _red, size: 15);
    // 저울 값
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(300, 170, 80, 40), const Radius.circular(8)), _fill(const Color(0xFFEDE5D6)));
    _text(c, '돌 54 g', const Offset(340, 190), size: 14);
  }

  @override
  bool shouldRepaint(covariant _CylinderPainter o) => o.t != t;
}

// ───────────────────────── 같은 부피 상자 4개(정지) ─────────────────────────

class _CubesPainter extends CustomPainter {
  const _CubesPainter();
  @override
  void paint(Canvas c, Size s) {
    final items = [('나무', 5, const Color(0xFFC9A574)), ('물', 10, _water), ('알루미늄', 27, const Color(0xFFB8C0C8)), ('철', 79, const Color(0xFF6F7780))];
    for (var i = 0; i < items.length; i++) {
      final (name, g, col) = items[i];
      final x = 30.0 + i * 92;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 60, 70, 70), const Radius.circular(6)), _fill(col));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 60, 70, 70), const Radius.circular(6)), _stroke(_soft, 1.2));
      _text(c, name, Offset(x + 35, 40), size: 14);
      _text(c, '10 mL', Offset(x + 35, 95), size: 12, color: i == 3 ? Colors.white : _ink);
      // 질량 막대
      final h = g * 1.2;
      c.drawRect(Rect.fromLTWH(x + 20, 240 - h, 30, h), _fill(_acc.withValues(alpha: .75)));
      _text(c, '$g g', Offset(x + 35, 240 - h - 12), size: 13, color: _acc);
    }
  }

  @override
  bool shouldRepaint(covariant _CubesPainter o) => false;
}

// ───────────────────────── 가열 곡선 ─────────────────────────

/// 모드: pure(물 100 °C) · amount(100 mL · 200 mL) · flame(센 불 · 약한 불) · mix(물 · 소금물) · melt(팔미트산 양 다르게) · ethanol(에탄올 78 °C)
class _HeatPainter extends CustomPainter {
  _HeatPainter(this.mode, this.t);
  final String mode;
  final double t;

  static const _x0 = 55.0, _x1 = 380.0, _y0 = 225.0, _y1 = 20.0;

  @override
  void paint(Canvas c, Size s) {
    final maxT = mode == 'melt' ? 100.0 : 120.0;
    double px(double min) => _x0 + (_x1 - _x0) * min / 20;
    double py(double deg) => _y0 - (_y0 - _y1) * deg / maxT;
    final ax = _stroke(_ink, 1.6);
    c.drawLine(const Offset(_x0, _y0), const Offset(_x1, _y0), ax);
    c.drawLine(const Offset(_x0, _y0), const Offset(_x0, _y1), ax);
    for (var d = 0; d <= maxT; d += 20) {
      c.drawLine(Offset(_x0 - 4, py(d.toDouble())), Offset(_x0, py(d.toDouble())), ax);
      _text(c, '$d', Offset(_x0 - 18, py(d.toDouble())), size: 11, color: _soft);
    }
    _text(c, '온도(°C)', const Offset(_x0 + 4, 8), size: 11, color: _soft, center: false);
    _text(c, '가열 시간 →', const Offset(_x1 - 30, _y0 + 16), size: 11, color: _soft);
    // (이름, 점들(분, °C), 색)
    final lines = <(String, List<(double, double)>, Color)>[];
    switch (mode) {
      case 'amount':
        lines.add(('100 mL', [(0, 20), (6, 100), (13, 100)], _acc));
        lines.add(('200 mL', [(0, 20), (12, 100), (20, 100)], const Color(0xFFE07A2E)));
      case 'flame':
        lines.add(('센 불', [(0, 20), (5, 100), (13, 100)], _acc));
        lines.add(('약한 불', [(0, 20), (11, 100), (20, 100)], const Color(0xFFE07A2E)));
      case 'mix':
        lines.add(('물', [(0, 20), (7, 100), (16, 100)], _acc));
        lines.add(('소금물', [(0, 20), (7.6, 103), (12, 105), (16, 108), (20, 111)], const Color(0xFFE07A2E)));
      case 'melt':
        lines.add(('5 g', [(0, 30), (4, 63), (8, 63), (11, 85)], _acc));
        lines.add(('10 g', [(0, 30), (7, 63), (15, 63), (20, 82)], const Color(0xFFE07A2E)));
      case 'ethanol':
        lines.add(('에탄올', [(0, 20), (5, 78), (14, 78)], _acc));
        lines.add(('물', [(0, 20), (8, 100), (16, 100)], const Color(0xFF8E8E8E)));
      default:
        lines.add(('물', [(0, 20), (8, 100), (18, 100)], _acc));
    }
    final flatDeg = switch (mode) { 'melt' => 63.0, 'ethanol' => 78.0, 'mix' => 100.0, _ => 100.0 };
    // 평평한 구간 표시(점선)
    final dash = _stroke(_red.withValues(alpha: .7), 1.4);
    for (var x = _x0; x < _x1; x += 10) {
      c.drawLine(Offset(x, py(flatDeg)), Offset(x + 5, py(flatDeg)), dash);
    }
    _text(c, '${flatDeg.round()} °C', Offset(_x1 - 4, py(flatDeg) - 10), size: 12, color: _red);
    for (var li = 0; li < lines.length; li++) {
      final (name, raw, col) = lines[li];
      // 실제 가열 곡선처럼 매끄럽게: 점을 지나는 단조 3차 곡선을 촘촘히 나눠 그린다(평평한 구간과는 기울기 0으로 이어짐).
      final pts = _heatSmooth(raw);
      final path = Path();
      // 시간 t 만큼만 그린다(분 기준 0 ~ 20)
      final limit = 20 * t;
      Offset? last;
      for (var i = 0; i < pts.length; i++) {
        final (m, d) = pts[i];
        if (i == 0) {
          path.moveTo(px(m), py(d));
          last = Offset(px(m), py(d));
          continue;
        }
        final (pm, pd) = pts[i - 1];
        if (pm >= limit) break;
        final f = m <= limit ? 1.0 : (limit - pm) / (m - pm);
        final p = Offset(px(pm + (m - pm) * f), py(pd + (d - pd) * f));
        path.lineTo(p.dx, p.dy);
        last = p;
      }
      c.drawPath(path, _stroke(col, 3.2));
      if (last != null) {
        c.drawCircle(last, 4.5, _fill(col));
        if (t >= .98) _text(c, name, last + Offset(-6, li == 0 ? -14 : 14), size: 12, color: col, center: false);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatPainter o) => o.t != t || o.mode != mode;
}

/// 가열 곡선 점들을 단조 3차(Fritsch–Carlson)로 촘촘히 나눈 점들.
List<(double, double)> _heatSmooth(List<(double, double)> p) {
  if (p.length < 3) return p;
  final m = monotoneSlopes(p);
  final out = <(double, double)>[p.first];
  for (var i = 0; i < p.length - 1; i++) {
    final (x0, y0) = p[i];
    final (x1, y1) = p[i + 1];
    final h = x1 - x0;
    for (var k = 1; k <= 12; k++) {
      final u = k / 12;
      final h00 = 2 * u * u * u - 3 * u * u + 1, h10 = u * u * u - 2 * u * u + u;
      final h01 = -2 * u * u * u + 3 * u * u, h11 = u * u * u - u * u;
      out.add((x0 + h * u, h00 * y0 + h10 * h * m[i] + h01 * y1 + h11 * h * m[i + 1]));
    }
  }
  return out;
}

// ───────────────────────── 입자 모형(정지) ─────────────────────────

class _ParticlesPainter extends CustomPainter {
  const _ParticlesPainter(this.mode);
  final String mode; // all · pure · mix
  @override
  void paint(Canvas c, Size s) {
    final boxes = <(String, int)>[('순물질 (물)', 0), ('균일 혼합물 (소금물)', 1), ('불균일 혼합물 (흙탕물)', 2)];
    final show = mode == 'pure' ? boxes.take(1).toList() : (mode == 'mix' ? boxes.skip(1).toList() : boxes);
    final w = 380 / show.length;
    for (var i = 0; i < show.length; i++) {
      final (name, kind) = show[i];
      final r = Rect.fromLTWH(10 + i * w + 6, 30, w - 12, 170);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _fill(_paper));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(10)), _stroke(_glass, 2));
      final rng = math.Random(3 + kind);
      for (var k = 0; k < 28; k++) {
        double x = r.left + 10 + rng.nextDouble() * (r.width - 20);
        double y = r.top + 10 + rng.nextDouble() * (r.height - 20);
        var col = _water;
        var rad = 6.0;
        if (kind == 1 && k % 4 == 0) {
          col = const Color(0xFFE07A2E);
          rad = 5;
        }
        if (kind == 2 && k % 3 == 0) {
          col = const Color(0xFF9C7346);
          rad = 9;
          y = r.bottom - 14 - rng.nextDouble() * 40; // 흙은 아래로 몰림
        }
        c.drawCircle(Offset(x, y), rad, _fill(col));
      }
      _text(c, name, Offset(r.center.dx, 222), size: 13, maxW: w - 8);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter o) => o.mode != mode;
}

// ───────────────────────── 설탕이 녹아 퍼짐(용질 · 용매 · 용액) ─────────────────────────

class _DissolvePainter extends CustomPainter {
  _DissolvePainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(130, 40, 140, 170);
    c.drawRect(Rect.fromLTRB(r.left, r.top + 20, r.right, r.bottom), _fill(_water.withValues(alpha: .8)));
    final rng = math.Random(11);
    final spread = Curves.easeOut.transform(_seg(t, .15, 1));
    // 설탕 덩어리가 작아지고 입자가 퍼진다
    final lump = 30 * (1 - spread);
    if (lump > 1) c.drawRect(Rect.fromCenter(center: Offset(r.center.dx, r.bottom - 6 - lump / 2), width: lump, height: lump), _fill(Colors.white));
    for (var i = 0; i < 40; i++) {
      final tx = r.left + 10 + rng.nextDouble() * (r.width - 20);
      final ty = r.top + 30 + rng.nextDouble() * (r.height - 40);
      final sx = r.center.dx, sy = r.bottom - 10;
      final p = Offset(sx + (tx - sx) * spread, sy + (ty - sy) * spread);
      c.drawCircle(p, 3.2, _fill(Colors.white));
      c.drawCircle(p, 3.2, _stroke(const Color(0xFFB9C7D2), 1));
    }
    _beaker(c, r);
    _text(c, '설탕 = 용질', const Offset(330, 70), size: 13, color: _acc);
    _text(c, '물 = 용매', const Offset(330, 120), size: 13, color: _acc);
    _text(c, '설탕물 = 용액', const Offset(330, 170), size: 13, color: _acc);
  }

  @override
  bool shouldRepaint(covariant _DissolvePainter o) => o.t != t;
}

// ───────────────────────── 용해도 곡선(물질 A) ─────────────────────────

const kSolA = {0: 20, 20: 30, 40: 50, 60: 80, 80: 120};

class _SolCurvePainter extends CustomPainter {
  _SolCurvePainter(this.t, {this.hi, this.lo, this.water = 100, this.quiz = false});
  final double t;
  final int? hi, lo;
  final int water;

  /// 문제용: 식히는 움직임만 보이고 값(결정 g · 처음 g) 글은 쓰지 않는다(그림 단서 0).
  final bool quiz;

  static const _x0 = 60.0, _x1 = 360.0, _y0 = 220.0, _y1 = 20.0;
  double _px(double deg) => _x0 + (_x1 - _x0) * deg / 80;
  double _py(double g) => _y0 - (_y0 - _y1) * g / 130;

  @override
  void paint(Canvas c, Size s) {
    final ax = _stroke(_ink, 1.6);
    c.drawLine(const Offset(_x0, _y0), const Offset(_x1, _y0), ax);
    c.drawLine(const Offset(_x0, _y0), const Offset(_x0, _y1), ax);
    for (var d = 0; d <= 80; d += 20) {
      _text(c, '$d', Offset(_px(d.toDouble()), _y0 + 12), size: 11, color: _soft);
    }
    for (var g = 0; g <= 120; g += 20) {
      c.drawLine(Offset(_x0, _py(g.toDouble())), Offset(_x1, _py(g.toDouble())), _stroke(const Color(0xFFEDE5D6), 1));
      _text(c, '$g', Offset(_x0 - 16, _py(g.toDouble())), size: 11, color: _soft);
    }
    _text(c, '온도(°C)', const Offset(_x1 + 10, _y0 + 12), size: 11, color: _soft);
    _text(c, '물 100 g에 녹는 최대 양(g)', const Offset(_x0 + 4, 4), size: 11, color: _soft, center: false, maxW: 260);
    final pts = [for (final e in kSolA.entries) Offset(_px(e.key.toDouble()), _py(e.value.toDouble()))];
    // 표 점을 그대로 지나는 매끄러운 곡선(전에는 점 사이 가운데를 지나 점이 곡선에서 살짝 떨어져 보였다).
    final path = plotPath([for (final e in kSolA.entries) (e.key.toDouble(), e.value.toDouble())], (t, g) => Offset(_px(t), _py(g)), smooth: true);
    c.drawPath(path, _stroke(_acc, 3.2)..strokeJoin = StrokeJoin.round);
    for (final p in pts) {
      c.drawCircle(p, 4, _fill(_acc));
    }
    final h = hi, l = lo;
    if (h == null || l == null || !kSolA.containsKey(h) || !kSolA.containsKey(l)) return;
    final gh = kSolA[h]!.toDouble(), gl = kSolA[l]!.toDouble();
    // 높은 온도 점에서 왼쪽으로 식어 간다(녹은 양 그대로 → 곡선 만나면 넘친 만큼 결정)
    final cool = Curves.easeInOut.transform(_seg(t, .1, .7));
    final curDeg = h - (h - l) * cool;
    final dash = _stroke(_red, 2);
    final hx = _px(h.toDouble()), hy = _py(gh);
    final cx = _px(curDeg);
    for (var x = cx; x < hx; x += 9) {
      c.drawLine(Offset(x, hy), Offset(math.min(x + 5, hx), hy), dash);
    }
    c.drawCircle(Offset(cx, hy), 6, _fill(_red));
    if (t > .7) {
      final lx = _px(l.toDouble()), ly = _py(gl);
      final k = _seg(t, .7, 1);
      c.drawLine(Offset(lx, hy), Offset(lx, hy + (ly - hy) * k), _stroke(_red, 4));
      final per100 = (gh - gl).round();
      final total = per100 * water ~/ 100;
      if (!quiz) _text(c, water == 100 ? '결정 $per100 g' : '물 100 g당 $per100 g → 물 $water g이면 $total g', Offset(lx + 10, (hy + ly) / 2), size: 13, color: _red, center: false, maxW: 230);
      if (quiz) _text(c, '결정 ?', Offset(lx + 10, (hy + ly) / 2), size: 13, color: _red, center: false);
    }
    if (!quiz) _text(c, '${gh.round()} g', Offset(hx + 18, hy - 10), size: 12, color: _red);
  }

  @override
  bool shouldRepaint(covariant _SolCurvePainter o) => o.t != t || o.hi != hi || o.lo != lo || o.water != water || o.quiz != quiz;
}

// ───────────────────────── 식으면 결정(재결정) ─────────────────────────

class _CoolPainter extends CustomPainter {
  _CoolPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(140, 40, 120, 160);
    c.drawRect(Rect.fromLTRB(r.left, r.top + 20, r.right, r.bottom), _fill(Color.lerp(const Color(0xFFF6C3A0), _water, t)!));
    // 온도계
    final deg = 80 - 60 * t;
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(300, 40, 14, 150), const Radius.circular(7)), _stroke(_glass, 2));
    final h = 130 * deg / 100;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(303, 187 - h, 8, h), const Radius.circular(4)), _fill(_red));
    _text(c, '${deg.round()} °C', const Offset(345, 110), size: 15, color: _red);
    // 결정(질산 칼륨) — 식을수록 바닥에 쌓인다. 염화 나트륨(작은 주황 점)은 녹아 있는 채.
    final rng = math.Random(5);
    final n = (24 * _seg(t, .3, 1)).round();
    for (var i = 0; i < n; i++) {
      final x = r.left + 12 + rng.nextDouble() * (r.width - 24);
      final y = r.bottom - 8 - rng.nextDouble() * 22;
      final p = Path()
        ..moveTo(x, y - 6)
        ..lineTo(x + 5, y)
        ..lineTo(x, y + 6)
        ..lineTo(x - 5, y)
        ..close();
      c.drawPath(p, _fill(Colors.white));
      c.drawPath(p, _stroke(const Color(0xFF7FA6C6), 1));
    }
    final r2 = math.Random(9);
    for (var i = 0; i < 10; i++) {
      c.drawCircle(Offset(r.left + 12 + r2.nextDouble() * (r.width - 24), r.top + 40 + r2.nextDouble() * 80), 3, _fill(const Color(0xFFE07A2E)));
    }
    _beaker(c, r);
    _text(c, '질산 칼륨 결정', Offset(r.center.dx, 222), size: 12, color: _soft);
    _text(c, '염화 나트륨은 녹은 채', const Offset(70, 100), size: 11, color: const Color(0xFFE07A2E), maxW: 110);
  }

  @override
  bool shouldRepaint(covariant _CoolPainter o) => o.t != t;
}

// ───────────────────────── 기체 용해도: 찬 탄산음료 · 따뜻한 탄산음료 ─────────────────────────

class _GasPainter extends CustomPainter {
  _GasPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    for (final (i, name, n) in [(0, '차가울 때', 4), (1, '따뜻할 때', 16)]) {
      final r = Rect.fromLTWH(80.0 + i * 150, 50, 90, 160);
      c.drawRect(Rect.fromLTRB(r.left, r.top + 25, r.right, r.bottom), _fill(const Color(0xFFD7A15A).withValues(alpha: .55)));
      final rng = math.Random(20 + i);
      for (var k = 0; k < n; k++) {
        final x = r.left + 10 + rng.nextDouble() * (r.width - 20);
        final ph = (t + rng.nextDouble()) % 1.0;
        final y = r.bottom - 6 - ph * (r.height - 34);
        c.drawCircle(Offset(x, y), 3.5, _stroke(Colors.white, 1.6));
      }
      _beaker(c, r);
      _text(c, name, Offset(r.center.dx, 232), color: _soft);
    }
  }

  @override
  bool shouldRepaint(covariant _GasPainter o) => o.t != t;
}

// ───────────────────────── 증류(물 + 에탄올) ─────────────────────────

class _DistillPainter extends CustomPainter {
  _DistillPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    // 플라스크
    const fc = Offset(110, 165);
    c.drawCircle(fc, 42, _fill(_water.withValues(alpha: .25)));
    final liquid = Path()..addArc(Rect.fromCircle(center: fc, radius: 42), .25, math.pi - .5);
    c.drawPath(liquid, _fill(_water.withValues(alpha: .8)));
    c.drawCircle(fc, 42, _stroke(_glass, 3));
    c.drawLine(const Offset(110, 123), const Offset(110, 70), _stroke(_glass, 6));
    // 온도계 읽기: 0 ~ .3 오름, .3 ~ .8 78 °C 유지(에탄올), .8 ~ 1 다시 오름
    final deg = t < .3 ? 20 + 58 * _seg(t, 0, .3) : (t < .8 ? 78 : 78 + 22 * _seg(t, .8, 1));
    _text(c, '${deg.round()} °C', const Offset(60, 64), size: 15, color: _red);
    // 냉각관
    c.drawLine(const Offset(110, 80), const Offset(300, 150), _stroke(_glass, 8));
    c.drawLine(const Offset(160, 86), const Offset(270, 127), _stroke(const Color(0xFFBFE0F5), 18));
    // 불
    final fl = Path()
      ..moveTo(95, 230)
      ..quadraticBezierTo(110, 200 - 6 * math.sin(t * 40), 125, 230)
      ..close();
    c.drawPath(fl, _fill(const Color(0xFFF08A24)));
    // 김(기체)이 올라가 관을 따라간다
    if (t > .25 && t < .85) {
      for (var i = 0; i < 4; i++) {
        final k = ((t * 3 + i * .25) % 1.0);
        final p = Offset.lerp(const Offset(110, 120), const Offset(110, 82), _seg(k, 0, .3))! +
            (Offset.lerp(Offset.zero, const Offset(190, 70), _seg(k, .3, 1))!);
        c.drawCircle(p, 4, _fill(const Color(0xFFD4C3E8)));
      }
    }
    // 시험관에 모이는 액체(에탄올)
    const tube = Rect.fromLTWH(296, 150, 30, 80);
    final got = _seg(t, .35, .8);
    c.drawRect(Rect.fromLTRB(tube.left, tube.bottom - 60 * got, tube.right, tube.bottom), _fill(const Color(0xFFD4C3E8)));
    c.drawRect(tube, _stroke(_glass, 2.4));
    _text(c, '에탄올이 먼저', const Offset(312, 244), size: 12, color: _acc);
    _text(c, '물 + 에탄올', const Offset(110, 250), size: 12, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _DistillPainter o) => o.t != t;
}

// ───────────────────────── 원유 분별 증류탑(정지) ─────────────────────────

class _TowerPainter extends CustomPainter {
  const _TowerPainter();
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(150, 15, 90, 225);
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(18)), _fill(const Color(0xFFE9E4DA)));
    c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(18)), _stroke(_soft, 2));
    final parts = ['LPG', '휘발유', '등유', '경유', '중유', '아스팔트'];
    for (var i = 0; i < parts.length; i++) {
      final y = 35.0 + i * 36;
      c.drawLine(Offset(r.left + 8, y + 12), Offset(r.right - 8, y + 12), _stroke(_glass, 1.4));
      c.drawLine(Offset(r.right, y), Offset(r.right + 40, y), _stroke(_acc, 3));
      _text(c, parts[i], Offset(r.right + 80, y), size: 13);
    }
    // 아래쪽이 뜨겁다
    final g = Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF8DB7E0), Color(0xFFE2875A)])
          .createShader(const Rect.fromLTWH(110, 20, 14, 215));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(110, 20, 14, 215), const Radius.circular(7)), g);
    _text(c, '낮은\n온도', const Offset(80, 34), size: 11, color: _soft);
    _text(c, '높은\n온도', const Offset(80, 222), size: 11, color: _soft);
    _text(c, '원유', const Offset(196, 252), size: 12, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _TowerPainter o) => false;
}

// ───────────────────────── 종이 크로마토그래피 ─────────────────────────

class _ChromaPainter extends CustomPainter {
  _ChromaPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    const r = Rect.fromLTWH(110, 15, 180, 220);
    c.drawRect(r, _fill(Colors.white));
    c.drawRect(r, _stroke(_glass, 1.6));
    // 용매(물)
    c.drawRect(const Rect.fromLTRB(90, 215, 310, 245), _fill(_water.withValues(alpha: .6)));
    final front = 215 - 180 * t;
    c.drawRect(Rect.fromLTRB(r.left, front, r.right, 215), _fill(_water.withValues(alpha: .18)));
    c.drawLine(Offset(r.left, front), Offset(r.right, front), _stroke(_water, 1.4));
    const start = 195.0;
    // 잉크 A(세 색소) · 순물질 B(한 색소)
    final dyes = [(150.0, const Color(0xFFE0A020), .85), (150.0, const Color(0xFFD9442B), .55), (150.0, const Color(0xFF3F6FD1), .25), (250.0, const Color(0xFF3F6FD1), .25)];
    for (final (x, col, speed) in dyes) {
      final y = start - (start - front) * speed;
      c.drawOval(Rect.fromCenter(center: Offset(x, y), width: 18, height: 12), _fill(col.withValues(alpha: .85)));
    }
    _text(c, '사인펜 잉크', const Offset(150, 252), size: 11, color: _soft);
    _text(c, '한 가지 색소', const Offset(250, 252), size: 11, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _ChromaPainter o) => o.t != t;
}

// ───────────────────────── 모래 + 소금 + 철가루 분리 순서(정지) ─────────────────────────

class _MethodsPainter extends CustomPainter {
  const _MethodsPainter();
  @override
  void paint(Canvas c, Size s) {
    final boxes = [('섞인 가루', '모래 · 소금 · 철가루'), ('① 자석', '철가루만 붙어요'), ('② 물 + 거름', '모래는 종이 위에'), ('③ 증발', '소금이 남아요')];
    for (var i = 0; i < boxes.length; i++) {
      final x = 8.0 + i * 98;
      final r = Rect.fromLTWH(x, 70, 88, 110);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _fill(i == 0 ? const Color(0xFFF3EDE2) : _acc.withValues(alpha: .12)));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(12)), _stroke(i == 0 ? _soft : _acc, 1.6));
      _text(c, boxes[i].$1, Offset(r.center.dx, r.top + 24), size: 14, color: i == 0 ? _ink : _acc, maxW: 84);
      _text(c, boxes[i].$2, Offset(r.center.dx, r.top + 70), size: 12, color: _soft, maxW: 80);
      if (i > 0) {
        c.drawLine(Offset(x - 10, 125), Offset(x - 2, 125), _stroke(_acc, 3));
        c.drawLine(Offset(x - 2, 125), Offset(x - 7, 120), _stroke(_acc, 3));
        c.drawLine(Offset(x - 2, 125), Offset(x - 7, 130), _stroke(_acc, 3));
      }
    }
    _text(c, '성질 차이 하나로 한 가지씩 떼어 내요', const Offset(200, 220), size: 13, color: _soft, maxW: 360);
  }

  @override
  bool shouldRepaint(covariant _MethodsPainter o) => false;
}

// ───────────────────────── 연관관계 그림(칸 · 화살표가 쪽마다 늘어남) ─────────────────────────

class _LinksFigure extends StatelessWidget {
  const _LinksFigure({required this.revealed});
  final int revealed;
  @override
  Widget build(BuildContext context) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(revealed, wide: w));
}

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치([ElemFigureStageAdaptive]).
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('물질의 특성', Offset(200, 130), Offset(316, 110), 1),
    ('밀도', Offset(90, 60), Offset(226, 32), 1),
    ('녹는점 · 끓는점', Offset(310, 60), Offset(226, 188), 1),
    ('용해도', Offset(310, 200), Offset(406, 188), 1),
    ('혼합물 분리', Offset(90, 200), Offset(406, 32), 1),
    ('중1 상태 변화', Offset(330, 128), Offset(72, 148), 0),
    ('중1 힘(부력)', Offset(60, 128), Offset(72, 72), 0),
    ('중2 물질의 구성', Offset(200, 30), Offset(566, 72), 2),
    ('고등 화학', Offset(200, 238), Offset(566, 148), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (2, 5), (1, 6), (0, 7), (3, 8)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (var i = 0; i < links.length; i++) {
      final (a, b) = links[i];
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .55), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final r = wide ? Rect.fromCenter(center: at(i), width: kind == 1 ? 166 : 140, height: 50) : Rect.fromCenter(center: at(i), width: i == 0 ? 120 : 108, height: 34);
      final rad = Radius.circular(wide ? 22 : 17);
      c.drawRRect(RRect.fromRectAndRadius(r, rad), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, rad), _stroke(col, 2));
      // 넓은 배치: 키운 이름표가 1.2배까지 넓어져도 상자 안에 들게 폭을 미리 줄여 둔다.
      _text(c, name, at(i), size: 13, color: i == 0 ? Colors.white : col, maxW: wide ? (r.width - 12) / 1.2 : 104);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}
