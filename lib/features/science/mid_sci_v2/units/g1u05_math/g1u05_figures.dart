/// 중과 (5) 힘의 작용 — 수학 개념 틀(칠판 · 인포그래픽)에 끼워 넣는 과학 그림.
///
/// 원고에서 `그림: ext:u05_xxx:값 | 설명` 으로 부른다. [registerMidSciG1u05Figures] 가 등록한다.
/// 이름은 모두 `u05_` 로 시작한다(등록표가 앱 전체에서 하나라서 다른 단원 그림과 겹치지 않게).
/// - 움직임이 있어야 이해되는 곳(줄다리기 · 알짜힘과 운동 · 달로 가기 · 상자 끌기)은 그림 안 단추로 움직이고,
///   값을 바꿔 보는 곳(줄다리기 힘 · 추 걸기 · 마찰력 조건 · 물에 담그기)은 −/+ 단추로 바꾼다. 나머지는 정지 그림(삽화)이다.
/// - 움직임 줄이기(기기 설정 · [ElemPageMotion.enabled])면 단추를 눌렀을 때 끝 모습만 바로 그린다.
/// - 그림 속 글자는 짧은 이름표만 쓴다. 호롱이 말고 다른 인물은 그리지 않는다(팀 · 손은 상자와 화살표로).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../sci_kit/sci_branch_figs.dart' show registerSciBranchFigures;
import 'package:morpheusmath/core/widgets/study_template/causal/causal.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_external_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_motion.dart';

import '../../common.dart' show gFont, gFontFallback;
import '../../template/spec.dart' show SciGrade;
import 'g1u05_devices.dart';

/// 과학 1 학년 색(단원 지도 · 노드와 같은 색).
final Color _acc = SciGrade.g1.color;

const _ink = Color(0xFF2A241C);
const _soft = Color(0xFF6B5E4E);
const _glass = Color(0xFF9DB3C4);
const _water = Color(0xFFBFDDF2);
const _red = Color(0xFFD9442B);
const _blue = Color(0xFF2F6FDE);
const _orange = Color(0xFFE08A1E);
const _wood = Color(0xFFC9955B);
const _woodDark = Color(0xFF8A5A2B);
const _paper = Color(0xFFFFFDF8);
const _floor = Color(0xFFB9A88F);

/// 그림 이름 목록(원고 검사 · 시험에서 쓴다).
const kMidSciG1u05FigureNames = [
  'u05_effect', 'u05_arrow', 'u05_sum', 'u05_tug', 'u05_book', 'u05_net', 'u05_earth', 'u05_scales', 'u05_spring',
  'u05_friction', 'u05_friction2', 'u05_factor', 'u05_buoy', 'u05_float', 'u05_springq', 'u05_buoyq', 'u05_links', 'u05_chain', 'u05_contrast',
  'u05_br_newton', 'u05_br_height', 'u05_br_box',
];

bool _registered = false;

/// 원고를 읽기 전에 한 번 부른다(여러 번 불러도 된다).
void registerMidSciG1u05Figures() {
  if (_registered) return;
  _registered = true;
  registerSciBranchFigures();
  ElemExternalFigures.register('u05_effect', (c, f) => const _Still(painter: _EffectPainter()));
  ElemExternalFigures.register('u05_arrow', (c, f) => _Still(painter: _ArrowPainter(_int(f, 0, 3), _int(f, 1, 2), quiz: _arg(f, 2, '') == 'q')));
  ElemExternalFigures.register('u05_sum', (c, f) => _Still(painter: _SumPainter(_arg(f, 0, 'all'))));
  ElemExternalFigures.register('u05_tug', (c, f) {
    final l = _int(f, 0, 400), r = _int(f, 1, 400);
    final on = _arg(f, 2, '') == 'try';
    return _PlayFigure(
      key: ValueKey('tug-${f.args}'), h: 200,
      interactive: on,
      ctls: [_Ctl('왼쪽 팀', 100, 600, 100, l, unit: 'N'), _Ctl('오른쪽 팀', 100, 600, 100, r, unit: 'N')],
      doLabel: '당기기',
      ms: 2400,
      paint: (v, t) => _TugPainter(v[0], v[1], t),
    );
  });
  ElemExternalFigures.register('u05_book', (c, f) => _Still(painter: _BookPainter(_int(f, 0, 10))));
  ElemExternalFigures.register('u05_net', (c, f) {
    final mode = _arg(f, 0, 'none');
    return _PlayFigure(key: ValueKey('net-${f.args}'), h: 228, interactive: _arg(f, 1, '') == 'try', ctls: const [], doLabel: mode == 'none' ? '툭 치기' : '밀어 보기', ms: 3000, paint: (v, t) => _NetPainter(mode, t), still: _arg(f, 1, '') == 'end' ? 1 : 0);
  });
  ElemExternalFigures.register('u05_earth', (c, f) => const _Still(painter: _EarthPainter()));
  ElemExternalFigures.register('u05_scales', (c, f) =>
      _PlayFigure(key: ValueKey('scales-${f.args}'), h: 216, interactive: _arg(f, 0, 'off') == 'on', ctls: const [], doLabel: '달로 가기', ms: 2600, paint: (v, t) => _ScalesPainter(t)));
  ElemExternalFigures.register('u05_spring', (c, f) => _PlayFigure(
        key: ValueKey('spring-${f.args}'), h: 224,
        interactive: _arg(f, 1, '') == 'try',
        ctls: [_Ctl('추', 0, 5, 1, _int(f, 0, 0), fmt: (n) => '$n개 · $n N')],
        paint: (v, t) => _SpringPainter(v[0]),
      ));
  ElemExternalFigures.register('u05_friction', (c, f) => _PlayFigure(
        key: ValueKey('friction-${f.args}'), h: 196,
        interactive: _arg(f, 1, '') == 'try',
        ctls: [_Ctl('끄는 힘', 0, 6, 1, _int(f, 0, 2), unit: 'N')],
        doLabel: '끌어 보기',
        ms: 2600,
        paint: (v, t) => _FrictionPainter(v[0], t, quiz: _arg(f, 1, '') != 'try'),
      ));
  ElemExternalFigures.register('u05_friction2', (c, f) => _Still(painter: _Friction2Painter(_int(f, 0, 10), _int(f, 1, 4), quiz: _arg(f, 2, '') == 'q')));
  ElemExternalFigures.register('u05_factor', (c, f) => _PlayFigure(
        key: ValueKey('factor-${f.args}'), h: 206,
        interactive: _arg(f, 0, '') == 'try',
        ctls: [
          _Ctl('바닥', 0, 1, 1, 0, toggle: true, fmt: (n) => n == 0 ? '매끈한 판' : '사포'),
          _Ctl('위에 추', 0, 1, 1, 0, toggle: true, fmt: (n) => n == 0 ? '없음' : '올림'),
          _Ctl('놓는 법', 0, 1, 1, 0, toggle: true, fmt: (n) => n == 0 ? '눕힘' : '세움'),
        ],
        paint: (v, t) => _FactorPainter(v[0] == 1, v[1] == 1, v[2] == 1),
      ));
  ElemExternalFigures.register('u05_buoy', (c, f) => _PlayFigure(
        key: ValueKey('buoy-${f.args}'), h: 208,
        interactive: _arg(f, 1, '') == 'try',
        ctls: [_Ctl('담그기', 0, 4, 1, _int(f, 0, 0), fmt: (n) => const ['공기 중', '3분의 1', '3분의 2', '다 잠김', '더 깊이'][n])],
        paint: (v, t) => _BuoyPainter(v[0]),
      ));
  ElemExternalFigures.register('u05_float', (c, f) => const _Still(painter: _FloatPainter()));
  ElemExternalFigures.register('u05_springq', (c, f) => _Still(painter: _SpringQPainter(_int(f, 0, 10), _int(f, 1, 3), _int(f, 2, 16), target: int.tryParse(_arg(f, 3, '')))));
  ElemExternalFigures.register('u05_buoyq', (c, f) => _Still(painter: _BuoyQPainter(_int(f, 0, 12), _int(f, 1, 9), _arg(f, 2, 'q'))));
  ElemExternalFigures.register('u05_links', (c, f) => ElemFigureStageAdaptive(painter: (w) => _LinksPainter(_int(f, 0, 10), wide: w)));
  ElemExternalFigures.register('u05_chain', (c, f) {
    final spec = g1u05Chains[_arg(f, 0, '')]!;
    final n = int.tryParse(_arg(f, 1, '')) ?? spec.nodes.length;
    return _Card(child: CausalChainCard(key: ValueKey('chain-${f.args}'), spec: spec, revealed: n, accent: _acc, reduceMotion: ElemPageMotion.off(c)));
  });
  ElemExternalFigures.register('u05_contrast', (c, f) =>
      _Card(child: CausalContrastCard(spec: g1u05Contrasts[_arg(f, 0, '')]!, accent: _acc, reduceMotion: ElemPageMotion.off(c), sideBySideMin: 380)));
}

String _arg(ElemExternalFigure f, int i, String d) => f.args.length > i ? f.args[i] : d;
int _int(ElemExternalFigure f, int i, int d) => int.tryParse(_arg(f, i, '')) ?? d;

// ───────────────────────── 공용 틀 ─────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.all(4), child: child);
}

Widget _stage(CustomPainter p, {Widget? overlay}) => ElemFigureStage(painter: p, overlay: overlay);

class _Still extends StatelessWidget {
  const _Still({required this.painter});
  final CustomPainter painter;
  @override
  Widget build(BuildContext context) => _stage(painter);
}

/// 그림 안 조절 단추 하나(−/+ 또는 켜고 끄기).
class _Ctl {
  const _Ctl(this.label, this.min, this.max, this.step, this.init, {this.unit = '', this.toggle = false, this.fmt});
  final String label;
  final int min, max, step, init;
  final String unit;
  final bool toggle;
  final String Function(int v)? fmt;
  String show(int v) => fmt?.call(v) ?? '$v${unit.isEmpty ? '' : ' $unit'}';
}

/// 값을 바꾸고(−/+ · 켜기) · 단추로 움직여 보는 그림. [interactive] 가 아니면 처음 값 · 처음 모습(예상하기 쪽)만 그린다.
/// [still] 이 1 이면 단추 없이 끝 모습을 그린다(확인 쪽 정지 그림).
/// 값을 바꾸면 움직임은 처음으로 돌아간다. 움직임 줄이기면 단추를 누를 때 끝 모습(t = 1)으로 바로 간다.
class _PlayFigure extends StatefulWidget {
  const _PlayFigure({super.key, required this.interactive, required this.ctls, required this.paint, this.doLabel, this.ms = 2400, this.still = 0, this.h = 260});
  final bool interactive;

  /// 그림 설계 높이(400 × h). 조절 단추는 그림 밖 아래 줄에 실제 크기로 둔다(가로 폰에서도 읽히게).
  final double h;
  final List<_Ctl> ctls;
  final String? doLabel;
  final int ms;
  final double still;
  final CustomPainter Function(List<int> v, double t) paint;
  @override
  State<_PlayFigure> createState() => _PlayFigureState();
}

class _PlayFigureState extends State<_PlayFigure> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Duration(milliseconds: widget.ms));
  late final List<int> _v = [for (final k in widget.ctls) k.init];
  bool _did = false;

  void _run() {
    setState(() => _did = true);
    if (ElemPageMotion.off(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  void _set(int i, int v) => setState(() {
        _v[i] = v.clamp(widget.ctls[i].min, widget.ctls[i].max);
        _did = false;
        _c.value = 0;
      });

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _controls(BuildContext context, {bool vertical = false}) {
    final k = ElemFigureBoost.of(context);
    final kids = <Widget>[];
    Widget gap(double d) => vertical ? SizedBox(height: d * .7 * k) : SizedBox(width: d * k);
    for (var i = 0; i < widget.ctls.length; i++) {
      final ctl = widget.ctls[i];
      if (i > 0) kids.add(gap(8));
      if (ctl.toggle) {
        kids.add(_ToggleChip(key: ValueKey('u05-tog-$i'), label: ctl.label, value: ctl.show(_v[i]), on: _v[i] == ctl.max, k: k, onTap: () => _set(i, _v[i] == ctl.max ? ctl.min : ctl.max)));
      } else {
        kids.add(_Stepper(i: i, ctl: ctl, v: _v[i], k: k, onSet: (nv) => _set(i, nv)));
      }
    }
    if (widget.doLabel != null) {
      if (kids.isNotEmpty) kids.add(gap(10));
      kids.add(_DoButton(label: widget.doLabel!, done: _did && _c.value >= 1, onTap: _run));
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: vertical ? Column(mainAxisSize: MainAxisSize.min, children: kids) : Row(mainAxisSize: MainAxisSize.min, children: kids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final design = Size(400, widget.h);
    final stage = AnimatedBuilder(
      animation: _c,
      builder: (context, _) => ElemFigureStage(painter: widget.paint(_v, widget.interactive ? (_did ? _c.value : 0) : widget.still), design: design),
    );
    if (!widget.interactive) return stage;
    return LayoutBuilder(builder: (context, c) {
      // 그림 밖 단추 줄: 칸 너비에 맞춘 실제 크기(그림 축소에 끌려 작아지지 않게).
      final k = c.hasBoundedWidth ? (c.maxWidth / 430).clamp(.9, 1.35).toDouble() : 1.0;
      final bar = Padding(
        padding: const EdgeInsets.only(top: 4),
        child: ElemFigureBoost(boost: k, child: AnimatedBuilder(animation: _c, builder: (context, _) => Builder(builder: _controls))),
      );
      if (!c.hasBoundedHeight) {
        return Column(mainAxisSize: MainAxisSize.min, children: [AspectRatio(aspectRatio: design.width / design.height, child: stage), bar]);
      }
      // 낮고 넓은 칸(가로 폰): 단추를 오른쪽에 세로로 세워 그림이 칸 높이를 다 쓰게 한다.
      if (c.maxWidth / c.maxHeight >= 2.2) {
        final kv = (c.maxHeight / 150).clamp(.85, 1.2).toDouble();
        return Row(children: [
          Expanded(child: stage),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth * .36),
            child: ElemFigureBoost(boost: kv, child: AnimatedBuilder(animation: _c, builder: (context, _) => Builder(builder: (context) => _controls(context, vertical: true)))),
          ),
        ]);
      }
      return Column(children: [Expanded(child: stage), bar]);
    });
  }
}

TextStyle _ui(double size, {Color color = _ink, FontWeight w = FontWeight.w800}) =>
    TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: size, fontWeight: w, color: color, height: 1.1);

class _Stepper extends StatelessWidget {
  const _Stepper({required this.i, required this.ctl, required this.v, required this.k, required this.onSet});
  final int i;
  final _Ctl ctl;
  final int v;
  final double k;
  final ValueChanged<int> onSet;

  Widget _btn(String key, IconData icon, String tip, VoidCallback? on) => SizedBox(
        width: 34 * k,
        height: 34 * k,
        child: IconButton.outlined(
          key: ValueKey(key),
          tooltip: tip,
          padding: EdgeInsets.zero,
          iconSize: 18 * k,
          onPressed: on,
          icon: Icon(icon),
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(horizontal: 4 * k, vertical: 2 * k),
        decoration: BoxDecoration(color: _paper, borderRadius: BorderRadius.circular(20 * k), border: Border.all(color: _acc.withValues(alpha: .5))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _btn('u05-dec-$i', Icons.remove_rounded, '${ctl.label} 줄이기', v > ctl.min ? () => onSet(v - ctl.step) : null),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * k),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(ctl.label, style: _ui(11 * k, color: _soft)),
              Text(ctl.show(v), key: ValueKey('u05-val-$i'), style: _ui(14 * k, color: _acc, w: FontWeight.w900)),
            ]),
          ),
          _btn('u05-inc-$i', Icons.add_rounded, '${ctl.label} 늘리기', v < ctl.max ? () => onSet(v + ctl.step) : null),
        ]),
      );
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({super.key, required this.label, required this.value, required this.on, required this.k, required this.onTap});
  final String label;
  final String value;
  final bool on;
  final double k;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: on ? _acc : _paper,
        shape: StadiumBorder(side: BorderSide(color: _acc, width: 1.4)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 40 * k),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12 * k, vertical: 3 * k),
              child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(label, style: _ui(11 * k, color: on ? Colors.white70 : _soft)),
                Text(value, style: _ui(14 * k, color: on ? Colors.white : _acc, w: FontWeight.w900)),
              ]),
            ),
          ),
        ),
      );
}

class _DoButton extends StatelessWidget {
  const _DoButton({required this.label, required this.onTap, this.done = false});
  final String label;
  final VoidCallback onTap;
  final bool done;
  @override
  Widget build(BuildContext context) => _build(ElemFigureBoost.of(context));

  Widget _build(double k) => FilledButton.icon(
        key: ValueKey('u05-do-$label'),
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

void _text(Canvas c, String s, Offset at, {double size = 13, Color color = _ink, FontWeight w = FontWeight.w800, bool center = true, double maxW = 380}) {
  final tp = ElemFigureLabels.fit((sz) => TextSpan(text: s, style: TextStyle(fontFamily: gFont, fontFamilyFallback: gFontFallback, fontSize: sz, color: color, fontWeight: w, height: 1.15)), size, maxW: maxW, align: center ? TextAlign.center : TextAlign.left);
  tp.paint(c, center ? at - Offset(tp.width / 2, tp.height / 2) : at);
}

Paint _fill(Color c) => Paint()..color = c;
Paint _stroke(Color c, [double w = 2]) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round;

double _seg(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0);

/// 힘 화살표: [from] 에서 [to] 로. [dot] 이면 시작점(작용점)에 점.
void _arrow(Canvas c, Offset from, Offset to, Color col, {double w = 4, bool dot = false}) {
  final d = to - from;
  final len = d.distance;
  if (len < 1) {
    if (dot) c.drawCircle(from, 4, _fill(col));
    return;
  }
  final u = d / len;
  final head = math.min(14.0, len * .6);
  final base = to - u * head;
  c.drawLine(from, base, _stroke(col, w)..strokeCap = StrokeCap.butt);
  final n = Offset(-u.dy, u.dx);
  final p = Path()
    ..moveTo(to.dx, to.dy)
    ..lineTo(base.dx + n.dx * head * .55, base.dy + n.dy * head * .55)
    ..lineTo(base.dx - n.dx * head * .55, base.dy - n.dy * head * .55)
    ..close();
  c.drawPath(p, _fill(col));
  if (dot) c.drawCircle(from, 4.5, _fill(col));
}

void _box(Canvas c, Rect r, {Color fill = _wood, Color line = _woodDark, double radius = 4}) {
  final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
  c.drawRRect(rr, _fill(fill));
  c.drawRRect(rr, _stroke(line, 1.8));
}

void _ground(Canvas c, double y, {double x0 = 10, double x1 = 390, Color col = _floor}) {
  c.drawLine(Offset(x0, y), Offset(x1, y), _stroke(col, 3));
  for (var x = x0 + 6; x < x1; x += 14) {
    c.drawLine(Offset(x, y + 2), Offset(x - 8, y + 10), _stroke(col.withValues(alpha: .7), 1.4));
  }
}

/// 용수철 지그재그(위 [top] → 아래 [bottom], 가운데 x).
void _coil(Canvas c, double x, double top, double bottom, {int turns = 9, double half = 10, Color col = const Color(0xFF5E6B78)}) {
  final p = Path()..moveTo(x, top);
  const lead = 6.0;
  p.lineTo(x, top + lead);
  final h = (bottom - top - 2 * lead) / (turns * 2);
  for (var i = 0; i < turns * 2; i++) {
    p.lineTo(x + (i.isEven ? half : -half), top + lead + h * (i + .5));
  }
  p
    ..lineTo(x, bottom - lead)
    ..lineTo(x, bottom);
  c.drawPath(p, _stroke(col, 2.2));
}

// ───────────────────────── 힘이 하는 일 두 가지 ─────────────────────────

class _EffectPainter extends CustomPainter {
  const _EffectPainter();
  @override
  void paint(Canvas c, Size s) {
    // 왼쪽: 모양이 바뀜(반죽을 누름)
    final l = RRect.fromRectAndRadius(const Rect.fromLTWH(8, 8, 188, 244), const Radius.circular(12));
    final r = RRect.fromRectAndRadius(const Rect.fromLTWH(204, 8, 188, 244), const Radius.circular(12));
    c.drawRRect(l, _fill(_paper));
    c.drawRRect(l, _stroke(_acc.withValues(alpha: .5), 1.6));
    c.drawRRect(r, _fill(_paper));
    c.drawRRect(r, _stroke(_acc.withValues(alpha: .5), 1.6));
    _text(c, '① 모양이 바뀌어요', const Offset(102, 30), size: 15, color: _acc, w: FontWeight.w900);
    _text(c, '② 운동 상태가 바뀌어요', const Offset(298, 30), size: 15, color: _acc, w: FontWeight.w900);
    // 반죽: 전 → 후
    const dough = Color(0xFFF2D7A6);
    c.drawCircle(const Offset(56, 150), 26, _fill(dough));
    c.drawCircle(const Offset(56, 150), 26, _stroke(const Color(0xFFB98A45), 1.6));
    _text(c, '누르기 전', const Offset(56, 196), size: 12, color: _soft);
    _arrow(c, const Offset(146, 72), const Offset(146, 118), _red, w: 5);
    _text(c, '힘', const Offset(166, 88), size: 13, color: _red, w: FontWeight.w900);
    c.drawOval(Rect.fromCenter(center: const Offset(146, 160), width: 84, height: 30), _fill(dough));
    c.drawOval(Rect.fromCenter(center: const Offset(146, 160), width: 84, height: 30), _stroke(const Color(0xFFB98A45), 1.6));
    _text(c, '누른 뒤', const Offset(146, 196), size: 12, color: _soft);
    _ground(c, 176, x0: 20, x1: 186);
    _text(c, '반죽 · 용수철 · 고무줄', const Offset(102, 228), size: 12, color: _soft);
    // 공: 멈춰 있다가 날아감
    _ground(c, 176, x0: 216, x1: 382);
    c.drawCircle(const Offset(246, 160), 15, _fill(Colors.white));
    c.drawCircle(const Offset(246, 160), 15, _stroke(_ink, 1.8));
    _arrow(c, const Offset(214, 160), const Offset(228, 160), _red, w: 5);
    _text(c, '힘', const Offset(222, 140), size: 13, color: _red, w: FontWeight.w900);
    for (var i = 0; i < 3; i++) {
      final x = 290.0 + i * 30;
      c.drawCircle(Offset(x, 160 - i * 14.0), 13, _stroke(_ink.withValues(alpha: .25 + i * .3), 1.6));
    }
    _arrow(c, const Offset(300, 112), const Offset(360, 86), _blue, w: 3);
    _text(c, '빨라지고 방향도 바뀜', const Offset(300, 66), size: 12, color: _blue);
    _text(c, '멈춘 공', const Offset(246, 196), size: 12, color: _soft);
    _text(c, '공 차기 · 브레이크 · 핸들', const Offset(298, 228), size: 12, color: _soft);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 힘을 화살표로 ─────────────────────────

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.cells, this.perCell, {this.quiz = false});
  final int cells;
  final int perCell;
  final bool quiz;
  static const _cw = 34.0;

  @override
  void paint(Canvas c, Size s) {
    // 모눈
    for (var i = 0; i <= 10; i++) {
      c.drawLine(Offset(30 + i * _cw, 60), Offset(30 + i * _cw, 200), _stroke(const Color(0xFFE6DDCC), 1));
    }
    for (var j = 0; j <= 4; j++) {
      c.drawLine(Offset(30, 60 + j * _cw + 4), Offset(370, 60 + j * _cw + 4), _stroke(const Color(0xFFE6DDCC), 1));
    }
    _ground(c, 166, x0: 20, x1: 380);
    _box(c, const Rect.fromLTWH(30, 98, 68, 68));
    _text(c, '상자', const Offset(64, 132), size: 13, color: Colors.white, w: FontWeight.w900);
    const start = Offset(98, 132);
    final end = start + Offset(cells * _cw, 0);
    _arrow(c, start, end, _red, w: 5, dot: true);
    // 이름표
    c.drawLine(start + const Offset(0, 8), const Offset(110, 186), _stroke(_red, 1.2));
    _text(c, '작용점(힘이 작용하는 곳)', const Offset(150, 196), size: 12, color: _red);
    _text(c, '방향', end + const Offset(26, -18), size: 13, color: _red, w: FontWeight.w900);
    // 길이 괄호
    c.drawLine(start + const Offset(0, -26), end + const Offset(0, -26), _stroke(_soft, 1.2));
    c.drawLine(start + const Offset(0, -32), start + const Offset(0, -20), _stroke(_soft, 1.2));
    c.drawLine(end + const Offset(0, -32), end + const Offset(0, -20), _stroke(_soft, 1.2));
    _text(c, quiz ? '크기 = ? N' : '크기 = 길이 $cells칸 = ${cells * perCell} N', Offset((start.dx + end.dx) / 2, start.dy - 42), size: 13, color: _ink, w: FontWeight.w900);
    _text(c, '모눈 1칸 = $perCell N', const Offset(320, 40), size: 12, color: _soft);
    _text(c, '힘의 단위: N(뉴턴)', const Offset(90, 40), size: 12, color: _soft);
    _text(c, '화살표 = 작용점 · 방향 · 크기', const Offset(200, 236), size: 14, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter o) => o.cells != cells || o.perCell != perCell || o.quiz != quiz;
}

// ───────────────────────── 나란한 두 힘의 합력 ─────────────────────────

class _SumPainter extends CustomPainter {
  _SumPainter(this.mode);
  final String mode; // same · opp · zero · all
  static const _u = 15.0; // 1 N 당 길이

  void _row(Canvas c, double y, int a, int b, String title) {
    // a: 오른쪽(+) 힘, b: 두 번째 힘(+ 오른쪽, − 왼쪽)
    _text(c, title, Offset(56, y), size: 12.5, color: _soft, w: FontWeight.w900, maxW: 96);
    const cx = 170.0;
    _box(c, Rect.fromCenter(center: Offset(cx, y), width: 30, height: 30));
    _arrow(c, Offset(cx + 15, y - 6), Offset(cx + 15 + a * _u, y - 6), _red, w: 4);
    _text(c, '$a N', Offset(cx + 15 + a * _u / 2, y - 20), size: 11.5, color: _red);
    if (b > 0) {
      _arrow(c, Offset(cx + 15, y + 7), Offset(cx + 15 + b * _u, y + 7), _orange, w: 4);
      _text(c, '$b N', Offset(cx + 15 + b * _u / 2, y + 21), size: 11.5, color: _orange);
    } else {
      _arrow(c, Offset(cx - 15, y + 7), Offset(cx - 15 + b * _u, y + 7), _orange, w: 4);
      _text(c, '${-b} N', Offset(cx - 15 + b * _u / 2, y + 21), size: 11.5, color: _orange);
    }
    final net = a + b;
    _text(c, net == 0 ? '합력 0' : '합력 ${net.abs()} N ${net > 0 ? '→' : '←'}', Offset(350, y), size: 13, color: _acc, w: FontWeight.w900, maxW: 96);
  }

  @override
  void paint(Canvas c, Size s) {
    if (mode == 'all') {
      _row(c, 50, 3, 2, '같은 방향');
      _row(c, 128, 5, -2, '반대 방향');
      _row(c, 206, 4, -4, '크기 같고 반대');
      c.drawLine(const Offset(10, 89), const Offset(390, 89), _stroke(const Color(0xFFE6DDCC), 1));
      c.drawLine(const Offset(10, 167), const Offset(390, 167), _stroke(const Color(0xFFE6DDCC), 1));
      return;
    }
    final (a, b, title, rule) = switch (mode) {
      'same' => (3, 2, '같은 방향', '같은 방향: 더해요 3 + 2 = 5 N'),
      'opp' => (5, -2, '반대 방향', '반대 방향: 빼요 5 − 2 = 3 N, 큰 힘 쪽으로'),
      _ => (4, -4, '크기 같고 반대', '크기가 같고 반대: 4 − 4 = 0'),
    };
    _row(c, 110, a, b, title);
    _text(c, rule, const Offset(200, 210), size: 14, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _SumPainter o) => o.mode != mode;
}

// ───────────────────────── 줄다리기 ─────────────────────────

class _TugPainter extends CustomPainter {
  _TugPainter(this.l, this.r, this.t);
  final int l, r;
  final double t;

  @override
  void paint(Canvas c, Size s) {
    final net = r - l;
    final shift = (net.sign * math.min(90.0, net.abs() / 100 * 30)) * _seg(t, .1, 1);
    _ground(c, 150);
    // 가운데 기준선
    c.drawLine(const Offset(200, 50), const Offset(200, 160), _stroke(_soft.withValues(alpha: .6), 1.4)..strokeCap = StrokeCap.butt);
    _text(c, '기준선', const Offset(200, 40), size: 11, color: _soft);
    // 줄과 매듭
    final y = 112.0;
    c.drawLine(Offset(70 + shift, y), Offset(330 + shift, y), _stroke(const Color(0xFFB98A45), 5));
    c.drawCircle(Offset(200 + shift, y), 7, _fill(_red));
    // 두 팀(상자)
    _box(c, Rect.fromLTWH(18 + shift, 96, 52, 54), fill: const Color(0xFF7FA6C2), line: const Color(0xFF3E6A8A));
    _box(c, Rect.fromLTWH(330 + shift, 96, 52, 54), fill: const Color(0xFFE7A27A), line: const Color(0xFFB0562B));
    _text(c, '왼쪽 팀', Offset(44 + shift, 123), size: 11, color: Colors.white, w: FontWeight.w900, maxW: 50);
    _text(c, '오른쪽 팀', Offset(356 + shift, 123), size: 11, color: Colors.white, w: FontWeight.w900, maxW: 50);
    // 힘 화살표(매듭에서)
    const k = .2; // 100 N → 20
    _arrow(c, Offset(200 + shift, y - 22), Offset(200 + shift - l * k, y - 22), _blue, w: 5);
    _arrow(c, Offset(200 + shift, y - 22), Offset(200 + shift + r * k, y - 22), _red, w: 5);
    _text(c, '$l N', Offset(200 + shift - l * k / 2, y - 38), size: 13, color: _blue, w: FontWeight.w900);
    _text(c, '$r N', Offset(200 + shift + r * k / 2, y - 38), size: 13, color: _red, w: FontWeight.w900);
    // 결과
    final msg = net == 0
        ? '합력 = $r − $l = 0 → 평형, 줄은 그대로'
        : '합력 = ${net > 0 ? '$r − $l' : '$l − $r'} = ${net.abs()} N → ${net > 0 ? '오른쪽' : '왼쪽'}으로 끌려가요';
    if (t > 0) _text(c, msg, const Offset(200, 180), size: 14, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _TugPainter o) => o.l != l || o.r != r || o.t != t;
}

// ───────────────────────── 책상 위 책 ─────────────────────────

class _BookPainter extends CustomPainter {
  _BookPainter(this.w);
  final int w;
  @override
  void paint(Canvas c, Size s) {
    // 책상
    c.drawRect(const Rect.fromLTWH(80, 150, 240, 14), _fill(_wood));
    c.drawRect(const Rect.fromLTWH(80, 150, 240, 14), _stroke(_woodDark, 1.6));
    c.drawRect(const Rect.fromLTWH(96, 164, 12, 70), _fill(_woodDark));
    c.drawRect(const Rect.fromLTWH(292, 164, 12, 70), _fill(_woodDark));
    // 책
    _box(c, const Rect.fromLTWH(160, 124, 80, 26), fill: const Color(0xFF4F7FC4), line: const Color(0xFF2B4F86), radius: 3);
    c.drawLine(const Offset(166, 131), const Offset(234, 131), _stroke(Colors.white70, 1.4));
    // 두 힘
    _arrow(c, const Offset(200, 137), const Offset(200, 212), _red, w: 5, dot: true);
    _arrow(c, const Offset(214, 150), const Offset(214, 75), _blue, w: 5, dot: true);
    _text(c, '중력 $w N', const Offset(140, 200), size: 13, color: _red, w: FontWeight.w900);
    _text(c, '책상이 떠받치는 힘 $w N', const Offset(300, 70), size: 13, color: _blue, w: FontWeight.w900, maxW: 150);
    _text(c, '합력 = $w − $w = 0 → 힘의 평형', const Offset(200, 30), size: 14, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _BookPainter o) => o.w != w;
}

// ───────────────────────── 알짜힘과 운동 상태 ─────────────────────────

class _NetPainter extends CustomPainter {
  _NetPainter(this.mode, this.t);
  final String mode; // none · along · against · side
  final double t;

  Offset _pos(double u) => switch (mode) {
        'along' => Offset(50 + 300 * u * u, 150),
        'against' => Offset(50 + 300 * (2 * u - u * u), 150),
        'side' => u < .3
            ? Offset(60 + 140 * (u / .3), 170)
            : () {
                final th = (u - .3) / .7 * math.pi * .9;
                return Offset(200 + 80 * math.sin(th), 90 + 80 * math.cos(th));
              }(),
        _ => Offset(50 + 300 * u, 150),
      };

  @override
  void paint(Canvas c, Size s) {
    final title = switch (mode) {
      'along' => '운동 방향으로 힘 → 간격이 점점 넓어져요(빨라져요)',
      'against' => '운동과 반대 방향으로 힘 → 간격이 점점 좁아져요(느려져요)',
      'side' => '운동 방향과 수직으로 힘 → 방향이 바뀌어요',
      _ => '알짜힘 0 → 간격이 같아요(같은 빠르기로 똑바로)',
    };
    if (mode != 'side') {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 128, 360, 44), const Radius.circular(10)), _fill(const Color(0xFFEAF3F8)));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 128, 360, 44), const Radius.circular(10)), _stroke(_glass, 1.4));
    } else {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 0, 360, 200), const Radius.circular(12)), _fill(const Color(0xFFEAF3F8)));
    }
    // 같은 시간 간격의 자국(다중 섬광 사진처럼)
    const n = 8;
    for (var i = 0; i <= n; i++) {
      final u = i / n;
      if (u > t + 1e-9) break;
      c.drawCircle(_pos(u), 9, _stroke(_soft.withValues(alpha: .55), 1.4));
    }
    final p = _pos(t);
    c.drawCircle(p, 11, _fill(_orange));
    c.drawCircle(p, 11, _stroke(const Color(0xFF9A5A10), 1.6));
    // 힘 화살표
    switch (mode) {
      case 'along':
        _arrow(c, p + const Offset(-50, 0), p + const Offset(-12, 0), _red, w: 4);
        _text(c, '힘', p + const Offset(-34, -16), size: 12, color: _red, w: FontWeight.w900);
      case 'against':
        if (t < .98) {
          _arrow(c, p + const Offset(50, 0), p + const Offset(12, 0), _red, w: 4);
          _text(c, '힘', p + const Offset(34, -16), size: 12, color: _red, w: FontWeight.w900);
        }
      case 'side':
        if (t >= .3) {
          final dir = (const Offset(200, 90) - p);
          _arrow(c, p, p + dir / dir.distance * 36, _red, w: 4);
          _text(c, '힘', p + dir / dir.distance * 48, size: 12, color: _red, w: FontWeight.w900);
        }
      default:
        if (t == 0) _text(c, '마찰이 거의 없는 판', const Offset(200, 112), size: 12, color: _soft);
    }
    // 운동 방향
    if (mode != 'side') {
      _arrow(c, const Offset(40, 196), const Offset(110, 196), _blue, w: 3);
      _text(c, '처음 운동 방향', const Offset(170, 196), size: 12, color: _blue);
    }
    if (t > 0) _text(c, title, Offset(200, mode == 'side' ? 214 : 60), size: 13.5, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _NetPainter o) => o.mode != mode || o.t != t;
}

// ───────────────────────── 중력의 방향 ─────────────────────────

class _EarthPainter extends CustomPainter {
  const _EarthPainter();
  @override
  void paint(Canvas c, Size s) {
    const o = Offset(200, 130);
    c.drawCircle(o, 86, _fill(const Color(0xFF8CC3E8)));
    final land = _fill(const Color(0xFF8DBF6A));
    c.drawOval(Rect.fromCenter(center: o + const Offset(-26, -30), width: 70, height: 48), land);
    c.drawOval(Rect.fromCenter(center: o + const Offset(30, 24), width: 56, height: 70), land);
    c.drawCircle(o, 86, _stroke(const Color(0xFF3E6A8A), 2));
    c.drawCircle(o, 4, _fill(_ink));
    _text(c, '지구 중심', o + const Offset(0, 14), size: 11, color: _ink);
    for (var i = 0; i < 6; i++) {
      final a = -math.pi / 2 + i * math.pi / 3;
      final u = Offset(math.cos(a), math.sin(a));
      final at = o + u * 102;
      c.drawCircle(at, 7, _fill(_red));
      _arrow(c, at - u * 9, at - u * 40, _red, w: 3.4);
    }
    _text(c, '어디서나 지구 중심 쪽으로', const Offset(200, 252), size: 13, color: _acc, w: FontWeight.w900);
    _text(c, '사과', o + const Offset(18, -112), size: 11, color: _red);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 지구와 달에서 재기 ─────────────────────────

class _ScalesPainter extends CustomPainter {
  _ScalesPainter(this.t);
  final double t;
  @override
  void paint(Canvas c, Size s) {
    final k = _seg(t, .2, .9);
    final moon = k > .5;
    c.drawRect(const Rect.fromLTWH(0, 0, 400, 214), _fill(Color.lerp(const Color(0xFFEAF3F8), const Color(0xFF3A3F4C), k)!));
    c.drawRect(const Rect.fromLTWH(0, 190, 400, 24), _fill(Color.lerp(const Color(0xFF9CC37C), const Color(0xFFB7B7B7), k)!));
    // 위 제목 한 줄: 지구/달, 다 옮긴 뒤에는 결과까지(저울 몸통과 겹치지 않게 맨 위에만 쓴다)
    _text(c, t >= 1 ? '달에서: 무게 6 N → 1 N · 질량은 그대로' : (moon ? '달' : '지구'), const Offset(200, 18), size: t >= 1 ? 13.5 : 16, color: moon ? (t >= 1 ? const Color(0xFFFFE08A) : Colors.white) : _ink, w: FontWeight.w900);
    final reading = 6 - 5 * k;
    // 용수철저울
    c.drawLine(const Offset(110, 30), const Offset(110, 44), _stroke(_ink, 2));
    _box(c, const Rect.fromLTWH(92, 44, 36, 90), fill: const Color(0xFFE9E3D6), line: _soft, radius: 6);
    for (var i = 0; i <= 6; i++) {
      final yy = 54 + i * 12.0;
      c.drawLine(Offset(98, yy), Offset(106, yy), _stroke(_soft, 1));
    }
    final needle = 54 + reading * 12;
    c.drawLine(Offset(96, needle), Offset(124, needle), _stroke(_red, 2.4));
    c.drawLine(Offset(110, 134), Offset(110, 140 + reading * 2), _stroke(_ink, 1.6));
    c.drawCircle(Offset(110, 154 + reading * 2), 14, _fill(_red));
    _text(c, '용수철저울 ${reading.round()} N', const Offset(110, 206), size: 12.5, color: moon ? Colors.white : _ink, w: FontWeight.w900);
    // 윗접시저울(늘 수평)
    const bx = 290.0;
    c.drawLine(const Offset(bx, 170), const Offset(bx, 120), _stroke(_ink, 3));
    c.drawLine(const Offset(bx - 70, 120), const Offset(bx + 70, 120), _stroke(_ink, 3));
    c.drawPath(Path()..addPolygon([const Offset(bx - 20, 186), const Offset(bx + 20, 186), const Offset(bx, 170)], true), _fill(_ink));
    for (final dx in [-70.0, 70.0]) {
      c.drawLine(Offset(bx + dx, 120), Offset(bx + dx, 132), _stroke(_ink, 1.6));
      c.drawLine(Offset(bx + dx - 28, 134), Offset(bx + dx + 28, 134), _stroke(_ink, 3));
    }
    c.drawCircle(const Offset(bx - 70, 120), 13, _fill(_red));
    _box(c, const Rect.fromLTWH(bx + 54, 104, 32, 28), fill: const Color(0xFF9AA4AE), line: const Color(0xFF59626B));
    _text(c, '추', const Offset(bx + 70, 118), size: 11, color: Colors.white, w: FontWeight.w900);
    _text(c, '윗접시저울: 수평 그대로', const Offset(bx, 206), size: 12.5, color: moon ? Colors.white : _ink, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _ScalesPainter o) => o.t != t;
}

// ───────────────────────── 용수철에 추 걸기 ─────────────────────────

class _SpringPainter extends CustomPainter {
  _SpringPainter(this.n);
  final int n; // 1 N 추의 개수
  static const _cm = 7.0; // 1 cm 당 길이

  @override
  void paint(Canvas c, Size s) {
    c.drawRect(const Rect.fromLTWH(60, 6, 200, 10), _fill(const Color(0xFF8A8A8A)));
    const top = 16.0;
    const natural = 70.0;
    final stretch = 2 * n * _cm;
    final bottom = top + natural + stretch;
    _coil(c, 140, top, bottom);
    // 추
    for (var i = 0; i < n; i++) {
      _box(c, Rect.fromLTWH(126, bottom + i * 12, 28, 11), fill: const Color(0xFF9AA4AE), line: const Color(0xFF59626B), radius: 2);
    }
    // 자(오른쪽)
    c.drawLine(const Offset(210, top + natural), const Offset(210, top + natural + 10 * _cm * 1.0 + 2), _stroke(_soft, 1.4));
    for (var cm = 0; cm <= 10; cm += 2) {
      final y = top + natural + cm * _cm;
      c.drawLine(Offset(204, y), Offset(216, y), _stroke(_soft, 1.2));
      _text(c, '$cm', Offset(230, y), size: 10.5, color: _soft);
    }
    c.drawLine(Offset(150, top + natural), const Offset(204, top + natural), _stroke(_soft.withValues(alpha: .5), 1)..strokeCap = StrokeCap.butt);
    c.drawLine(Offset(150, bottom), Offset(204, bottom), _stroke(_red.withValues(alpha: .7), 1.4));
    if (n > 0) {
      // 탄성력(위) · 추의 무게(아래)
      _arrow(c, Offset(112, bottom), Offset(112, bottom - 12 - n * 8), _blue, w: 3.4);
      _arrow(c, Offset(168, bottom + 4), Offset(168, bottom + 16 + n * 8), _red, w: 3.4);
      _text(c, '탄성력 $n N', Offset(70, bottom - 20), size: 12, color: _blue, w: FontWeight.w900);
    }
    final rows = [for (var i = 1; i <= 5; i++) i];
    _text(c, '늘어난 길이', const Offset(330, 24), size: 12, color: _soft);
    _text(c, '${2 * n} cm', const Offset(330, 48), size: 22, color: _acc, w: FontWeight.w900);
    for (final i in rows) {
      final on = i <= n;
      _text(c, on ? '$i N → ${2 * i} cm' : '$i N → ?', Offset(330, 74 + i * 20.0), size: 12, color: on ? _ink : const Color(0xFFC9BFAE), w: on ? FontWeight.w900 : FontWeight.w600);
    }
  }

  @override
  bool shouldRepaint(covariant _SpringPainter o) => o.n != n;
}

// ───────────────────────── 상자 끌기(정지 · 운동 마찰력) ─────────────────────────

class _FrictionPainter extends CustomPainter {
  _FrictionPainter(this.pull, this.t, {this.quiz = false});
  final int pull;
  final double t;

  /// 예상하기 쪽: 마찰력 크기와 결과 문장을 숨긴다.
  final bool quiz;
  static const _max = 4; // 최대 정지 마찰력(N)
  static const _u = 12.0;

  @override
  void paint(Canvas c, Size s) {
    final slides = pull > _max;
    final move = slides ? 150 * math.pow(_seg(t, .05, 1), 2).toDouble() : 0.0;
    _ground(c, 150);
    final box = Rect.fromLTWH(70 + move, 96, 70, 54);
    _box(c, box);
    _text(c, '상자', box.center, size: 13, color: Colors.white, w: FontWeight.w900);
    // 끄는 힘(용수철저울)
    if (pull > 0) {
      _arrow(c, Offset(box.right, 123), Offset(box.right + pull * _u + 4, 123), _red, w: 5, dot: true);
      _text(c, '끄는 힘 $pull N', Offset(box.right + pull * _u / 2 + 6, 104), size: 12.5, color: _red, w: FontWeight.w900);
    }
    // 마찰력(바닥 면, 반대 방향)
    final moving = slides && t > .05;
    final fr = moving ? 3 : math.min(pull, _max);
    if (fr > 0) {
      _arrow(c, Offset(box.center.dx, 158), Offset(box.center.dx - fr * _u - 4, 158), _blue, w: 5);
      _text(c, moving ? '운동 마찰력' : (quiz ? '마찰력 ? N' : '정지 마찰력 $fr N'), Offset(box.center.dx - fr * _u / 2, 176), size: 12.5, color: _blue, w: FontWeight.w900);
    }
    if (quiz) {
      _text(c, '상자가 움직이지 않아요', const Offset(200, 40), size: 13.5, color: _acc, w: FontWeight.w900);
      _text(c, '최대 정지 마찰력 $_max N인 상자', const Offset(200, 64), size: 11.5, color: _soft);
      return;
    }
    final msg = pull == 0
        ? '끄는 힘이 없으면 마찰력도 없어요'
        : (!slides
            ? '끄는 힘 $pull N = 정지 마찰력 $pull N → 움직이지 않아요'
            : (t > .05 ? '최대 정지 마찰력 $_max N보다 세게 → 미끄러져요' : '「끌어 보기」로 확인해 보세요'));
    _text(c, msg, const Offset(200, 40), size: 13.5, color: _acc, w: FontWeight.w900);
    _text(c, '최대 정지 마찰력 $_max N인 상자', const Offset(200, 64), size: 11.5, color: _soft);
  }

  @override
  bool shouldRepaint(covariant _FrictionPainter o) => o.pull != pull || o.t != t || o.quiz != quiz;
}

/// 두 사람이 반대로 끄는데 정지한 상자: 남은 힘과 마찰력의 평형.
class _Friction2Painter extends CustomPainter {
  _Friction2Painter(this.right, this.left, {this.quiz = false});
  final int right, left;
  final bool quiz;
  static const _u = 10.0;

  @override
  void paint(Canvas c, Size s) {
    _ground(c, 160);
    const box = Rect.fromLTWH(165, 100, 70, 60);
    _box(c, box);
    _text(c, '상자', box.center, size: 13, color: Colors.white, w: FontWeight.w900);
    _arrow(c, Offset(box.right, 118), Offset(box.right + right * _u, 118), _red, w: 5, dot: true);
    _text(c, '$right N', Offset(box.right + right * _u / 2, 100), size: 13, color: _red, w: FontWeight.w900);
    _arrow(c, Offset(box.left, 118), Offset(box.left - left * _u, 118), _orange, w: 5, dot: true);
    _text(c, '$left N', Offset(box.left - left * _u / 2, 100), size: 13, color: _orange, w: FontWeight.w900);
    final f = right - left;
    _arrow(c, Offset(box.center.dx, 168), Offset(box.center.dx - f * _u, 168), _blue, w: 5);
    _text(c, quiz ? '마찰력 ? N' : '마찰력 $f N', Offset(box.center.dx - f * _u / 2, 186), size: 13, color: _blue, w: FontWeight.w900);
    _text(c, quiz ? '상자는 정지해 있어요' : '$right − $left = $f N → 마찰력 $f N과 평형(합력 0)', const Offset(200, 40), size: 13.5, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _Friction2Painter o) => o.right != right || o.left != left || o.quiz != quiz;
}

// ───────────────────────── 마찰력의 크기를 정하는 것 ─────────────────────────

class _FactorPainter extends CustomPainter {
  _FactorPainter(this.rough, this.weight, this.stand);
  final bool rough, weight, stand;

  int get need => (rough ? 4 : 2) * (weight ? 2 : 1);

  @override
  void paint(Canvas c, Size s) {
    // 바닥 판
    final board = const Rect.fromLTWH(30, 150, 340, 12);
    c.drawRect(board, _fill(rough ? const Color(0xFFD9C08A) : const Color(0xFFDCE3EA)));
    if (rough) {
      final rng = math.Random(5);
      for (var i = 0; i < 90; i++) {
        c.drawCircle(Offset(32 + rng.nextDouble() * 336, 152 + rng.nextDouble() * 8), 1, _fill(const Color(0xFF8A6A30)));
      }
    }
    c.drawRect(board, _stroke(_soft, 1.4));
    // 나무토막(눕힘: 넓게 · 세움: 좁고 높게)
    final blk = stand ? const Rect.fromLTWH(120, 76, 36, 74) : const Rect.fromLTWH(84, 114, 108, 36);
    _box(c, blk);
    if (weight) {
      final w = Rect.fromCenter(center: Offset(blk.center.dx, blk.top - 13), width: 30, height: 26);
      _box(c, w, fill: const Color(0xFF9AA4AE), line: const Color(0xFF59626B));
      _text(c, '추', w.center, size: 11, color: Colors.white, w: FontWeight.w900);
    }
    // 용수철저울로 끌기
    _arrow(c, Offset(blk.right, blk.center.dy), Offset(blk.right + 40 + need * 8, blk.center.dy), _red, w: 4.4, dot: true);
    // 결과판
    final card = RRect.fromRectAndRadius(const Rect.fromLTWH(262, 20, 128, 104), const Radius.circular(12));
    c.drawRRect(card, _fill(_paper));
    c.drawRRect(card, _stroke(_acc, 2));
    _text(c, '움직이기 시작할 때', const Offset(326, 40), size: 11, color: _soft);
    _text(c, '저울 눈금', const Offset(326, 56), size: 11, color: _soft);
    _text(c, '$need N', const Offset(326, 88), size: 28, color: _acc, w: FontWeight.w900);
    final note = stand ? '세워도 눕혀도 같아요(접촉 넓이와 무관)' : (weight ? '누르는 힘이 2배 → 마찰력 2배' : (rough ? '거친 면 → 마찰력이 커요' : '매끈한 판 · 추 없음 · 눕힘'));
    _text(c, note, const Offset(200, 190), size: 13, color: _ink, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant _FactorPainter o) => o.rough != rough || o.weight != weight || o.stand != stand;
}

// ───────────────────────── 물에 담그기(부력) ─────────────────────────

class _BuoyPainter extends CustomPainter {
  _BuoyPainter(this.level);
  final int level; // 0 공기 중 · 1 3분의 1 · 2 3분의 2 · 3 다 잠김 · 4 더 깊이
  static const reading = [12, 10, 8, 6, 6];

  @override
  void paint(Canvas c, Size s) {
    final sub = math.min(level, 3); // 잠긴 3분의 몇
    // 수조
    const tank = Rect.fromLTWH(60, 92, 160, 112);
    final waterTop = 132.0 - sub * 4; // 잠긴 부피만큼 물 높이가 조금 오른다
    c.drawRect(Rect.fromLTRB(tank.left + 2, waterTop, tank.right - 2, tank.bottom - 2), _fill(_water));
    final p = Path()
      ..moveTo(tank.left, tank.top)
      ..lineTo(tank.left, tank.bottom)
      ..lineTo(tank.right, tank.bottom)
      ..lineTo(tank.right, tank.top);
    c.drawPath(p, _stroke(_glass, 3));
    // 물체(높이 60을 3칸으로): 아랫면 위치
    final objBottom = switch (level) { 0 => 122.0, 1 => waterTop + 20, 2 => waterTop + 40, 3 => waterTop + 60, _ => waterTop + 64 + 16 };
    final obj = Rect.fromLTWH(118, objBottom - 60, 44, 60);
    // 저울과 줄
    c.drawLine(Offset(140, 40), Offset(140, obj.top), _stroke(_ink, 1.6));
    _box(c, const Rect.fromLTWH(118, 4, 44, 36), fill: const Color(0xFFE9E3D6), line: _soft, radius: 6);
    _text(c, '${reading[level]} N', const Offset(140, 22), size: 14, color: _red, w: FontWeight.w900);
    _box(c, obj, fill: const Color(0xFF9AA4AE), line: const Color(0xFF59626B));
    for (var i = 1; i < 3; i++) {
      c.drawLine(Offset(obj.left, obj.top + 20.0 * i), Offset(obj.right, obj.top + 20.0 * i), _stroke(Colors.white54, 1));
    }
    // 부력 화살표
    final b = 12 - reading[level];
    if (b > 0) {
      _arrow(c, Offset(obj.center.dx + 30, obj.bottom), Offset(obj.center.dx + 30, obj.bottom - b * 9), _blue, w: 4);
      _text(c, '부력', Offset(obj.center.dx + 50, obj.bottom - b * 4.5), size: 12, color: _blue, w: FontWeight.w900);
    }
    // 오른쪽 결과판
    final card = RRect.fromRectAndRadius(const Rect.fromLTWH(244, 20, 146, 168), const Radius.circular(12));
    c.drawRRect(card, _fill(_paper));
    c.drawRRect(card, _stroke(_acc, 2));
    _text(c, '공기 중 12 N', const Offset(317, 42), size: 12.5, color: _soft);
    _text(c, '지금 눈금 ${reading[level]} N', const Offset(317, 66), size: 13, color: _red, w: FontWeight.w900);
    _text(c, '부력 = 12 − ${reading[level]}', const Offset(317, 98), size: 13, color: _ink, w: FontWeight.w900);
    _text(c, '= $b N', const Offset(317, 124), size: 20, color: _blue, w: FontWeight.w900);
    final note = switch (level) { 0 => '아직 공기 중', 1 || 2 => '잠긴 부피 ↑ → 부력 ↑', 3 => '다 잠김: 부력 최대', _ => '더 깊어도 부력 그대로' };
    _text(c, note, const Offset(317, 164), size: 12, color: _acc, w: FontWeight.w900, maxW: 136);
  }

  @override
  bool shouldRepaint(covariant _BuoyPainter o) => o.level != level;
}

// ───────────────────────── 뜨는 것 · 가라앉는 것 ─────────────────────────

class _FloatPainter extends CustomPainter {
  const _FloatPainter();
  @override
  void paint(Canvas c, Size s) {
    const tank = Rect.fromLTWH(14, 70, 372, 170);
    c.drawRect(Rect.fromLTRB(tank.left, 100, tank.right, tank.bottom), _fill(_water));
    c.drawLine(const Offset(14, 100), const Offset(386, 100), _stroke(const Color(0xFF7FA6C2), 2));
    // 배
    final hull = Path()
      ..moveTo(40, 86)
      ..lineTo(150, 86)
      ..lineTo(134, 116)
      ..lineTo(56, 116)
      ..close();
    c.drawPath(hull, _fill(const Color(0xFF8C5A3C)));
    c.drawPath(hull, _stroke(const Color(0xFF5A3420), 1.6));
    _arrow(c, const Offset(95, 104), const Offset(95, 150), _red, w: 4);
    _arrow(c, const Offset(108, 116), const Offset(108, 70), _blue, w: 4);
    _text(c, '배: 부력 = 중력', const Offset(95, 170), size: 12.5, color: _ink, w: FontWeight.w900);
    // 나무토막
    _box(c, const Rect.fromLTWH(186, 88, 50, 26));
    _arrow(c, const Offset(205, 101), const Offset(205, 136), _red, w: 4);
    _arrow(c, const Offset(218, 114), const Offset(218, 80), _blue, w: 4);
    _text(c, '나무: 부력 = 중력', const Offset(212, 154), size: 12.5, color: _ink, w: FontWeight.w900);
    // 돌(바닥)
    c.drawOval(const Rect.fromLTWH(296, 196, 56, 40), _fill(const Color(0xFF8E8E8E)));
    _arrow(c, const Offset(316, 210), const Offset(316, 168), _blue, w: 4);
    _arrow(c, const Offset(332, 216), const Offset(332, 238), _red, w: 4);
    _text(c, '돌: 부력 < 중력', const Offset(324, 150), size: 12.5, color: _ink, w: FontWeight.w900);
    _text(c, '파랑: 부력 · 빨강: 중력', const Offset(200, 40), size: 13, color: _acc, w: FontWeight.w900);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ───────────────────────── 두 번 풀이 그림: 용수철 길이 ─────────────────────────

class _SpringQPainter extends CustomPainter {
  _SpringQPainter(this.l0, this.f, this.l, {this.target});
  final int l0, f, l;
  final int? target;
  static const _cm = 6.0;

  @override
  void paint(Canvas c, Size s) {
    const top = 16.0;
    c.drawRect(const Rect.fromLTWH(20, 6, 360, 10), _fill(const Color(0xFF8A8A8A)));
    final cols = target == null ? [(110.0, l0, 0, '처음'), (250.0, l, f, '$f N 걸기')] : [(80.0, l0, 0, '처음'), (190.0, l, f, '$f N 걸기'), (300.0, target!, -1, '? N 걸기')];
    // 자
    c.drawLine(const Offset(30, top), Offset(30, top + 30 * _cm), _stroke(_soft, 1.2));
    for (var cm = 0; cm <= 30; cm += 5) {
      final y = top + cm * _cm;
      c.drawLine(Offset(26, y), Offset(34, y), _stroke(_soft, 1.2));
      _text(c, '$cm', Offset(46, y), size: 10, color: _soft);
    }
    for (final (x, len, w, label) in cols) {
      final bottom = top + len * _cm;
      _coil(c, x, top, bottom, turns: 8, half: 9);
      if (w != 0) _box(c, Rect.fromLTWH(x - 14, bottom, 28, 14), fill: const Color(0xFF9AA4AE), line: const Color(0xFF59626B), radius: 2);
      _text(c, '$len cm', Offset(x + 40, bottom), size: 12.5, color: _ink, w: FontWeight.w900);
      _text(c, label, Offset(x, bottom + 26), size: 12, color: w < 0 ? _red : _soft, w: FontWeight.w900);
    }
  }

  @override
  bool shouldRepaint(covariant _SpringQPainter o) => o.l0 != l0 || o.f != f || o.l != l || o.target != target;
}

// ───────────────────────── 두 번 풀이 그림: 부력 세 장면 ─────────────────────────

class _BuoyQPainter extends CustomPainter {
  _BuoyQPainter(this.air, this.half, this.mode);
  final int air, half;
  final String mode; // q · a · half

  @override
  void paint(Canvas c, Size s) {
    final full = air - 2 * (air - half);
    final scenes = <(double, int, String, String)>[
      (70, 0, '$air N', '공기 중'),
      (200, 1, '$half N', '절반 잠김'),
      (330, 2, mode == 'a' ? '$full N' : '? N', '다 잠김'),
    ];
    for (final (x, k, read, label) in scenes) {
      if (mode == 'half' && k == 2) continue;
      final tank = Rect.fromLTWH(x - 52, 120, 104, 100);
      if (k > 0) {
        c.drawRect(Rect.fromLTRB(tank.left + 2, 150, tank.right - 2, tank.bottom - 2), _fill(_water));
        final p = Path()
          ..moveTo(tank.left, tank.top)
          ..lineTo(tank.left, tank.bottom)
          ..lineTo(tank.right, tank.bottom)
          ..lineTo(tank.right, tank.top);
        c.drawPath(p, _stroke(_glass, 2.4));
      }
      final objTop = switch (k) { 0 => 92.0, 1 => 120.0, _ => 158.0 };
      c.drawLine(Offset(x, 46), Offset(x, objTop), _stroke(_ink, 1.4));
      _box(c, Rect.fromLTWH(x - 24, 10, 48, 36), fill: const Color(0xFFE9E3D6), line: _soft, radius: 6);
      _text(c, read, Offset(x, 28), size: 14, color: k == 2 && mode != 'a' ? _red : _ink, w: FontWeight.w900);
      _box(c, Rect.fromLTWH(x - 18, objTop, 36, 60), fill: const Color(0xFF9AA4AE), line: const Color(0xFF59626B));
      _text(c, label, Offset(x, 240), size: 12.5, color: _soft, w: FontWeight.w900);
    }
  }

  @override
  bool shouldRepaint(covariant _BuoyQPainter o) => o.air != air || o.half != half || o.mode != mode;
}

// ───────────────────────── 연관관계 지도 ─────────────────────────

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.revealed, {this.wide = false});
  final int revealed;

  /// 낮고 넓은 칸(가로 폰 · 큰 글씨)용 640 × 220 배치.
  final bool wide;

  // (이름, 중심(400 × 260), 중심(640 × 220), 종류: 0 앞 단원 · 1 이 단원 · 2 다음 단원/고등)
  static const nodes = <(String, Offset, Offset, int)>[
    ('힘의 작용', Offset(200, 130), Offset(310, 110), 1),
    ('힘 · 합력 · 평형', Offset(90, 66), Offset(220, 34), 1),
    ('알짜힘 · 운동 상태', Offset(310, 66), Offset(400, 34), 1),
    ('마찰력 · 부력', Offset(310, 196), Offset(400, 186), 1),
    ('중력 · 탄성력', Offset(90, 196), Offset(220, 186), 1),
    ('초등 물체의 무게 · 운동', Offset(62, 130), Offset(72, 110), 0),
    ('중1 기체의 압력', Offset(200, 24), Offset(562, 28), 2),
    ('중2 물질의 특성(밀도)', Offset(338, 130), Offset(562, 80), 2),
    ('중3 운동과 에너지', Offset(200, 238), Offset(562, 132), 2),
    ('고등 역학과 에너지', Offset(330, 238), Offset(562, 184), 2),
  ];
  static const links = <(int, int)>[(0, 1), (0, 2), (0, 3), (0, 4), (4, 5), (1, 6), (3, 7), (2, 8), (2, 9)];

  @override
  void paint(Canvas c, Size s) {
    Offset at(int i) => wide ? nodes[i].$3 : nodes[i].$2;
    for (final (a, b) in links) {
      if (b >= revealed) continue;
      c.drawLine(at(a), at(b), _stroke(_acc.withValues(alpha: .55), 2.4));
    }
    for (var i = 0; i < nodes.length && i < revealed; i++) {
      final (name, _, _, kind) = nodes[i];
      final col = switch (kind) { 0 => const Color(0xFF6B8E5A), 2 => const Color(0xFFB0702A), _ => _acc };
      final w = wide ? (kind == 1 ? 160.0 : 150.0) : (i == 0 ? 120.0 : 116.0);
      final h = wide ? 46.0 : 36.0;
      final r = Rect.fromCenter(center: at(i), width: w, height: h);
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), _fill(i == 0 ? col : Colors.white));
      c.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(h / 2)), _stroke(col, 2));
      _text(c, name, at(i), size: wide ? (kind == 1 ? 14 : 13) : 12, color: i == 0 ? Colors.white : col, maxW: wide ? (w - 12) / 1.2 : w - 12);
    }
  }

  @override
  bool shouldRepaint(covariant _LinksPainter o) => o.revealed != revealed || o.wide != wide;
}

/// 시험용: 줄다리기 합력 문장(그림과 같은 계산).
String u05TugMessage(int l, int r) {
  final net = r - l;
  return net == 0 ? '평형' : '${net.abs()} N ${net > 0 ? '오른쪽' : '왼쪽'}';
}

/// 시험용: 마찰력 조건에 따른 움직이기 시작하는 힘(N).
int u05FactorNeed({required bool rough, required bool weight, required bool stand}) => _FactorPainter(rough, weight, stand).need;

/// 시험용: 담근 정도별 저울 눈금(N).
List<int> get u05BuoyReadings => _BuoyPainter.reading;




